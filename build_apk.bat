@echo off
chcp 65001 >nul
REM بناء APK على Windows
cd /d "%~dp0"

if not exist firebase_config.json (
  echo الملف firebase_config.json غير موجود. راجع README - الخطوة 3
  exit /b 1
)

if not exist android (
  call flutter create . --platforms=android --org com.najmaldars --project-name najm_al_dars || exit /b 1
)
call flutter pub get || exit /b 1
call dart run tool/configure_android.dart || exit /b 1
call dart run flutter_launcher_icons || exit /b 1
call flutter build apk --release --dart-define-from-file=firebase_config.json || exit /b 1

echo.
echo تم! ملف APK موجود في: build\app\outputs\flutter-apk\app-release.apk
