import 'package:geocoding/geocoding.dart';

/// 38,4337 · 27,1428
String coordText(double lat, double lng) =>
    '${lat.toStringAsFixed(4).replaceAll('.', ',')} · ${lng.toStringAsFixed(4).replaceAll('.', ',')}';

String fmtDist(double m) => m < 1000
    ? '${m.round()} m'
    : '${(m / 1000).toStringAsFixed(1).replaceAll('.', ',')} km';

String fmtG(double g) => g.toStringAsFixed(1).replaceAll('.', ',');

String fmtDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

String fmtTime(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// "Şehit Nevres Bulvarı, Alsancak" biçiminde adres; internet/izin yoksa null.
Future<String?> streetFor(double lat, double lng) async {
  try {
    final list = await placemarkFromCoordinates(lat, lng);
    if (list.isEmpty) return null;
    final p = list.first;
    final street = (p.thoroughfare ?? '').isNotEmpty
        ? p.thoroughfare!
        : (p.street ?? '');
    final area = (p.subLocality ?? '').isNotEmpty
        ? p.subLocality!
        : (p.locality ?? '');
    final parts = [street, area].where((e) => e.isNotEmpty).toList();
    return parts.isEmpty ? null : parts.join(', ');
  } catch (_) {
    return null;
  }
}

/// "Konak, İzmir" biçiminde yer adı.
Future<String?> placeName(double lat, double lng) async {
  try {
    final list = await placemarkFromCoordinates(lat, lng);
    if (list.isEmpty) return null;
    final p = list.first;
    final parts = [p.subAdministrativeArea ?? '', p.administrativeArea ?? '']
        .where((e) => e.isNotEmpty)
        .toList();
    return parts.isEmpty ? null : parts.join(', ');
  } catch (_) {
    return null;
  }
}
