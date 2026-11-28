# Çukur Radarı

Araçtaki telefonun ivmeölçeriyle yoldaki çukur ve bozuklukları otomatik algılar, harita üzerinde toplar ve **hazır şikâyet metni** üretir. Metin hiçbir yere otomatik gönderilmez; kullanıcı kopyalar ya da paylaşır. (Belediye API entegrasyonu şimdilik yok.)

## Ekranlar

| Ekran | Dosya |
|---|---|
| Karşılama | `lib/screens/onboarding.dart` |
| Ana | `lib/screens/home.dart` |
| Sürüş modu (sahte-3D yol + uyarı) | `lib/screens/drive.dart` |
| Harita (CARTO dark + işaretçiler + filtre) | `lib/screens/map_screen.dart` |
| Şikâyet metni (Resmî/Kısa, kopyala, paylaş) | `lib/screens/complaint_screen.dart` |
| Yolculuk özeti (çukurları onayla/ele) | `lib/screens/trip_summary.dart` |
| Katkın | `lib/screens/contribution.dart` |
| Ayarlar | `lib/screens/settings_screen.dart` |

## Kurulum

Platform klasörleri (`android/`, `ios/`) repoda yok; ilk kurulumda üretilir:

```bash
flutter create . --org com.sengulalii --project-name cukur_radari
flutter pub get
flutter test
flutter run
```

### İzinler

**Android** – `android/app/src/main/AndroidManifest.xml` içindeki `<manifest>` altına:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.INTERNET"/>
```

**iOS** – `ios/Runner/Info.plist` içine:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Sürüş sırasında çukurun konumunu kaydetmek için konum gerekir.</string>
<key>NSMotionUsageDescription</key>
<string>Yoldaki çukurları algılamak için hareket sensörü kullanılır.</string>
```

## Algılama nasıl çalışır?

`lib/services/drive_session.dart`

- GPS (`geolocator`) + yerçekimsiz ivmeölçer (`sensors_plus`, `userAccelerometerEventStream`).
- Hız **15 km/s altındaysa** darbe sayılmaz (telefon elde sallanırken yanlış pozitifi azaltır).
- Darbe büyüklüğü (g) ayarlardaki hassasiyet eşiğini geçerse aday olur: Düşük 1,2 g · Orta 0,8 g · Yüksek 0,5 g.
- Şiddet: < 0,8 g Düşük · 0,8–1,4 g Orta · ≥ 1,4 g Yüksek.
- Aynı çukur için 2 sn bekleme; 15 m içindeki tekrarlar aynı çukura birleşir (`passes` artar).
- 15–20 km/s arası hafif darbeler "Hız kesici olabilir" diye işaretlenir ve yolculuk özetinde varsayılan olarak seçili gelmez.
- Sürüş ekranında radara **uzun basınca** test darbesi üretilir (arabaya binmeden denemek için).
- Ayarlar > Geliştirici > "Örnek veri ekle" İzmir'de örnek çukurlar ekler.

> Eşikler başlangıç değeridir; gerçek yolda test edilip ayarlanmalı. Telefonun araçtaki yönü/sabitlenmesi sonucu etkiler (kalibrasyon ekranı henüz yok).

## Şu an olmayanlar / sonraki adımlar

- **Backend yok.** Veriler cihazda (`shared_preferences`) tutulur. "Araç doğruladı" sayısı bu yüzden şimdilik cihazdaki tespit sayısıdır. Çok araçlı doğrulama için Firestore/REST + konum kümeleme gerekir (`PotholeStore` arkasına eklenebilir).
- **Arka planda algılama ve otomatik başlatma** ayarları kaydediliyor ama henüz uygulanmıyor (Android foreground service / iOS background location gerekir).
- "Onarıldı" şimdilik elle işaretlenir; ileride aynı noktadan çukursuz geçen araçlardan otomatik çıkarılabilir.
- Telefon yerleşimi kalibrasyonu.
- Harita karoları CARTO dark basemap'tir (© OpenStreetMap · © CARTO). Yayına çıkmadan önce kullanım şartlarını kontrol et ya da kendi karo sağlayıcına geç.
