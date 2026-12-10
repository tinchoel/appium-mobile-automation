# Verificación de descompresión

| Dato | Valor |
|------|-------|
| ZIP verificado | `reporte-allure-6.4.zip` (identificador `ALLURE-ANDROID-20261210-1415`) |
| Descomprimido en | Carpeta Descargas de Windows, fuera de la carpeta del proyecto |
| Fecha | 10/12/2026 |
| Forma de apertura | `abrir-reporte.cmd`, que levanta un servidor local en `http://localhost:8765/` |
| Captura | `28-descompresion-6.4.png` |

## Qué se comprobó

1. El ZIP se descomprimió completo, fuera de la carpeta del proyecto, sin acceso al entorno original de ejecución.
2. Contenido encontrado: `allure-report/`, `evidencias/`, `INFORME.md`, `LEEME.md` y `abrir-reporte.cmd`.
3. El reporte se abrió con `abrir-reporte.cmd` y se revisaron el Overview, la tendencia, el panel Environment y la pestaña Behaviors.

## Resultado

El reporte cargó correctamente en el navegador. Se vieron el Overview con 13 casos al 100%, la tendencia con 2 ejecuciones, el panel Environment con los datos de la plataforma y las versiones, y la pestaña Behaviors con las épicas Autenticación y Compra.