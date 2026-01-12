@echo off
cd /d "%~dp0"
echo.
echo ==========================================
echo    CoinVert Icon Files Check
echo ==========================================
echo.
if exist "assets\icon\app_icon.png" (
    echo [OK] app_icon.png FOUND!
) else (
    echo [MISSING] app_icon.png NOT found!
    echo Please download from: assets\icon\generate_icon.html
)
echo.
if exist "assets\icon\app_icon_foreground.png" (
    echo [OK] app_icon_foreground.png FOUND!
) else (
    echo [MISSING] app_icon_foreground.png NOT found!
    echo Please download from: assets\icon\generate_icon.html
)
echo.
echo ==========================================
pause

