#!/usr/bin/env bash
# Çukur Radarı: Android/iOS izinlerini ekler. Proje kökünde çalıştır:
#   bash tools/setup_permissions.sh
set -e

MANIFEST="android/app/src/main/AndroidManifest.xml"
PLIST="ios/Runner/Info.plist"

if [ -f "$MANIFEST" ]; then
  if grep -q "ACCESS_FINE_LOCATION" "$MANIFEST"; then
    echo "Android: izinler zaten ekli."
  else
    # <manifest ...> satırından hemen sonra ekle (macOS ve Linux'ta çalışır)
    perl -0pi -e 's|(<manifest[^>]*>)|$1\n    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>\n    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>\n    <uses-permission android:name="android.permission.INTERNET"/>|' "$MANIFEST"
    echo "Android: konum ve internet izinleri eklendi."
  fi
else
  echo "Android manifest bulunamadı (flutter create . çalıştırdın mı?)"
fi

if [ -f "$PLIST" ]; then
  if grep -q "NSLocationWhenInUseUsageDescription" "$PLIST"; then
    echo "iOS: izin açıklamaları zaten ekli."
  else
    /usr/libexec/PlistBuddy -c "Add :NSLocationWhenInUseUsageDescription string 'Sürüş sırasında çukurun konumunu kaydetmek için konum gerekir.'" "$PLIST"
    /usr/libexec/PlistBuddy -c "Add :NSMotionUsageDescription string 'Yoldaki çukurları algılamak için hareket sensörü kullanılır.'" "$PLIST"
    echo "iOS: konum ve hareket açıklamaları eklendi."
  fi
else
  echo "iOS Info.plist bulunamadı."
fi
