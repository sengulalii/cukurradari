import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../app_scope.dart';
import '../theme.dart';
import '../widgets/common.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  Future<void> _start(BuildContext context) async {
    final settings = AppScope.of(context).settings;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text('Konum izni istenemedi (manifest/plist izinleri eksik olabilir): $e'),
      ));
      await Future<void>.delayed(const Duration(seconds: 3));
    }
    await settings.setBool('onboarded', true);
  }

  Widget _row(IconData icon, String title, String sub) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: C.cy.withOpacity(.12),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: C.cy, size: 23),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: inter(14.5, w: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(sub, style: inter(12.5, color: C.mt)),
            ]),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PatternBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 8, 28, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                flex: 5,
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: CustomPaint(
                      painter: RadarPainter(markers: const [
                        RadarMarker(-.56, -.56, C.red, 9),
                        RadarMarker(.62, -.33, C.orange, 8),
                        RadarMarker(.45, .43, C.yellow, 7),
                        RadarMarker(-.43, .37, C.red, 7),
                      ]),
                    ),
                  ),
                ),
              ),
              Text('Yolun çukurlarını', style: poppins(30, height: 1.15)),
              Text('birlikte',
                  style: poppins(30, color: C.cy, height: 1.15)),
              Text('haritalayalım',
                  style: poppins(30, color: C.cy, height: 1.15)),
              const SizedBox(height: 22),
              _row(Icons.graphic_eq, 'Telefon darbeyi hisseder',
                  'İvmeölçer yoldaki çukuru otomatik algılar'),
              _row(Icons.layers_outlined, 'Araçlar birbirini doğrular',
                  'Aynı noktayı geçen herkes haritayı güçlendirir'),
              _row(Icons.content_copy, 'Şikâyet metni hazır gelir',
                  'Sen kopyalar, istediğin kanaldan iletirsin'),
              const SizedBox(height: 6),
              PrimaryButton(label: 'Başla', onTap: () => _start(context)),
              const SizedBox(height: 12),
              Center(
                child: Text('Konum ve hareket sensörü izni istenecek',
                    style: inter(12, color: C.mt)),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
