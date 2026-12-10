# Reporte Allure – My Demo App (Android)

Paquete de ejecución del Caso Práctico de automatización mobile con Appium, Java y Cucumber.
Permite consultar qué se probó, en qué entorno, con qué resultados y con qué evidencias, sin volver a ejecutar las pruebas.

## Contenido

| Elemento | Qué es |
|----------|--------|
| `allure-report/` | Reporte Allure completo y navegable (recursos, datos e historial de dos ejecuciones). Página de entrada: `allure-report/index.html` |
| `INFORME.md` | Informe de ejecución: identificador, fecha, commit, entorno, comandos, versiones, resultados, historial y limitaciones |
| `evidencias/` | Registro de generación del reporte y capturas del resumen, del historial, de un escenario con sus pasos, del pipeline y de la verificación de descompresión |
| `abrir-reporte.cmd` | Abre el reporte con un servidor local (Windows) |

Hay un único reporte, de la configuración Android. No hay reportes separados por configuración, por eso no se incluye un índice.

## Requisitos

- Windows.
- Alguno de estos: **JDK 18 o superior** (incluye `jwebserver`), **Python 3** o **Allure CLI**.
- Un navegador.

## Cómo visualizarlo

1. **Descomprimir el ZIP completo** en una carpeta (no abrirlo desde dentro del ZIP).
2. Ejecutar `abrir-reporte.cmd` con doble clic. Levanta un servidor local y abre `http://localhost:8765/` en el navegador.
3. Para cerrar el servidor, presionar `Ctrl + C` en la ventana de comandos.

Allure no funciona abriendo `allure-report/index.html` con doble clic: el navegador bloquea la carga de sus datos desde archivos locales y la página queda en blanco. Por eso se necesita el servidor.

Sin el script, desde la carpeta descomprimida: `jwebserver -d allure-report -p 8765` o `python -m http.server 8765 --directory allure-report`, y abrir `http://localhost:8765/`.

## Dónde mirar

- **Overview:** total de casos, porcentaje de éxito, tendencia entre ejecuciones y entorno.
- **Behaviors:** escenarios agrupados por Épica y Feature.
- **Suites, Graphs, Timeline:** resultados por feature, por tag y duración de cada escenario.
- **Historial de un caso:** dentro de un escenario, pestaña **History**.
