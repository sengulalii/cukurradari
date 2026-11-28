import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../app_scope.dart';
import '../models/pothole.dart';
import '../services/drive_session.dart';
import '../services/geo.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Sürüş bitince: algılanan çukurları gözden geçir, haritaya eklenecekleri seç.
class TripSummaryScreen extends StatefulWidget {
  const TripSummaryScreen({super.key, required this.result});
  final TripResult result;

  @override
  State<TripSummaryScreen> createState() => _TripSummaryScreenState();
}

class _TripSummaryScreenState extends State<TripSummaryScreen> {
  late final List<bool> _sel =
      widget.result.hits.map((h) => !h.likelyBump).toList();

  @override
  void initState() {
    super.initState();
    for (final h in widget.result.hits) {
      streetFor(h.lat, h.lng).then((v) {
        if (v != null && mounted) setState(() => h.street = v);
      });
    }
  }

  int get _count => _sel.where((e) => e).length;

  void _save() {
    final s = AppScope.of(context);
    final chosen = <Pothole>[
      for (var i = 0; i < widget.result.hits.length; i++)
        if (_sel[i]) widget.result.hits[i],
    ];
    s.store.addAll(chosen);
    s.store.addTrip(
        TripRecord(date: DateTime.now(), km: widget.result.km, count: chosen.length));
    Nav.tab.value = 2;
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final mins = r.duration.inMinutes;
    final km = r.km.toStringAsFixed(1).replaceAll('.', ',');

    return Scaffold(
      body: PatternBackground(
        child: SafeArea(
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                children: [
                  Text('Yolculuk bitti', style: poppins(30, height: 1.1)),
                  const SizedBox(height: 6),
                  Text('$mins dk · $km km', style: inter(14, color: C.mt)),
                  const SizedBox(height: 18),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: SizedBox(
                      height: 168,
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: r.path.isNotEmpty
                              ? r.path.first
                              : const LatLng(38.4237, 27.1428),
                          initialZoom: 14,
                          initialCameraFit: r.path.length >= 2
                              ? CameraFit.coordinates(
                                  coordinates: r.path,
                                  padding: const EdgeInsets.all(30))
                              : null,
                          interactionOptions: const InteractionOptions(
                              flags: InteractiveFlag.none),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png',
                            subdomains: const ['a', 'b', 'c', 'd'],
                            userAgentPackageName: 'com.sengulalii.cukur_radari',
                          ),
                          if (r.path.length >= 2)
                            PolylineLayer(polylines: [
                              Polyline(points: r.path, strokeWidth: 4, color: C.cy),
                            ]),
                          MarkerLayer(markers: [
                            for (final h in r.hits)
                              Marker(
                                point: LatLng(h.lat, h.lng),
                                width: 54,
                                height: 54,
                                child: PotholeDot(
                                    color: h.severity.color, size: 16),
                              ),
                          ]),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text('Algılanan çukurlar', style: poppins(16)),
                  const SizedBox(height: 12),
                  if (r.hits.isEmpty)
                    Text('Bu yolculukta çukur algılanmadı.',
                        style: inter(14, color: C.mt))
                  else
                    for (var i = 0; i < r.hits.length; i++)
                      _HitRow(
                        hit: r.hits[i],
                        on: _sel[i],
                        onTap: () => setState(() => _sel[i] = !_sel[i]),
                      ),
                  const SizedBox(height: 14),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Icon(Icons.verified_user_outlined, color: C.cy, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Yalnızca seçtiğin çukur noktaları haritaya eklenir. Rotan paylaşılmaz.',
                        style: inter(13, color: C.mt, height: 1.45),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
              child: PrimaryButton(
                label: _count > 0 ? 'Haritaya ekle ($_count)' : 'Bitir',
                icon: Icons.check,
                onTap: _save,
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _HitRow extends StatelessWidget {
  const _HitRow({required this.hit, required this.on, required this.onTap});
  final Pothole hit;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = hit.severity.color;
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: on ? 1 : .65,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
              color: C.card, borderRadius: BorderRadius.circular(20)),
          child: Row(children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: on ? C.cy : Colors.transparent,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: on ? C.cy : C.line, width: 2),
              ),
              child: on
                  ? const Icon(Icons.check, size: 17, color: C.dark)
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(hit.street ?? coordText(hit.lat, hit.lng),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: inter(14.5, w: FontWeight.w600)),
                const SizedBox(height: 2),
                Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Text(fmtTime(hit.firstSeen), style: inter(12, color: C.mt)),
                  if (hit.likelyBump)
                    Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: C.orange.withOpacity(.14),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text('Hız kesici olabilir',
                          style: inter(10.5,
                              w: FontWeight.w700, color: C.orange)),
                    ),
                ]),
              ]),
            ),
            Text.rich(TextSpan(children: [
              TextSpan(text: fmtG(hit.g), style: poppins(17, w: FontWeight.w800, color: c)),
              TextSpan(text: ' g', style: poppins(11, color: c)),
            ])),
          ]),
        ),
      ),
    );
  }
}
