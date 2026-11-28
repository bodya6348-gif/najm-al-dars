#!/usr/bin/env bash
# تشغيل التطبيق على هاتف متصل أو محاكي أثناء التطوير
set -euo pipefail
cd "$(dirname "$0")"
if [ ! -d android ]; then
  flutter create . --platforms=android --org com.najmaldars --project-name najm_al_dars
  flutter pub get
  dart run tool/configure_android.dart
fi
flutter run --dart-define-from-file=firebase_config.json
