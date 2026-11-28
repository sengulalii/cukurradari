import '../models/pothole.dart';
import 'geo.dart';

/// Şikâyet metni üretir. Hiçbir yere göndermez; kullanıcı kopyalar ya da paylaşır.
class ComplaintBuilder {
  static String build(
    Pothole p, {
    required bool formal,
    required bool mapLink,
    String? street,
    String signature = '',
  }) {
    final coord = coordText(p.lat, p.lng);
    final where =
        (street != null && street.isNotEmpty) ? '$street ($coord)' : coord;
    final link =
        'https://maps.google.com/?q=${p.lat.toStringAsFixed(6)},${p.lng.toStringAsFixed(6)}';

    final b = StringBuffer();
    if (formal) {
      b.write('Sayın Yetkili,\n\n');
      b.write('$where konumunda yol çukuru/bozukluğu bulunmaktadır. ');
      b.write(
          '${fmtDate(p.firstSeen)} tarihinde araç içi telefon sensörüyle yaklaşık ${fmtG(p.g)} g şiddetinde darbe kaydedilmiştir. ');
      if (p.passes > 1) {
        b.write('Aynı noktada ${p.passes} kez tespit yapılmıştır. ');
      }
      b.write(
          'Araç hasarı ve kaza riskine karşı en kısa sürede onarılmasını talep ederim.');
    } else {
      b.write(
          '$where: yol çukuru (${p.severity.label.toLowerCase()} şiddet). Onarılmasını talep ediyorum.');
    }
    if (mapLink) b.write('\n\nKonum: $link');
    if (signature.trim().isNotEmpty) b.write('\n\n${signature.trim()}');
    return b.toString();
  }
}
