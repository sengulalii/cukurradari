import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../app_scope.dart';
import '../models/pothole.dart';
import '../services/geo.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'complaint_screen.dart';

enum _Filter { all, high, medium, repaired }

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _map = MapController();
  _Filter _filter = _Filter.all;
  Pothole? _selected;

  static const _izmir = LatLng(38.4237, 27.1428);

  @override
  void initState() {
    super.initState();
    Nav.focus.addListener(_onFocus);
  }

  @override
  void dispose() {
    Nav.focus.removeListener(_onFocus);
    super.dispose();
  }

  void _onFocus() {
    final p = Nav.focus.value;
    if (p == null) return;
    setState(() => _selected = p);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        _map.move(LatLng(p.lat, p.lng), 16);
      } catch (_) {}
    });
    Nav.focus.value = null;
  }

  bool _match(Pothole p) {
    switch (_filter) {
      case _Filter.all:
        return true;
      case _Filter.high:
        return !p.repaired && p.severity == Severity.high;
      case _Filter.medium:
        return !p.repaired && p.severity == Severity.medium;
      case _Filter.repaired:
        return p.repaired;
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context).store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final shown = store.items.where(_match).toList();
        final sel = (_selected != null && store.items.contains(_selected))
            ? _selected
            : null;
        final center = store.items.isNotEmpty
            ? LatLng(store.items.last.lat, store.items.last.lng)
            : _izmir;

        return Stack(children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter: center,
                initialZoom: 14,
                onTap: (_, __) => setState(() => _selected = null),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png',
                  subdomains: const ['a', 'b', 'c', 'd'],
                  userAgentPackageName: 'com.sengulalii.cukur_radari',
                ),
                MarkerLayer(markers: [
                  for (final p in shown)
                    Marker(
                      point: LatLng(p.lat, p.lng),
                      width: 66,
                      height: 66,
                      child: GestureDetector(
                        onTap: () => setState(() => _selected = p),
                        child: PotholeDot(
                          color: p.repaired ? C.cy : p.severity.color,
                          size: 20,
                          selected: p == sel,
                        ),
                      ),
                    ),
                ]),
                const SimpleAttributionWidget(
                  source: Text('© OpenStreetMap · © CARTO'),
                ),
              ],
            ),
          ),
          // Üst: başlık + filtreler
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [C.bg, C.bg.withOpacity(.85), C.bg.withOpacity(0)],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 22),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Çukur haritası', style: poppins(30, height: 1.1)),
                    const SizedBox(height: 4),
                    Text('${store.items.length} nokta · bu cihazdaki veriler',
                        style: inter(14, color: C.mt)),
                    const SizedBox(height: 14),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(children: [
                        for (final f in _Filter.values) ...[
                          GestureDetector(
                            onTap: () => setState(() => _filter = f),
                            child: Pill(
                              const {
                                _Filter.all: 'Hepsi',
                                _Filter.high: 'Yüksek',
                                _Filter.medium: 'Orta',
                                _Filter.repaired: 'Onarıldı',
                              }[f]!,
                              fg: f == _filter ? C.dark : C.tx,
                              bg: f == _filter ? C.cy : const Color(0x14FFFFFF),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ]),
                    ),
                  ]),
                ),
              ),
            ),
          ),
          // Alt: seçili çukur kartı
          Positioned(
            left: 14,
            right: 14,
            bottom: 14,
            child: sel != null
                ? _DetailCard(pothole: sel, store: store)
                : store.items.isEmpty
                    ? AppCard(
                        child: Text(
                          'Henüz çukur yok. Sürüşe çık ya da Ayarlar > Geliştirici bölümünden örnek veri ekle.',
                          style: inter(13.5, color: C.mt, height: 1.5),
                        ),
                      )
                    : const SizedBox.shrink(),
          ),
        ]);
      },
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.pothole, required this.store});
  final Pothole pothole;
  final dynamic store;

  Widget _stat(String a, String b) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
              color: C.inset, borderRadius: BorderRadius.circular(14)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(a, style: poppins(19, w: FontWeight.w800)),
            Text(b, style: inter(11.5, color: C.mt)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final p = pothole;
    final color = p.repaired ? C.cy : p.severity.color;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      decoration: BoxDecoration(
        color: C.card,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 30)],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          IconBox(p.repaired ? Icons.build_outlined : Icons.warning_amber_rounded,
              color,
              size: 46),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.street ?? 'Konum bilgisi',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: poppins(16)),
              Text(coordText(p.lat, p.lng), style: inter(12.5, color: C.mt)),
            ]),
          ),
          if (p.repaired)
            Text('Onarıldı',
                style: inter(12, w: FontWeight.w700, color: C.cy))
          else
            SevTag(p.severity, upper: true),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          _stat('${p.passes}', p.passes == 1 ? 'kez tespit' : 'kez tespit'),
          const SizedBox(width: 8),
          _stat(p.daysOpen == 0 ? 'Bugün' : '${p.daysOpen} gün', 'açık kaldı'),
          const SizedBox(width: 8),
          _stat('${fmtG(p.g)} g', 'darbe şiddeti'),
        ]),
        const SizedBox(height: 14),
        PrimaryButton(
          label: 'Şikâyet metni oluştur',
          icon: Icons.content_copy,
          compact: true,
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ComplaintScreen(pothole: p))),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => store.setRepaired(p, !p.repaired),
          child: Text(
            p.repaired ? 'Tekrar açık olarak işaretle' : 'Onarıldı olarak işaretle',
            style: inter(13, w: FontWeight.w600, color: C.mt),
          ),
        ),
      ]),
    );
  }
}
