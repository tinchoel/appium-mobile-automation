@echo off
rem Copia los resultados de Allure de la ultima ejecucion local a ci-resultados\android, para que el pipeline de CI
rem genere el reporte sin tener emulador. No copia la carpeta history: el historial lo gestiona el pipeline.
rem Uso: scripts\guardar-resultados-ci.cmd   (despues de ejecutar la suite)
setlocal
cd /d "%~dp0.."

dir /b "allure-results\*-result.json" >nul 2>&1
if errorlevel 1 (
    echo No hay resultados en allure-results. Ejecutar antes la suite.
    exit /b 1
)

robocopy allure-results ci-resultados\android /MIR /XD history /NFL /NDL /NJH /NJS
rem robocopy devuelve 0 a 7 cuando copio bien y 8 o mas cuando hubo errores
if errorlevel 8 (
    echo No se pudieron copiar los resultados.
    exit /b 1
)
echo Resultados copiados a ci-resultados\android. Subirlos al repositorio con commit y push.
exit /b 0
