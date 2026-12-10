@echo off
rem Ejecuta la suite completa de Cucumber, genera el reporte Allure y lo comprime en allure-report.zip.
rem Requisitos: emulador en marcha y servidor appium corriendo. Uso: ejecutar-suite.cmd (desde la raiz del proyecto).
rem El codigo de salida es el de las pruebas: 0 si pasaron todas, distinto de 0 si alguna fallo.
setlocal
cd /d "%~dp0"

if exist allure-report.zip del /q allure-report.zip

echo [1/3] Ejecutando la suite. mvn clean borra target, allure-results y allure-report.
call mvn clean test "-Dtest=CucumberTestRunner"
set TEST_RC=%ERRORLEVEL%

if not exist allure-results\ (
    echo No se generaron resultados de Allure. Se omite el reporte.
    exit /b %TEST_RC%
)

echo [2/3] Generando el reporte en allure-report.
call mvn allure:report
if errorlevel 1 (
    echo No se pudo generar el reporte de Allure.
    exit /b 1
)

echo [3/3] Comprimiendo allure-report en allure-report.zip.
powershell -NoProfile -ExecutionPolicy Bypass -Command "Compress-Archive -Path 'allure-report' -DestinationPath 'allure-report.zip' -Force"
if errorlevel 1 (
    echo No se pudo crear allure-report.zip.
    exit /b 1
)

echo Listo. Reporte en allure-report y comprimido en allure-report.zip. Para verlo: mvn allure:serve
exit /b %TEST_RC%
