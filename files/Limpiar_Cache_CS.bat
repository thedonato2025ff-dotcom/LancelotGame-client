@echo off
setlocal
cd /d "%~dp0"
echo ==============================================
echo   LIMPIADOR DE CACHE - LANCELOT GAMES
echo ==============================================
tasklist /FI "IMAGENAME eq hl.exe" 2>nul | find /I "hl.exe" >nul
if not errorlevel 1 goto abierto
echo.
echo [1/3] Borrando custom.hpk (se vuelve a crear solo)...
if exist "cstrike\custom.hpk" del /f /q "cstrike\custom.hpk"
if exist "valve\custom.hpk" del /f /q "valve\custom.hpk"
echo       listo.
echo [2/3] Borrando archivos .log de mas de 7 dias...
forfiles /p "cstrike" /m *.log /d -7 /c "cmd /c del @path" >nul 2>&1
echo       listo.
echo [3/3] cstrike_downloads (archivos bajados de servidores)
if not exist "cstrike_downloads" goto fin
choice /c SN /m "Hacer copia de respaldo y limpiar cstrike_downloads"
if errorlevel 2 goto fin
for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmm"') do set STAMP=%%i
if not exist "backups" mkdir "backups"
xcopy "cstrike_downloads" "backups\cstrike_downloads_%STAMP%\" /e /i /y >nul
if errorlevel 1 goto fallo
rmdir /s /q "cstrike_downloads"
mkdir "cstrike_downloads"
echo       respaldo en: backups\cstrike_downloads_%STAMP%
goto fin
:fallo
echo       No se pudo hacer el respaldo. No se borro nada.
goto fin
:abierto
echo.
echo El juego esta abierto. Cerralo y volve a ejecutar esto.
:fin
echo.
pause
