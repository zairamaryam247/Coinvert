@echo off
echo ========================================
echo   CoinVert App Icon Setup
echo ========================================
echo.

cd /d "%~dp0"

echo Checking if icon files exist...
if not exist "assets\icon\app_icon.png" (
    echo ERROR: app_icon.png not found!
    echo Please download it from the HTML generator first.
    echo Location: assets\icon\generate_icon.html
    pause
    exit /b 1
)

if not exist "assets\icon\app_icon_foreground.png" (
    echo ERROR: app_icon_foreground.png not found!
    echo Please download it from the HTML generator first.
    echo Location: assets\icon\generate_icon.html
    pause
    exit /b 1
)

echo Icon files found! Generating app icons...
echo.

call flutter pub get

echo.
echo Generating icons for Android and iOS...
call dart run flutter_launcher_icons

echo.
echo ========================================
echo   SUCCESS! Icons generated!
echo ========================================
echo.
echo Now run: flutter run
echo Or rebuild your app to see the new icon.
echo.
pause

