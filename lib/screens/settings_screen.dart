import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../app_scope.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 22, 0, 8),
        child: SectionLabel(t),
      );

  Widget _row(String title, Widget trailing, {VoidCallback? onTap, bool last = false}) =>
      InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          constraints: const BoxConstraints(minHeight: 54),
          decoration: BoxDecoration(
            border: last ? null : const Border(bottom: BorderSide(color: C.line)),
          ),
          child: Row(children: [
            Expanded(child: Text(title, style: inter(14.5, w: FontWeight.w600))),
            trailing,
          ]),
        ),
      );

  Widget _chev([String? value]) => Row(mainAxisSize: MainAxisSize.min, children: [
        if (value != null) Text(value, style: inter(13.5, color: C.mt)),
        const SizedBox(width: 4),
        const Icon(Icons.chevron_right, color: C.mt, size: 20),
      ]);

  Widget _group(List<Widget> rows) => ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(color: C.card, child: Column(children: rows)),
      );

  Future<void> _editSignature(BuildContext context) async {
    final settings = AppScope.of(context).settings;
    final ctrl = TextEditingController(text: settings.signature);
    final v = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.card,
        title: Text('İmza', style: poppins(18)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Ad Soyad'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Vazgeç')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text),
              child: const Text('Kaydet')),
        ],
      ),
    );
    if (v != null) await settings.setString('signature', v.trim());
  }

  Future<void> _confirmClear(BuildContext context) async {
    final store = AppScope.of(context).store;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.card,
        title: Text('Tüm veriler silinsin mi?', style: poppins(18)),
        content: const Text('Bu cihazdaki çukur ve yolculuk kayıtları silinir.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Vazgeç')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Sil', style: TextStyle(color: C.red))),
        ],
      ),
    );
    if (ok == true) store.clearAll();
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final s = scope.settings;
    final store = scope.store;
    return PatternBackground(
      child: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: s,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              Text('Ayarlar', style: poppins(30, height: 1.1)),
              _label('ALGILAMA'),
              _group([
                _row('Sürüşü otomatik başlat',
                    cySwitch(s.autoStart, (v) => s.setBool('autoStart', v))),
                _row('Arka planda algıla',
                    cySwitch(s.background, (v) => s.setBool('background', v))),
                _row(
                  'Hassasiyet',
                  Segmented(
                    options: const ['Düşük', 'Orta', 'Yüksek'],
                    index: s.sensitivity,
                    onChanged: (i) => s.setInt('sensitivity', i),
                  ),
                ),
                _row('Telefon yerleşimini kalibre et', _chev(),
                    last: true,
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Kalibrasyon yakında')))),
              ]),
              _label('VERİ VE GİZLİLİK'),
              _group([
                _row('Konumumu anonim tut',
                    cySwitch(s.anonymize, (v) => s.setBool('anonymize', v))),
                _row("Yalnızca Wi-Fi'de gönder",
                    cySwitch(s.wifiOnly, (v) => s.setBool('wifiOnly', v))),
                _row('Verilerimi indir', _chev(),
                    last: true,
                    onTap: () => Share.share(store.exportJson())),
              ]),
              _label('ŞİKÂYET METNİ'),
              _group([
                _row('Metin biçimi', _chev(s.formal ? 'Resmî' : 'Kısa'),
                    onTap: () => s.setBool('formal', !s.formal)),
                _row('İmza', _chev(s.signature.isEmpty ? 'Ekle' : s.signature),
                    last: true, onTap: () => _editSignature(context)),
              ]),
              _label('GELİŞTİRİCİ'),
              _group([
                _row('Örnek veri ekle', _chev(),
                    onTap: () => store.seedDemo()),
                _row('Tüm verileri sil', _chev(),
                    last: true, onTap: () => _confirmClear(context)),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
