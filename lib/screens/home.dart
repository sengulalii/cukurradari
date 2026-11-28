import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../app_scope.dart';
import '../models/pothole.dart';
import '../services/geo.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'drive.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Position? _pos;
  String _place = 'İzmir';

  @override
  void initState() {
    super.initState();
    _locate();
  }

  Future<void> _locate() async {
    try {
      final perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return;
      }
      final p = await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
              timeLimit: Duration(seconds: 8),
            ),
          );
      final name = await placeName(p.latitude, p.longitude);
      if (!mounted) return;
      setState(() {
        _pos = p;
        if (name != null) _place = name;
      });
    } catch (_) {}
  }

  double _distTo(Pothole p) {
    final lat = _pos?.latitude ?? 38.4192;
    final lng = _pos?.longitude ?? 27.1287;
    return Geolocator.distanceBetween(lat, lng, p.lat, p.lng);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context).store;
    return PatternBackground(
      child: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final near = store.items.where((e) => !e.repaired).toList()
              ..sort((a, b) => _distTo(a).compareTo(_distTo(b)));
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Pill(_place, icon: Icons.place_outlined, fg: C.tx),
                ),
                const SizedBox(height: 16),
                Text('Yolları', style: poppins(30, height: 1.12)),
                Text('birlikte iyileştirelim',
                    style: poppins(30, color: C.cy, height: 1.12)),
                const SizedBox(height: 22),
                AppCard(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SizedBox(
                      height: 124,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: RadarPainter(rings: 3, markers: const [
                          RadarMarker(-.72, -.2, C.red, 11),
                          RadarMarker(.66, .2, C.orange, 10),
                          RadarMarker(.34, -.6, C.yellow, 8),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('Sürüş modu kapalı', style: poppins(17)),
                    const SizedBox(height: 2),
                    Text('Telefonu araca sabitle, yola çık.',
                        style: inter(12.5, color: C.mt)),
                    const SizedBox(height: 14),
                    PrimaryButton(
                      label: 'Sürüşü başlat',
                      icon: Icons.play_arrow_rounded,
                      compact: true,
                      onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const DriveScreen())),
                    ),
                  ]),
                ),
                const SizedBox(height: 22),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Yakınındaki çukurlar', style: poppins(16)),
                  GestureDetector(
                    onTap: () => Nav.tab.value = 1,
                    child: Text('Hepsi',
                        style: inter(13, w: FontWeight.w600, color: C.cy)),
                  ),
                ]),
                const SizedBox(height: 6),
                if (near.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Text(
                      'Henüz çukur yok. Bir sürüşe çık; algılananlar burada listelenir.',
                      style: inter(13.5, color: C.mt, height: 1.5),
                    ),
                  )
                else
                  for (var i = 0; i < near.length && i < 3; i++)
                    _NearRow(
                      pothole: near[i],
                      dist: _distTo(near[i]),
                      last: i == 2 || i == near.length - 1,
                      onTap: () {
                        Nav.focus.value = near[i];
                        Nav.tab.value = 1;
                      },
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NearRow extends StatelessWidget {
  const _NearRow({
    required this.pothole,
    required this.dist,
    required this.last,
    required this.onTap,
  });
  final Pothole pothole;
  final double dist;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = pothole.severity;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: last ? null : const Border(bottom: BorderSide(color: C.line)),
        ),
        child: Row(children: [
          IconBox(Icons.warning_amber_rounded, s.color),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                pothole.street ?? coordText(pothole.lat, pothole.lng),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: inter(14.5, w: FontWeight.w600),
              ),
              Text('${fmtDist(dist)} · ${fmtG(pothole.g)} g',
                  style: inter(12.5, color: C.mt)),
            ]),
          ),
          SevTag(s),
        ]),
      ),
    );
  }
}
