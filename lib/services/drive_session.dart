import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../models/pothole.dart';
import 'settings.dart';
import 'store.dart';

/// Önümüzdeki bir çukur: mesafe (m) ve şeride göre yanal kayma (m, sağ = +).
class Ahead {
  const Ahead(this.pothole, this.dist, this.lateral);
  final Pothole pothole;
  final double dist;
  final double lateral;
}

class TripResult {
  TripResult({
    required this.hits,
    required this.km,
    required this.duration,
    required this.path,
  });
  final List<Pothole> hits;
  final double km;
  final Duration duration;
  final List<LatLng> path;
}

/// Sürüş oturumu: GPS + ivmeölçer akışlarını dinler, darbeleri çukur adayı olarak kaydeder.
///
/// Algılama (basit, ayarlanabilir):
///  - hız >= 15 km/s değilse darbe sayılmaz (telefon elde sallanırken yanlış pozitifi azaltır)
///  - yerçekimsiz ivme büyüklüğü (g) hassasiyet eşiğini geçerse aday
///  - aynı çukur için 2 sn bekleme süresi
///  - 15–20 km/s arası ve hafif darbeler "hız kesici olabilir" diye işaretlenir
class DriveSession extends ChangeNotifier {
  DriveSession(this.settings, this.store);

  final AppSettings settings;
  final PotholeStore store;

  bool active = false;
  Position? pos;
  double speedKmh = 0;
  double distanceM = 0;
  DateTime? startedAt;
  final List<Pothole> trip = [];
  final List<LatLng> path = [];
  final Set<String> _alerted = {};

  StreamSubscription<Position>? _gps;
  StreamSubscription<UserAccelerometerEvent>? _acc;
  DateTime? _lastHit;

  /// İzin ve servis kontrolü; sorun varsa kullanıcıya gösterilecek mesaj döner.
  Future<String?> start() async {
    if (active) return null;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return 'Konum servisi kapalı. Lütfen konumu aç.';
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever) {
        return 'Konum izni kalıcı olarak reddedilmiş. Telefon ayarlarından Çukur Radarı için konumu aç.';
      }
      if (perm == LocationPermission.denied) {
        return 'Sürüş modu için konum izni gerekli.';
      }
    } catch (e) {
      return 'Konum izni kullanılamıyor (AndroidManifest/Info.plist izinleri eksik olabilir): $e';
    }

    trip.clear();
    path.clear();
    _alerted.clear();
    distanceM = 0;
    speedKmh = 0;
    pos = null;
    startedAt = DateTime.now();
    active = true;
    WakelockPlus.enable();

    _gps = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 2,
      ),
    ).listen(_onPos, onError: (_) {});

    _acc = userAccelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen(_onAcc, onError: (_) {});

    notifyListeners();
    return null;
  }

  void _onPos(Position p) {
    final prev = pos;
    if (prev != null) {
      final d = Geolocator.distanceBetween(
          prev.latitude, prev.longitude, p.latitude, p.longitude);
      if (d < 200) distanceM += d;
    }
    pos = p;
    speedKmh = math.max(0, p.speed * 3.6);
    final pt = LatLng(p.latitude, p.longitude);
    if (path.isEmpty ||
        const Distance().as(LengthUnit.Meter, path.last, pt) >= 20) {
      path.add(pt);
    }
    _checkAlerts();
    notifyListeners();
  }

  void _onAcc(UserAccelerometerEvent e) {
    final p = pos;
    if (p == null || speedKmh < 15) return;
    final g = math.sqrt(e.x * e.x + e.y * e.y + e.z * e.z) / 9.80665;
    if (g < settings.thresholdG) return;
    final now = DateTime.now();
    if (_lastHit != null &&
        now.difference(_lastHit!) < const Duration(seconds: 2)) {
      return;
    }
    _lastHit = now;
    _recordHit(g, p.latitude, p.longitude);
  }

  void _recordHit(double g, double lat, double lng) {
    final now = DateTime.now();
    trip.add(Pothole(
      id: '${now.microsecondsSinceEpoch}',
      lat: lat,
      lng: lng,
      g: g,
      speedKmh: speedKmh,
      firstSeen: now,
      likelyBump: speedKmh < 20 && g < 1.0,
    ));
    HapticFeedback.mediumImpact();
    notifyListeners();
  }

  /// Test için: yerinde sahte darbe üretir (ekrandaki radara uzun basınca).
  void simulateHit() {
    final p = pos;
    final lat = p?.latitude ?? 38.4237;
    final lng = p?.longitude ?? 27.1428;
    speedKmh = speedKmh < 15 ? 54 : speedKmh;
    _recordHit(1.0 + math.Random().nextDouble() * 0.8, lat, lng);
  }

  /// Aktif konuma göre önümüzdeki çukurlar (500 m içinde, ±45° görüş açısı).
  List<Ahead> get ahead {
    final p = pos;
    if (p == null) return const [];
    final list = <Ahead>[];
    final all = [...store.items.where((e) => !e.repaired), ...trip];
    for (final h in all) {
      final d = Geolocator.distanceBetween(
          p.latitude, p.longitude, h.lat, h.lng);
      if (d > 500 || d < 8) continue;
      var lateral = 0.0;
      if (speedKmh > 5 && p.heading >= 0) {
        var diff =
            Geolocator.bearingBetween(p.latitude, p.longitude, h.lat, h.lng) -
                p.heading;
        diff = ((diff + 540) % 360) - 180;
        if (diff.abs() > 45) continue;
        lateral = math.sin(diff * math.pi / 180) * d;
      }
      list.add(Ahead(h, d, lateral));
    }
    list.sort((a, b) => a.dist.compareTo(b.dist));
    return list;
  }

  void _checkAlerts() {
    final a = ahead;
    if (a.isEmpty) return;
    final n = a.first;
    if (n.dist < 150 && !_alerted.contains(n.pothole.id)) {
      _alerted.add(n.pothole.id);
      HapticFeedback.heavyImpact();
      if (store.items.contains(n.pothole)) store.markAlerted(n.pothole);
    }
  }

  Future<TripResult> finish() async {
    await _gps?.cancel();
    await _acc?.cancel();
    _gps = null;
    _acc = null;
    WakelockPlus.disable();
    active = false;
    final r = TripResult(
      hits: List<Pothole>.from(trip),
      km: distanceM / 1000,
      duration: DateTime.now().difference(startedAt ?? DateTime.now()),
      path: List<LatLng>.from(path),
    );
    notifyListeners();
    return r;
  }

  @override
  void dispose() {
    _gps?.cancel();
    _acc?.cancel();
    super.dispose();
  }
}
