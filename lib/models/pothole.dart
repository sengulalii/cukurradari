import 'package:flutter/material.dart';

import '../theme.dart';

enum Severity { low, medium, high }

extension SeverityX on Severity {
  String get label => const ['Düşük', 'Orta', 'Yüksek'][index];
  Color get color => const [C.yellow, C.orange, C.red][index];
}

/// Darbe şiddetinden (g) çukur şiddeti.
Severity severityFromG(double g) {
  if (g >= 1.4) return Severity.high;
  if (g >= 0.8) return Severity.medium;
  return Severity.low;
}

class Pothole {
  Pothole({
    required this.id,
    required this.lat,
    required this.lng,
    required this.g,
    required this.speedKmh,
    required this.firstSeen,
    this.passes = 1,
    this.repaired = false,
    this.likelyBump = false,
    this.alerted = false,
    this.street,
  });

  final String id;
  final double lat;
  final double lng;
  double g;
  double speedKmh;
  final DateTime firstSeen;
  int passes;
  bool repaired;
  bool likelyBump;
  bool alerted;
  String? street;

  Severity get severity => severityFromG(g);
  int get daysOpen => DateTime.now().difference(firstSeen).inDays;

  Map<String, dynamic> toJson() => {
        'id': id,
        'lat': lat,
        'lng': lng,
        'g': g,
        'speedKmh': speedKmh,
        'firstSeen': firstSeen.toIso8601String(),
        'passes': passes,
        'repaired': repaired,
        'likelyBump': likelyBump,
        'alerted': alerted,
        'street': street,
      };

  factory Pothole.fromJson(Map<String, dynamic> j) => Pothole(
        id: j['id'] as String,
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
        g: (j['g'] as num).toDouble(),
        speedKmh: (j['speedKmh'] as num?)?.toDouble() ?? 0,
        firstSeen: DateTime.parse(j['firstSeen'] as String),
        passes: (j['passes'] as num?)?.toInt() ?? 1,
        repaired: j['repaired'] as bool? ?? false,
        likelyBump: j['likelyBump'] as bool? ?? false,
        alerted: j['alerted'] as bool? ?? false,
        street: j['street'] as String?,
      );
}

class TripRecord {
  TripRecord({required this.date, required this.km, required this.count});

  final DateTime date;
  final double km;
  final int count;

  Map<String, dynamic> toJson() =>
      {'date': date.toIso8601String(), 'km': km, 'count': count};

  factory TripRecord.fromJson(Map<String, dynamic> j) => TripRecord(
        date: DateTime.parse(j['date'] as String),
        km: (j['km'] as num).toDouble(),
        count: (j['count'] as num).toInt(),
      );
}
