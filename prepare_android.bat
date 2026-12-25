@echo off
setlocal
where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter is not installed or not on PATH.
  echo Install Flutter stable, then reopen this file.
  pause
  exit /b 1
)
flutter create --platforms=android --org com.johnmagdy.yallada7 .
if errorlevel 1 goto fail
flutter pub get
if errorlevel 1 goto fail
flutter run
if errorlevel 1 goto fail
exit /b 0
:fail
echo Something went wrong. Read the Flutter error above.
pause
exit /b 1
