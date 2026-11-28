import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/pothole.dart';
import '../theme.dart';

/// Uygulamanın kendi ikonlarından oluşan silik desen arka plan.
class PatternBackground extends StatelessWidget {
  const PatternBackground({super.key, required this.child, this.opacity = .08});
  final Widget child;
  final double opacity;

  @override
  Widget build(BuildContext context) => Stack(children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _PatternPainter(opacity)),
          ),
        ),
        Positioned.fill(child: child),
      ]);
}

class _PatternPainter extends CustomPainter {
  _PatternPainter(this.opacity);
  final double opacity;

  static const _icons = <IconData>[
    Icons.construction_outlined,
    Icons.add_road_outlined,
    Icons.directions_car_outlined,
    Icons.build_outlined,
    Icons.place_outlined,
    Icons.my_location_outlined,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const step = 72.0;
    var i = 0;
    for (var y = 14.0; y < size.height; y += step) {
      for (var x = 14.0; x < size.width; x += step) {
        final icon = _icons[(i + (y ~/ step)) % _icons.length];
        final rot = (((i * 7) % 5) - 2) * 0.07;
        i++;
        final tp = TextPainter(
          text: TextSpan(
            text: String.fromCharCode(icon.codePoint),
            style: TextStyle(
              fontSize: 24,
              fontFamily: icon.fontFamily,
              package: icon.fontPackage,
              color: C.cy.withOpacity(opacity),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        canvas.save();
        canvas.translate(x + 12, y + 12);
        canvas.rotate(rot);
        tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PatternPainter old) => old.opacity != opacity;
}

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 26,
    this.color = C.card,
  });
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: child,
      );
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.outlined = false,
    this.compact = false,
  });
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool outlined;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final fg = outlined ? C.cy : C.dark;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
      side: outlined
          ? const BorderSide(color: C.cy, width: 1.5)
          : BorderSide.none,
    );
    return Material(
      color: outlined ? Colors.transparent : C.cy,
      shape: shape,
      child: InkWell(
        onTap: onTap,
        customBorder: shape,
        child: Padding(
          padding: EdgeInsets.symmetric(
              vertical: compact ? 16 : 18, horizontal: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: fg, size: 21),
                const SizedBox(width: 9),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: poppins(compact ? 15 : 16.5, color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(
    this.text, {
    super.key,
    this.icon,
    this.fg = C.tx,
    this.bg = const Color(0x14FFFFFF),
  });
  final String text;
  final IconData? icon;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(30)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: fg),
            const SizedBox(width: 6),
          ],
          Text(text, style: inter(13, w: FontWeight.w600, color: fg)),
        ]),
      );
}

class SevTag extends StatelessWidget {
  const SevTag(this.severity, {super.key, this.upper = false});
  final Severity severity;
  final bool upper;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: severity.color.withOpacity(.15),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          upper ? severity.label.toUpperCase() : severity.label,
          style: inter(11.5, w: FontWeight.w700, color: severity.color),
        ),
      );
}

class IconBox extends StatelessWidget {
  const IconBox(this.icon, this.color, {super.key, this.size = 42});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withOpacity(.15),
          borderRadius: BorderRadius.circular(size * .31),
        ),
        child: Icon(icon, color: color, size: size * .5),
      );
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(text,
      style: inter(11.5, w: FontWeight.w700, color: C.mt, spacing: 1));
}

class Segmented extends StatelessWidget {
  const Segmented({
    super.key,
    required this.options,
    required this.index,
    required this.onChanged,
  });
  final List<String> options;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
            color: C.inset, borderRadius: BorderRadius.circular(12)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < options.length; i++)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                    const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                decoration: BoxDecoration(
                  color: i == index ? C.cy : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  options[i],
                  style: inter(12.5,
                      w: FontWeight.w600, color: i == index ? C.dark : C.mt),
                ),
              ),
            ),
        ]),
      );
}

Widget cySwitch(bool value, ValueChanged<bool> onChanged) => Switch(
      value: value,
      onChanged: onChanged,
      activeColor: C.dark,
      activeTrackColor: C.cy,
      inactiveThumbColor: C.mt,
      inactiveTrackColor: C.line,
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    );

/// Haritadaki/uyarıdaki çukur noktası (halo + nokta).
class PotholeDot extends StatelessWidget {
  const PotholeDot({
    super.key,
    required this.color,
    this.size = 22,
    this.selected = false,
  });
  final Color color;
  final double size;
  final bool selected;

  Widget _circle(double d, Color c, {Border? border}) => Container(
        width: d,
        height: d,
        decoration: BoxDecoration(shape: BoxShape.circle, color: c, border: border),
      );

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size * 3,
        height: size * 3,
        child: Stack(alignment: Alignment.center, children: [
          _circle(size * 2.6, color.withOpacity(.18)),
          _circle(size * 1.6, color.withOpacity(.25)),
          _circle(size, color, border: Border.all(color: C.bg, width: 3)),
          if (selected)
            _circle(size * 2.9, Colors.transparent,
                border: Border.all(color: C.cy, width: 2.5)),
        ]),
      );
}

class RadarMarker {
  const RadarMarker(this.dx, this.dy, this.color, this.r);

  /// Merkeze göre -1..1 konum
  final double dx;
  final double dy;
  final Color color;
  final double r;
}

/// Halkalar + araç oku (+ isteğe bağlı çukur noktaları).
class RadarPainter extends CustomPainter {
  const RadarPainter({this.markers = const [], this.rings = 3});
  final List<RadarMarker> markers;
  final int rings;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final maxR = math.min(size.width, size.height) / 2;

    canvas.drawCircle(
      c,
      maxR,
      Paint()
        ..shader = RadialGradient(
          colors: [C.cy.withOpacity(.45), C.cy.withOpacity(0)],
        ).createShader(Rect.fromCircle(center: c, radius: maxR)),
    );

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var i = 0; i < rings; i++) {
      ring.color = C.cy.withOpacity(.55 - .2 * i);
      canvas.drawCircle(c, maxR * (.38 + .3 * i), ring);
    }

    for (final m in markers) {
      final p = c + Offset(m.dx, m.dy) * maxR;
      final r = m.r * maxR / 150;
      canvas.drawCircle(p, r * 2.6, Paint()..color = m.color.withOpacity(.18));
      canvas.drawCircle(p, r * 1.6, Paint()..color = m.color.withOpacity(.25));
      canvas.drawCircle(p, r + 3, Paint()..color = C.bg);
      canvas.drawCircle(p, r, Paint()..color = m.color);
    }

    final u = maxR / 150;
    final arrow = Path()
      ..moveTo(c.dx, c.dy - 32 * u)
      ..lineTo(c.dx + 19 * u, c.dy + 22 * u)
      ..lineTo(c.dx, c.dy + 12 * u)
      ..lineTo(c.dx - 19 * u, c.dy + 22 * u)
      ..close();
    canvas.drawPath(arrow, Paint()..color = C.cy);
    canvas.drawPath(
      arrow,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..color = C.dark,
    );
  }

  @override
  bool shouldRepaint(covariant RadarPainter old) =>
      old.markers != markers || old.rings != rings;
}
