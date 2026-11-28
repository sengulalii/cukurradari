import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../models/pothole.dart';
import '../services/drive_session.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'trip_summary.dart';

class DriveScreen extends StatefulWidget {
  const DriveScreen({super.key});

  @override
  State<DriveScreen> createState() => _DriveScreenState();
}

class _DriveScreenState extends State<DriveScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();
  DriveSession? _session;
  bool _finishing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_session == null) {
      _session = AppScope.of(context).session;
      WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
    }
  }

  Future<void> _begin() async {
    final err = await _session!.start();
    if (err != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      Navigator.of(context).pop();
    }
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    final r = await _session!.finish();
    if (!mounted) return;
    if (r.hits.isEmpty && r.km < 0.1) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => TripSummaryScreen(result: r)),
    );
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = AppScope.of(context).session;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _finish();
      },
      child: Scaffold(
        body: ListenableBuilder(
          listenable: Listenable.merge([session, _anim]),
          builder: (context, _) {
            final ahead = session.ahead;
            return Stack(children: [
              Positioned.fill(
                child: CustomPaint(painter: DrivePainter(ahead, _anim.value)),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 300,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [C.bg, C.bg.withOpacity(0)],
                      ),
                    ),
                  ),
                ),
              ),
              // Araç + radar (uzun basınca test darbesi üretir)
              Positioned(
                left: 0,
                right: 0,
                bottom: 70,
                child: Center(
                  child: GestureDetector(
                    onLongPress: session.simulateHit,
                    child: const SizedBox(
                      width: 300,
                      height: 300,
                      child: CustomPaint(painter: RadarPainter()),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
                  child: Column(children: [
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: _Alert(ahead: ahead)),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: _finish,
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(.08),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.close, size: 22),
                        ),
                      ),
                    ]),
                    const Spacer(),
                    Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(session.speedKmh.round().toString(),
                            style: poppins(54, w: FontWeight.w800, height: 1)),
                        Text('km/s', style: inter(12.5, color: C.mt)),
                      ]),
                      const Spacer(),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Pill('Kayıt açık',
                            fg: C.cy, bg: C.cy.withOpacity(.16)),
                        const SizedBox(height: 8),
                        Text('Bu yolculukta ${session.trip.length} çukur algılandı',
                            style: inter(12.5, color: C.mt)),
                      ]),
                    ]),
                  ]),
                ),
              ),
            ]);
          },
        ),
      ),
    );
  }
}

class _Alert extends StatelessWidget {
  const _Alert({required this.ahead});
  final List<Ahead> ahead;

  @override
  Widget build(BuildContext context) {
    if (ahead.isEmpty) {
      return Row(children: [
        Container(
          width: 66,
          height: 66,
          decoration: BoxDecoration(
            color: C.cy,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: C.cy.withOpacity(.5), blurRadius: 30)],
          ),
          child: const Icon(Icons.check, color: C.dark, size: 34),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Yol temiz', style: poppins(30, w: FontWeight.w800, height: 1)),
            const SizedBox(height: 4),
            Text('Önünde bilinen çukur yok',
                style: inter(14, w: FontWeight.w600, color: C.mt)),
          ]),
        ),
      ]);
    }
    final n = ahead.first;
    final c = n.pothole.severity.color;
    final d = (n.dist / 10).round() * 10;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(
          width: 66,
          height: 66,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: c.withOpacity(.55), blurRadius: 34)],
          ),
          child: const Icon(Icons.warning_amber_rounded,
              color: Colors.white, size: 36),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text.rich(TextSpan(children: [
              TextSpan(text: '$d', style: poppins(44, w: FontWeight.w800, height: 1)),
              TextSpan(text: ' m', style: poppins(21)),
            ])),
            const SizedBox(height: 4),
            Text('Çukur · ${n.pothole.severity.label} şiddet',
                style: inter(14, w: FontWeight.w600, color: c.withOpacity(.85))),
          ]),
        ),
      ]),
      if (ahead.length > 1) ...[
        const SizedBox(height: 16),
        Pill('${(ahead[1].dist / 10).round() * 10} m sonra bozuk yol',
            icon: Icons.construction_outlined,
            fg: const Color(0xFFFFC37A),
            bg: C.orange.withOpacity(.2)),
      ],
    ]);
  }
}

/// Sahte-3D yol: ufuğa yakınsayan yol, rota çizgisi ve mesafeye göre çukurlar.
class DrivePainter extends CustomPainter {
  DrivePainter(this.ahead, this.phase);
  final List<Ahead> ahead;
  final double phase;

  static const range = 500.0;

  double _y(double d, double hz, double bottom) =>
      hz + (bottom - hz) * math.pow(1 - (d / range).clamp(0.0, 1.0), 2).toDouble();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final hz = h * .26, bottom = h * .84, cx = w / 2;

    final grid = Paint()
      ..color = C.line.withOpacity(.55)
      ..strokeWidth = 1;
    for (final d in const <double>[60, 140, 230, 330, 440]) {
      final y = _y(d, hz, bottom);
      canvas.drawLine(Offset(0, y), Offset(w, y), grid);
    }
    for (final fx in const <double>[-1.7, -.95, .95, 1.7]) {
      canvas.drawLine(
          Offset(cx + fx * w * .55, h), Offset(cx + fx * w * .06, hz), grid);
    }

    // Yol
    final road = Path()
      ..moveTo(cx - w * .05, hz)
      ..lineTo(cx + w * .05, hz)
      ..lineTo(cx + w * .34, h)
      ..lineTo(cx - w * .34, h)
      ..close();
    canvas.drawPath(road, Paint()..color = const Color(0xFF1E2733));
    final edge = Paint()
      ..color = const Color(0xFF3A4757)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(cx - w * .05, hz), Offset(cx - w * .34, h), edge);
    canvas.drawLine(Offset(cx + w * .05, hz), Offset(cx + w * .34, h), edge);

    // Rota çizgisi
    canvas.drawLine(
      Offset(cx, bottom),
      Offset(cx, hz),
      Paint()
        ..strokeWidth = 16
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [C.cy.withOpacity(.22), C.cy.withOpacity(0)],
        ).createShader(Rect.fromLTRB(cx - 8, hz, cx + 8, bottom)),
    );
    final dash = Paint()
      ..strokeCap = StrokeCap.round
      ..color = C.cy;
    for (var i = 0; i < 8; i++) {
      final d0 = (i * 60 + phase * 60) % 480;
      final y1 = _y(d0, hz, bottom), y2 = _y(d0 + 22, hz, bottom);
      final s = (y1 - hz) / (bottom - hz);
      dash
        ..strokeWidth = 2.5 + 8 * s
        ..color = C.cy.withOpacity(.25 + .7 * s);
      canvas.drawLine(Offset(cx, y1), Offset(cx, y2), dash);
    }

    // Çukurlar (uzaktan yakına)
    for (final a in ahead.reversed) {
      final y = _y(a.dist, hz, bottom);
      final s = ((y - hz) / (bottom - hz)).clamp(0.0, 1.0).toDouble();
      final half = w * (.05 + .29 * s);
      final x = cx + (a.lateral / 6).clamp(-.9, .9).toDouble() * half;
      final r = 4 + 16 * s;
      final c = a.pothole.severity.color;
      canvas.drawCircle(Offset(x, y), r * 2.4, Paint()..color = c.withOpacity(.2));
      canvas.drawCircle(Offset(x, y), r + 2.5, Paint()..color = C.bg);
      canvas.drawCircle(Offset(x, y), r, Paint()..color = c);
    }
  }

  @override
  bool shouldRepaint(covariant DrivePainter old) => true;
}
