#!/usr/bin/env bash
# بناء APK على جهازك (Linux / macOS)
set -euo pipefail
cd "$(dirname "$0")"

if [ ! -f firebase_config.json ]; then
  echo "✗ الملف firebase_config.json غير موجود. راجع README (الخطوة 3)."
  exit 1
fi

if [ ! -d android ]; then
  flutter create . --platforms=android --org com.najmaldars --project-name najm_al_dars
fi
flutter pub get
dart run tool/configure_android.dart
dart run flutter_launcher_icons
flutter build apk --release --dart-define-from-file=firebase_config.json

echo ""
echo "✓ تم! ملف APK موجود في: build/app/outputs/flutter-apk/app-release.apk"
