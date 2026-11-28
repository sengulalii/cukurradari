import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_scope.dart';
import 'screens/onboarding.dart';
import 'screens/shell.dart';
import 'services/drive_session.dart';
import 'services/settings.dart';
import 'services/store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: C.bg,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  final settings = await AppSettings.load();
  final store = await PotholeStore.load();
  final session = DriveSession(settings, store);

  runApp(AppScope(
    settings: settings,
    store: store,
    session: session,
    child: MaterialApp(
      title: 'Çukur Radarı',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const _Root(),
    ),
  ));
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).settings;
    return ListenableBuilder(
      listenable: s,
      builder: (_, __) => s.onboarded ? const Shell() : const OnboardingScreen(),
    );
  }
}
