import 'package:flutter/material.dart';

import 'models/pothole.dart';
import 'services/drive_session.dart';
import 'services/settings.dart';
import 'services/store.dart';

/// Uygulama genelindeki servislere erişim.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.settings,
    required this.store,
    required this.session,
    required super.child,
  });

  final AppSettings settings;
  final PotholeStore store;
  final DriveSession session;

  static AppScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!;

  @override
  bool updateShouldNotify(AppScope oldWidget) => false;
}

/// Sekmeler arası basit yönlendirme.
class Nav {
  /// 0 Ana, 1 Harita, 2 Katkın, 3 Ayarlar
  static final ValueNotifier<int> tab = ValueNotifier<int>(0);

  /// Haritada odaklanacak çukur.
  static final ValueNotifier<Pothole?> focus = ValueNotifier<Pothole?>(null);
}
