@echo off
setlocal
flutter pub get
if errorlevel 1 goto fail
flutter analyze --no-fatal-infos --no-fatal-warnings
if errorlevel 1 goto fail
flutter test
if errorlevel 1 goto fail
flutter build apk --release
if errorlevel 1 goto fail
echo APK: build\app\outputs\flutter-apk\app-release.apk
pause
exit /b 0
:fail
echo Build failed. Read the Flutter error above.
pause
exit /b 1
