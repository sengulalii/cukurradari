import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../theme.dart';
import 'contribution.dart';
import 'drive.dart';
import 'home.dart';
import 'map_screen.dart';
import 'settings_screen.dart';

class Shell extends StatelessWidget {
  const Shell({super.key});

  static const _pages = <Widget>[
    HomeScreen(),
    MapScreen(),
    ContributionScreen(),
    SettingsScreen(),
  ];

  void _drive(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const DriveScreen()));
  }

  @override
  Widget build(BuildContext context) {
    // AppScope bağımlılığı: servislerin hazır olduğundan emin ol.
    AppScope.of(context);
    return ValueListenableBuilder<int>(
      valueListenable: Nav.tab,
      builder: (context, index, _) => Scaffold(
        body: IndexedStack(index: index, children: _pages),
        bottomNavigationBar: _TabBar(
          index: index,
          onTap: (i) => Nav.tab.value = i,
          onDrive: () => _drive(context),
        ),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({
    required this.index,
    required this.onTap,
    required this.onDrive,
  });
  final int index;
  final ValueChanged<int> onTap;
  final VoidCallback onDrive;

  Widget _item(int i, IconData icon, String label) {
    final c = index == i ? C.cy : C.mt;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(i),
        child: Padding(
          padding: const EdgeInsets.only(top: 22),
          child: Column(children: [
            Icon(icon, size: 25, color: c),
            const SizedBox(height: 5),
            Text(label, style: inter(10.5, w: FontWeight.w600, color: c)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: C.bg,
          border: Border(top: BorderSide(color: C.line)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 92,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _item(0, Icons.home_outlined, 'Ana'),
              _item(1, Icons.map_outlined, 'Harita'),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onDrive,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: C.cy,
                          shape: BoxShape.circle,
                          border: Border.all(color: C.bg, width: 5),
                          boxShadow: [
                            BoxShadow(
                                color: C.cy.withOpacity(.45), blurRadius: 24),
                          ],
                        ),
                        child: const Icon(Icons.track_changes,
                            color: C.dark, size: 28),
                      ),
                      const SizedBox(height: 4),
                      Text('Sürüş',
                          style: inter(10.5, w: FontWeight.w600, color: C.cy)),
                    ]),
                  ),
                ),
              ),
              _item(2, Icons.person_outline, 'Katkın'),
              _item(3, Icons.settings_outlined, 'Ayarlar'),
            ]),
          ),
        ),
      );
}
