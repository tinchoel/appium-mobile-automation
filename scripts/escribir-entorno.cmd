@echo off
rem Escribe environment.properties en la carpeta de resultados de Allure, para que el reporte muestre el entorno.
rem Uso: scripts\escribir-entorno.cmd carpeta-de-resultados
rem Los valores fijos corresponden al entorno real de este proyecto. Si cambia el emulador o una version, actualizarlos aqui.
setlocal
set "DEST=%~1"
if "%DEST%"=="" (
    echo Uso: scripts\escribir-entorno.cmd carpeta-de-resultados
    exit /b 2
)
set "COMMIT=desconocido"
for /f %%i in ('git rev-parse --short HEAD 2^>nul') do set "COMMIT=%%i"
(
echo Plataforma=Android
echo Dispositivo=Emulador emulator-5554
echo Sistema.operativo=Android 16 - API 36
echo Aplicacion=My Demo App - com.saucelabs.mydemoapp.android
echo Appium=3.8.0
echo UiAutomator2=8.7.0
echo Cliente.Appium.Java=10.1.1
echo Cucumber=7.20.1
echo Allure.adaptador=2.29.1
echo Allure.Report=2.29.0
echo Java=17
echo Commit=%COMMIT%
echo Exclusiones=Escenarios con @known-issue - 3 ejecuciones
) > "%DEST%\environment.properties"
exit /b 0
