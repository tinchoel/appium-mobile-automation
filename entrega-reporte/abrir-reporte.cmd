@echo off
rem Abre el reporte de Allure de este paquete. Descomprimir el ZIP completo antes de ejecutar este archivo.
rem El reporte no funciona con doble clic en index.html: necesita un servidor web local. Este script levanta uno.
setlocal
cd /d "%~dp0"
if not exist "allure-report\index.html" (
    echo No se encuentra allure-report\index.html. Descomprimir el ZIP completo y ejecutar este archivo desde la carpeta descomprimida.
    exit /b 1
)
set PORT=8765
set "URL=http://localhost:%PORT%/"

rem Opcion 1: servidor incluido en JDK 18 o superior
set "JWEB="
where jwebserver >nul 2>&1 && set "JWEB=jwebserver"
if not defined JWEB if defined JAVA_HOME if exist "%JAVA_HOME%\bin\jwebserver.exe" set "JWEB=%JAVA_HOME%\bin\jwebserver.exe"
if defined JWEB (
    echo Abriendo %URL% - para cerrar el servidor presionar Ctrl+C
    start "" cmd /c "timeout /t 2 >nul & start %URL%"
    "%JWEB%" -d "%CD%\allure-report" -p %PORT%
    exit /b 0
)

rem Opcion 2: Python 3
where python >nul 2>&1
if not errorlevel 1 (
    echo Abriendo %URL% - para cerrar el servidor presionar Ctrl+C
    start "" cmd /c "timeout /t 2 >nul & start %URL%"
    python -m http.server %PORT% --directory allure-report
    exit /b 0
)

rem Opcion 3: Allure CLI instalado
where allure >nul 2>&1
if not errorlevel 1 (
    allure open allure-report
    exit /b 0
)

echo No se encontro un servidor web. Instalar JDK 18 o superior, Python 3 o Allure CLI, y volver a ejecutar este archivo.
exit /b 1
