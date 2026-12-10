@echo off
rem Arma el paquete de entrega del reporte: reporte-allure-6.4.zip.
rem Parte de allure-results de la ultima ejecucion local (que ya trae el historial), regenera el reporte con Maven,
rem y junta el reporte, el informe, el LEEME, el script de apertura y las evidencias.
rem Uso: scripts\empaquetar-entrega-6.4.cmd   (despues de ejecutar scripts\reporte-con-historial.cmd dos veces)
setlocal EnableExtensions
cd /d "%~dp0.."

set "OUT=entrega-6.4"
set "ZIP=reporte-allure-6.4.zip"

dir /b "allure-results\*-result.json" >nul 2>&1
if errorlevel 1 (
    echo No hay resultados en allure-results. Ejecutar antes scripts\reporte-con-historial.cmd.
    exit /b 1
)
if not exist "allure-results\history" (
    echo Falta allure-results\history: el reporte saldria sin historial. Ejecutar scripts\reporte-con-historial.cmd.
    exit /b 1
)

if exist "%OUT%" rmdir /s /q "%OUT%"
if exist "%ZIP%" del /q "%ZIP%"
mkdir "%OUT%\evidencias"

echo [1/5] Escribiendo los datos del entorno.
call scripts\escribir-entorno.cmd allure-results

echo [2/5] Regenerando el reporte con Maven.
call mvn allure:report > "%OUT%\evidencias\generacion-reporte.log" 2>&1
set RC=%ERRORLEVEL%
type "%OUT%\evidencias\generacion-reporte.log"
if not "%RC%"=="0" (
    echo No se pudo generar el reporte.
    exit /b 1
)

echo [3/5] Comprobando el historial.
powershell -NoProfile -Command "$n=(Get-Content 'allure-report\history\history-trend.json' -Raw | ConvertFrom-Json).Count; Write-Host ('Entradas en history-trend.json: ' + $n); if ($n -lt 2) { Write-Host 'ATENCION: el historial tiene menos de 2 ejecuciones.' }"

echo [4/5] Juntando los archivos del paquete.
xcopy "allure-report" "%OUT%\allure-report" /e /i /q /y >nul
copy /y "entrega-reporte\LEEME.md" "%OUT%\LEEME.md" >nul
copy /y "entrega-reporte\abrir-reporte.cmd" "%OUT%\abrir-reporte.cmd" >nul
for %%n in (24 25 26 27 28) do (
    if exist "docs\capturas\%%n-*.png" (
        copy /y "docs\capturas\%%n-*.png" "%OUT%\evidencias\" >nul
    ) else (
        echo ATENCION: falta la captura %%n en docs\capturas
    )
)
if exist "docs\evidencias-6.4" xcopy "docs\evidencias-6.4" "%OUT%\evidencias" /e /i /q /y >nul

set "COMMIT=desconocido"
for /f %%i in ('git rev-parse HEAD 2^>nul') do set "COMMIT=%%i"
for /f "delims=" %%i in ('powershell -NoProfile -Command "Get-Date -Format 'yyyy-MM-dd HH:mm'"') do set "FECHA=%%i"
for /f "delims=" %%i in ('powershell -NoProfile -Command "Get-Date -Format 'yyyyMMdd-HHmm'"') do set "ID=ALLURE-ANDROID-%%i"
powershell -NoProfile -ExecutionPolicy Bypass -Command "(Get-Content -Raw -Encoding UTF8 'entrega-reporte\INFORME.plantilla.md').Replace('{{COMMIT}}','%COMMIT%').Replace('{{FECHA}}','%FECHA%').Replace('{{ID}}','%ID%') | Set-Content -Encoding UTF8 '%OUT%\INFORME.md'"

echo [5/5] Comprimiendo en %ZIP%.
powershell -NoProfile -ExecutionPolicy Bypass -Command "Compress-Archive -Path '%OUT%\*' -DestinationPath '%ZIP%' -Force"
if errorlevel 1 (
    echo No se pudo crear %ZIP%.
    exit /b 1
)

echo Listo: %ZIP%  Identificador: %ID%  Commit: %COMMIT%
exit /b 0
