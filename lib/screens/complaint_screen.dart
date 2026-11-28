import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:share_plus/share_plus.dart';

import '../app_scope.dart';
import '../models/pothole.dart';
import '../services/complaint.dart';
import '../services/geo.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Şikâyet metnini üretir. Hiçbir yere göndermez: kopyala ya da paylaş.
class ComplaintScreen extends StatefulWidget {
  const ComplaintScreen({super.key, required this.pothole});
  final Pothole pothole;

  @override
  State<ComplaintScreen> createState() => _ComplaintScreenState();
}

class _ComplaintScreenState extends State<ComplaintScreen> {
  late bool _formal;
  bool _mapLink = true;
  bool _editing = false;
  bool _edited = false;
  late final TextEditingController _ctrl;
  bool _ready = false;

  Pothole get p => widget.pothole;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final s = AppScope.of(context);
    _formal = s.settings.formal;
    _ctrl = TextEditingController(text: _compose());
    if (p.street == null) {
      streetFor(p.lat, p.lng).then((v) {
        if (v == null || !mounted) return;
        p.street = v;
        s.store.touch();
        if (!_edited) setState(() => _ctrl.text = _compose());
      });
    }
  }

  String _compose() => ComplaintBuilder.build(
        p,
        formal: _formal,
        mapLink: _mapLink,
        street: p.street,
        signature: AppScope.of(context).settings.signature,
      );

  void _regen() {
    if (_edited) return; // kullanıcı elle düzenlediyse ezme
    setState(() => _ctrl.text = _compose());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _ctrl.text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Metin kopyalandı')));
  }

  @override
  Widget build(BuildContext context) {
    final point = LatLng(p.lat, p.lng);
    return Scaffold(
      body: PatternBackground(
        child: SafeArea(
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                    ),
                  ),
                  Text('Şikâyet metni', style: poppins(30, height: 1.1)),
                  Text('hazır', style: poppins(30, color: C.cy, height: 1.1)),
                  const SizedBox(height: 6),
                  Text('Gönderim yapılmaz; metni sen iletirsin.',
                      style: inter(14, color: C.mt)),
                  const SizedBox(height: 18),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: SizedBox(
                      height: 120,
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: point,
                          initialZoom: 16,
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
                          MarkerLayer(markers: [
                            Marker(
                              point: point,
                              width: 66,
                              height: 66,
                              child: PotholeDot(color: p.severity.color, size: 20),
                            ),
                          ]),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        Pill(p.severity.label,
                            icon: Icons.warning_amber_rounded,
                            fg: p.severity.color,
                            bg: p.severity.color.withOpacity(.16)),
                        Pill('${p.passes} tespit',
                            icon: Icons.directions_car_outlined),
                        Pill(p.daysOpen == 0 ? 'bugün' : '${p.daysOpen} gün',
                            icon: Icons.schedule),
                      ]),
                      const SizedBox(height: 16),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const SectionLabel('METİN'),
                        Segmented(
                          options: const ['Resmî', 'Kısa'],
                          index: _formal ? 0 : 1,
                          onChanged: (i) {
                            _formal = i == 0;
                            _edited = false;
                            _regen();
                          },
                        ),
                      ]),
                      const SizedBox(height: 10),
                      if (_editing)
                        TextField(
                          controller: _ctrl,
                          maxLines: null,
                          onChanged: (_) => _edited = true,
                          style: inter(14, color: const Color(0xFFD4E0EA), height: 1.5),
                          decoration: const InputDecoration(
                              border: InputBorder.none, isDense: true),
                        )
                      else
                        Text(_ctrl.text,
                            style: inter(14,
                                color: const Color(0xFFD4E0EA), height: 1.5)),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () => setState(() => _editing = !_editing),
                        child: Text(_editing ? 'Düzenlemeyi bitir' : 'Metni düzenle',
                            style: inter(13, w: FontWeight.w600, color: C.cy)),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                    radius: 22,
                    child: Row(children: [
                      Expanded(
                        child: Text('Harita bağlantısını ekle',
                            style: inter(14.5, w: FontWeight.w600)),
                      ),
                      cySwitch(_mapLink, (v) {
                        _mapLink = v;
                        _regen();
                      }),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      'Metni belediyenin şikâyet kanalına yapıştırabilir ya da mesaj uygulamalarıyla paylaşabilirsin.',
                      style: inter(12.5, color: C.mt, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Row(children: [
                Expanded(
                  flex: 135,
                  child: PrimaryButton(
                      label: 'Metni kopyala',
                      icon: Icons.content_copy,
                      compact: true,
                      onTap: _copy),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 100,
                  child: PrimaryButton(
                    label: 'Paylaş',
                    icon: Icons.share_outlined,
                    outlined: true,
                    compact: true,
                    onTap: () => Share.share(_ctrl.text),
                  ),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
