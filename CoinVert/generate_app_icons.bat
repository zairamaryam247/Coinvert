@echo off
cd /d "%~dp0"
echo.
echo ==========================================
echo    Generating CoinVert App Icons...
echo ==========================================
echo.

REM Check if files exist
if not exist "assets\icon\app_icon.png" (
    echo [ERROR] app_icon.png not found!
    echo Please download and place it in: assets\icon\
    pause
    exit /b 1
)

if not exist "assets\icon\app_icon_foreground.png" (
    echo [ERROR] app_icon_foreground.png not found!
    echo Please download and place it in: assets\icon\
    pause
    exit /b 1
)

echo [OK] Icon files found!
echo.
echo Running flutter pub get...
call flutter pub get

echo.
echo Generating app icons...
call dart run flutter_launcher_icons

echo.
echo ==========================================
echo    SUCCESS! Icons Generated! ✓
echo ==========================================
echo.
echo Now run: flutter clean
echo Then: flutter run
echo.
pause

