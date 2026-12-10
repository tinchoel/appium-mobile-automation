# Avance 6.2 – Configuración de Allure

La integración de Allure ya estaba hecha (adaptador, plugin de Maven y carpetas, ver `avance-6.1.md`).
En este avance se agregó el **comando único** que ejecuta la suite, genera el reporte y lo comprime.

## Comando de entrada

Con el emulador en marcha y el servidor `appium` corriendo, desde la raíz del proyecto:

```text
ejecutar-suite.cmd
```

| Paso | Qué hace | Comando interno |
|------|----------|-----------------|
| 1 | Prepara los directorios de salida y ejecuta la suite completa | `mvn clean test "-Dtest=CucumberTestRunner"` |
| 2 | Genera el reporte HTML a partir de los resultados | `mvn allure:report` |
| 3 | Comprime el directorio completo del reporte | `Compress-Archive` → `allure-report.zip` |

- **Preparación de directorios:** `mvn clean` borra `target/`, `allure-results/` y `allure-report/`.
  El script borra además el `allure-report.zip` anterior. Así cada corrida produce un reporte que
  corresponde solo a esa ejecución.
- **Reporte aunque falle una prueba:** el paso 2 se ejecuta igual si hay fallas, para poder ver el error en Allure.
- **Código de salida:** es el de las pruebas (0 si pasaron todas). Si falla la generación del reporte o el zip, termina con 1.
- **Sin segundo comando manual:** abrir el reporte en el navegador es una acción posterior (`mvn allure:serve`).

## Qué se ejecuta

La suite completa de Cucumber del Caso Práctico, con la exclusión justificada de los escenarios `@known-issue`
(defecto conocido de la app, documentado en `avance-5.4.md`). Esos escenarios aparecen como saltados en la
consola de Maven y no figuran en el reporte.

## Qué se puede consultar en el reporte

- **Casos ejecutados, estados y duración:** pestañas Overview, Suites y Timeline.
- **Información del error:** al abrir un escenario fallido se ve el mensaje de la aserción, los pasos
  ejecutados y la captura de pantalla que adjunta el Hook (`Captura al fallar`).

## Resultados y reporte son cosas distintas

| Carpeta | Qué es |
|---------|--------|
| `allure-results/` | Datos crudos de la ejecución (JSON y adjuntos). Los escribe el adaptador mientras corren las pruebas |
| `allure-report/` | Reporte HTML navegable, construido a partir de los resultados |
| `allure-report.zip` | El directorio `allure-report/` comprimido: es el artefacto que se entrega aparte del código |

## Exclusiones del repositorio

El `.gitignore` excluye `allure-results/`, `allure-report/`, `allure-report.zip` y `.allure/` (el CLI descargado).
Son generados y se reconstruyen con `ejecutar-suite.cmd`.

## Abrir el reporte

El reporte no se abre con doble clic en `index.html`, porque el navegador bloquea la carga de sus datos desde archivos.
Para verlo se usa `mvn allure:serve` en el proyecto. Quien reciba el zip necesita descomprimirlo y servir la carpeta
`allure-report` con un servidor web local (o con el CLI de Allure, si lo tiene instalado).

## Entrega

1. Enlace al repositorio, rama `master` y el commit de este avance.
2. `allure-report.zip` adjunto, como artefacto separado.
