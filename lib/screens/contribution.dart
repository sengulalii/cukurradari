import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../models/pothole.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ContributionScreen extends StatelessWidget {
  const ContributionScreen({super.key});

  /// Haftalık tarama hedefi (km) — halka bu hedefe göre dolar.
  static const weeklyGoalKm = 60.0;

  Widget _stat(String n, String label, Color color) => Expanded(
        child: AppCard(
          radius: 24,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(children: [
            Text(n, style: poppins(27, w: FontWeight.w800, color: color)),
            const SizedBox(height: 2),
            Text(label,
                textAlign: TextAlign.center,
                style: inter(12.5, color: C.mt)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context).store;
    return PatternBackground(
      child: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final km = store.weeklyKm;
            final recent = [...store.items]
              ..sort((a, b) => b.firstSeen.compareTo(a.firstSeen));
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                Text('Bu hafta', style: poppins(30, height: 1.1)),
                Text('yolları temizledin',
                    style: poppins(30, color: C.cy, height: 1.1)),
                const SizedBox(height: 18),
                Center(
                  child: SizedBox(
                    width: 230,
                    height: 230,
                    child: CustomPaint(
                      painter: _RingPainter((km / weeklyGoalKm).clamp(0.0, 1.0)),
                      child: Center(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Text(km.round().toString(),
                              style: poppins(50, w: FontWeight.w800, height: 1.1)),
                          Text('km tarandı',
                              style: inter(14, w: FontWeight.w600, color: C.mt)),
                        ]),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Row(children: [
                  _stat('${store.weeklyDetected}', 'çukur\nalgıladın', C.tx),
                  const SizedBox(width: 10),
                  _stat('${store.repairedCount}', 'onarıldı', C.cy),
                  const SizedBox(width: 10),
                  _stat('${store.alertedCount}', 'çukurda\nuyarıldın', C.orange),
                ]),
                const SizedBox(height: 18),
                if (recent.isEmpty)
                  Text('Henüz kayıt yok. İlk sürüşünden sonra çukurların burada listelenir.',
                      style: inter(13.5, color: C.mt, height: 1.5))
                else
                  AppCard(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
                    child: Column(children: [
                      for (var i = 0; i < recent.length && i < 3; i++)
                        _Row(p: recent[i], last: i == 2 || i == recent.length - 1),
                    ]),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.p, required this.last});
  final Pothole p;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final ok = p.repaired;
    final col = ok ? C.cy : C.orange;
    final when = p.daysOpen == 0
        ? 'bugün algılandı'
        : p.daysOpen == 1
            ? 'dün algılandı'
            : '${p.daysOpen} gün önce algılandı';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: C.line)),
      ),
      child: Row(children: [
        IconBox(ok ? Icons.build_outlined : Icons.warning_amber_rounded, col,
            size: 38),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.street ?? 'Konum ${p.lat.toStringAsFixed(3)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: inter(14.5, w: FontWeight.w600)),
            Text(when, style: inter(12.5, color: C.mt)),
          ]),
        ),
        Text(ok ? 'Onarıldı' : 'Bekliyor',
            style: inter(12, w: FontWeight.w700, color: col)),
      ]),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    const stroke = 15.0;
    final r = size.width / 2 - stroke;
    canvas.drawCircle(
      c,
      r - 8,
      Paint()
        ..shader = RadialGradient(
          colors: [C.cy.withOpacity(.3), C.cy.withOpacity(0)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = C.line,
    );
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = C.cy,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress;
}
