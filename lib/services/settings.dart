import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends ChangeNotifier {
  AppSettings._(this._p);

  final SharedPreferences _p;

  static Future<AppSettings> load() async =>
      AppSettings._(await SharedPreferences.getInstance());

  bool get onboarded => _p.getBool('onboarded') ?? false;
  bool get autoStart => _p.getBool('autoStart') ?? true;
  bool get background => _p.getBool('background') ?? true;

  /// 0 = Düşük, 1 = Orta, 2 = Yüksek (algılama hassasiyeti)
  int get sensitivity => _p.getInt('sensitivity') ?? 1;
  bool get anonymize => _p.getBool('anonymize') ?? true;
  bool get wifiOnly => _p.getBool('wifiOnly') ?? false;
  bool get formal => _p.getBool('formal') ?? true;
  String get signature => _p.getString('signature') ?? '';

  /// Hassasiyete göre darbe eşiği (g). Düşük hassasiyet = daha güçlü darbe gerekir.
  double get thresholdG => const [1.2, 0.8, 0.5][sensitivity];

  Future<void> setBool(String key, bool value) async {
    await _p.setBool(key, value);
    notifyListeners();
  }

  Future<void> setInt(String key, int value) async {
    await _p.setInt(key, value);
    notifyListeners();
  }

  Future<void> setString(String key, String value) async {
    await _p.setString(key, value);
    notifyListeners();
  }
}
