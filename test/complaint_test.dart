import 'package:cukur_radari/models/pothole.dart';
import 'package:cukur_radari/services/complaint.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('şiddet eşikleri', () {
    expect(severityFromG(0.5), Severity.low);
    expect(severityFromG(0.9), Severity.medium);
    expect(severityFromG(1.6), Severity.high);
  });

  test('resmî şikâyet metni sokak ve harita bağlantısı içerir', () {
    final p = Pothole(
      id: '1',
      lat: 38.4337,
      lng: 27.1428,
      g: 1.5,
      speedKmh: 50,
      firstSeen: DateTime(2026, 11, 29),
      passes: 3,
    );
    final t = ComplaintBuilder.build(p,
        formal: true, mapLink: true, street: 'Şehit Nevres Bulvarı');
    expect(t, contains('Şehit Nevres Bulvarı'));
    expect(t, contains('3 kez tespit'));
    expect(t, contains('maps.google.com/?q=38.433700,27.142800'));
  });

  test('kısa metin harita bağlantısı kapalıyken bağlantı içermez', () {
    final p = Pothole(
      id: '2',
      lat: 38.4,
      lng: 27.1,
      g: 0.9,
      speedKmh: 40,
      firstSeen: DateTime(2026, 11, 29),
    );
    final t = ComplaintBuilder.build(p, formal: false, mapLink: false);
    expect(t, isNot(contains('maps.google.com')));
    expect(t, contains('orta şiddet'));
  });
}
