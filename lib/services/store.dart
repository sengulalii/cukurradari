import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/pothole.dart';

/// Çukurlar ve yolculuk kayıtları. Şimdilik cihazda saklanır (SharedPreferences).
/// Backend eklendiğinde bu sınıfın arkasına Firestore/REST bağlanabilir.
class PotholeStore extends ChangeNotifier {
  PotholeStore._(this._prefs, this.items, this.trips);

  final SharedPreferences _prefs;
  final List<Pothole> items;
  final List<TripRecord> trips;

  static const _kItems = 'potholes_v1';
  static const _kTrips = 'trips_v1';

  /// Aynı noktada sayılacak yarıçap (metre).
  static const mergeRadiusM = 15.0;

  static Future<PotholeStore> load() async {
    final p = await SharedPreferences.getInstance();
    var items = <Pothole>[];
    var trips = <TripRecord>[];
    try {
      final s = p.getString(_kItems);
      if (s != null) {
        items = (jsonDecode(s) as List)
            .map((e) => Pothole.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    try {
      final s = p.getString(_kTrips);
      if (s != null) {
        trips = (jsonDecode(s) as List)
            .map((e) => TripRecord.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    return PotholeStore._(p, items, trips);
  }

  Future<void> _save() async {
    await _prefs.setString(
        _kItems, jsonEncode(items.map((e) => e.toJson()).toList()));
    await _prefs.setString(
        _kTrips, jsonEncode(trips.map((e) => e.toJson()).toList()));
  }

  void _commit() {
    notifyListeners();
    _save();
  }

  void _merge(Pothole p) {
    for (final e in items) {
      final d = Geolocator.distanceBetween(e.lat, e.lng, p.lat, p.lng);
      if (d <= mergeRadiusM) {
        e.passes += 1;
        if (p.g > e.g) e.g = p.g;
        e.repaired = false;
        e.street ??= p.street;
        return;
      }
    }
    items.add(p);
  }

  void addAll(Iterable<Pothole> list) {
    for (final p in list) {
      _merge(p);
    }
    _commit();
  }

  /// Bir alanı (ör. sokak adı) değiştirdikten sonra kaydetmek için.
  void touch() => _commit();

  void setRepaired(Pothole p, bool value) {
    p.repaired = value;
    _commit();
  }

  void markAlerted(Pothole p) {
    if (p.alerted) return;
    p.alerted = true;
    _commit();
  }

  void addTrip(TripRecord t) {
    trips.add(t);
    _commit();
  }

  void clearAll() {
    items.clear();
    trips.clear();
    _commit();
  }

  // ---- İstatistikler ----

  double get weeklyKm {
    final from = DateTime.now().subtract(const Duration(days: 7));
    return trips
        .where((t) => t.date.isAfter(from))
        .fold(0.0, (a, t) => a + t.km);
  }

  int get weeklyDetected {
    final from = DateTime.now().subtract(const Duration(days: 7));
    return trips
        .where((t) => t.date.isAfter(from))
        .fold(0, (a, t) => a + t.count);
  }

  int get repairedCount => items.where((e) => e.repaired).length;
  int get alertedCount => items.where((e) => e.alerted).length;

  String exportJson() => const JsonEncoder.withIndent('  ').convert({
        'potholes': items.map((e) => e.toJson()).toList(),
        'trips': trips.map((e) => e.toJson()).toList(),
      });

  /// Test için İzmir'de örnek çukurlar.
  void seedDemo() {
    final now = DateTime.now();
    Pothole mk(String id, double lat, double lng, double g, int daysAgo,
            String street,
            {int passes = 1, bool repaired = false}) =>
        Pothole(
          id: 'demo_$id',
          lat: lat,
          lng: lng,
          g: g,
          speedKmh: 48,
          firstSeen: now.subtract(Duration(days: daysAgo)),
          passes: passes,
          repaired: repaired,
          street: street,
        );
    addAll([
      mk('1', 38.4337, 27.1428, 1.7, 5, 'Şehit Nevres Bulvarı, Alsancak',
          passes: 4),
      mk('2', 38.4262, 27.1363, 1.0, 3, 'Mithatpaşa Caddesi, Konak',
          passes: 2, repaired: true),
      mk('3', 38.4199, 27.1301, 0.6, 7, 'Gazi Bulvarı, Konak', repaired: true),
      mk('4', 38.4301, 27.1389, 1.5, 2, 'Cumhuriyet Bulvarı, Alsancak'),
      mk('5', 38.4224, 27.1452, 0.9, 9, 'Anadolu Caddesi, Basmane', passes: 3),
      mk('6', 38.4388, 27.1494, 1.3, 1, 'Şair Eşref Bulvarı, Alsancak'),
    ]);
  }
}
