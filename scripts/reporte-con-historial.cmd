@echo off
rem Ejecuta la suite, recupera el historial anterior, genera el reporte Allure y guarda el historial actualizado.
rem Uso: scripts\reporte-con-historial.cmd android^|ios [argumentos adicionales de Maven]
rem El primer argumento solo elige la carpeta del historial. No configura Appium ni selecciona un dispositivo.
rem El codigo de salida es el de las pruebas: 0 si pasaron todas, distinto de 0 si alguna fallo.
setlocal EnableExtensions
cd /d "%~dp0.."

set "PLATFORM=%~1"
if /i "%PLATFORM%"=="android" (set "PLATFORM=android" & goto plataforma_ok)
if /i "%PLATFORM%"=="ios" (set "PLATFORM=ios" & goto plataforma_ok)
echo Uso: scripts\reporte-con-historial.cmd android^|ios [argumentos adicionales de Maven]
exit /b 2

:plataforma_ok
set "EXTRA="
shift
:leer_argumentos
if "%~1"=="" goto argumentos_listos
set EXTRA=%EXTRA% "%~1"
shift
goto leer_argumentos
:argumentos_listos

set "RESULTS=allure-results"
set "REPORT=allure-report"
set "CACHE=.allure-history\%PLATFORM%"

if not exist "%CACHE%" mkdir "%CACHE%"
if exist allure-report.zip del /q allure-report.zip

echo [1/5] Ejecutando la suite. mvn clean borra target, allure-results y allure-report.
call mvn clean test "-Dtest=CucumberTestRunner" %EXTRA%
set TEST_RC=%ERRORLEVEL%

dir /b "%RESULTS%\*-result.json" >nul 2>&1
if errorlevel 1 (
    echo No hay resultados de Allure para generar el reporte.
    exit /b 1
)

call scripts\escribir-entorno.cmd "%RESULTS%"

echo [2/5] Recuperando el historial de %PLATFORM%.
if exist "%RESULTS%\history" rmdir /s /q "%RESULTS%\history"
if exist "%CACHE%\history" (
    xcopy "%CACHE%\history" "%RESULTS%\history" /e /i /q /y >nul
    echo Historial recuperado para %PLATFORM%.
) else (
    echo Primera ejecucion sin historial previo para %PLATFORM%.
)

echo [3/5] Generando el reporte en %REPORT%.
call mvn allure:report
if errorlevel 1 (
    echo No se pudo generar el reporte de Allure.
    exit /b 1
)
if not exist "%REPORT%\history" (
    echo El reporte no genero la carpeta history. Revisar la version de Allure y los mensajes anteriores.
    exit /b 1
)

echo [4/5] Guardando el historial actualizado en %CACHE%\history.
if exist "%CACHE%\history.next" rmdir /s /q "%CACHE%\history.next"
xcopy "%REPORT%\history" "%CACHE%\history.next" /e /i /q /y >nul
if exist "%CACHE%\history" rmdir /s /q "%CACHE%\history"
ren "%CACHE%\history.next" history

echo [5/5] Comprimiendo allure-report en allure-report.zip.
powershell -NoProfile -ExecutionPolicy Bypass -Command "Compress-Archive -Path 'allure-report' -DestinationPath 'allure-report.zip' -Force"
if errorlevel 1 (
    echo No se pudo crear allure-report.zip.
    exit /b 1
)

echo Reporte: %REPORT%. Historial: %CACHE%\history. Codigo de salida de Maven: %TEST_RC%
exit /b %TEST_RC%
