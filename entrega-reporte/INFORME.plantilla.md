# Informe de ejecución – My Demo App (Android)

| Dato | Valor |
|------|-------|
| Identificador | {{ID}} |
| Fecha de generación del paquete | {{FECHA}} |
| Commit del código | `{{COMMIT}}` |
| Repositorio | https://github.com/tinchoel/appium-mobile-automation (rama `master`) |

## Entorno y alcance probado

| Elemento | Valor |
|----------|-------|
| Plataforma | Android (emulador `emulator-5554`, Android 16, API 36) |
| Aplicación | My Demo App, `com.saucelabs.mydemoapp.android` |
| Alcance | Suite completa de Cucumber del Caso Práctico: Login, Logout, Productos, Carrito y Checkout |
| Escenarios ejecutados | 13 |
| Exclusiones | 3 ejecuciones con `@known-issue` (defecto conocido de la app: acepta cualquier contraseña y usuarios inexistentes). No se ejecutan y no figuran en el reporte. Detalle en `docs/avance-5.4.md` del repositorio |

## Comandos y versiones

```text
scripts\reporte-con-historial.cmd android
```

Equivale a: `mvn clean test "-Dtest=CucumberTestRunner"`, recuperación del historial, `mvn allure:report`, guardado del historial y compresión.
La visualización se hace con `abrir-reporte.cmd` (o `mvn allure:serve` en el proyecto).

| Herramienta | Versión |
|-------------|---------|
| Java | 17 |
| Appium Server / UiAutomator2 | 3.8.0 / 8.7.0 |
| Appium Java Client | 10.1.1 |
| Cucumber | 7.20.1 |
| JUnit 5 | 5.13.4 |
| Adaptador `allure-cucumber7-jvm` | 2.29.1 |
| Allure Report (CLI) | 2.29.0 |
| Plugin `allure-maven` | 2.12.0 |

## Resultados e interpretación

Segunda ejecución de la serie, del 10/12/2026. Es la que dio origen al reporte; la primera terminó a las 13:17:16.

| Métrica | Valor |
|---------|-------|
| Casos | 13 |
| Aprobados | 13 (100 %) |
| Fallidos / rotos / omitidos | 0 |
| Duración | 4 min 34 s (13:21:37 a 13:26:12) |

- **Suites:** Login 8, Productos 2, Carrito 1, Checkout 1 y Logout 1.
- **Behaviors:** la épica Compra reúne 3 features (Productos, Carrito, Checkout) y la épica Autenticación 2 (Login, Logout). Ningún escenario quedó sin clasificar.
- **Tendencia:** dos ejecuciones consecutivas con 13 aprobados cada una; el gráfico se ve como una franja plana porque no hubo variación.
- **Errores y capturas:** no hubo fallas, por lo que no se generaron adjuntos. Ante una falla, el Hook adjunta una captura de pantalla (`Captura al fallar`) y Allure muestra el mensaje de la aserción.
- **Duración:** sirve para comparar corridas en condiciones similares (mismo emulador y mismos escenarios). Un aumento no prueba por sí solo una regresión de la aplicación.

## Mecanismo de historial

Se usa el historial de Allure Report 2. Después de `mvn clean` se copia `.allure-history/android/history` a `allure-results/history`; al generar el reporte, Allure lo combina con los resultados y produce `allure-report/history`, que se guarda otra vez fuera de `target`. Esa carpeta está en `.gitignore` y se separa por plataforma. En CI se conserva con la caché de GitHub Actions.
Evidencia: `history-trend.json` tiene 2 entradas y el escenario *Inicio de sesión exitoso* muestra "Success rate 100% (2 of 2)" en su pestaña History.

## Pipeline de CI/CD

`.github/workflows/reporte-allure.yml` ejecuta Maven (`mvn allure:report`), gestiona el historial con caché, genera el reporte y publica el ZIP. **Las pruebas no se ejecutan en CI:** no hay emulador ni servidor Appium. Usa los resultados de una ejecución local guardados en `ci-resultados/android/`. Publica el reporte aunque haya fallas y termina en rojo si algún resultado es `failed` o `broken`.

## Evidencias

Todo en `evidencias/`:

| Archivo | Contenido |
|---------|-----------|
| `generacion-reporte.log` | Registro de la generación del reporte con Maven |
| `24-allure-tendencia-6.4.png` | Resumen (Overview) con la tendencia |
| `25-allure-historial-escenario-6.4.png` | Historial de un escenario |
| `26-github-actions-6.4.png` | Ejecución del pipeline |
| `27-allure-escenario-pasos-6.4.png` | Un escenario con sus pasos (no hay adjuntos porque no hubo fallas) |
| `28-descompresion-6.4.png` | Reporte abierto desde el ZIP descomprimido fuera de la carpeta original |
| `verificacion-descompresion.md` | Resultado de la verificación de descompresión |

Las capturas no reemplazan al reporte navegable: están como respaldo.

## Limitaciones

- Solo Android. No hay ejecución en iOS (avance 6.5, teórico).
- Un solo emulador, sin paralelismo ni dispositivos físicos.
- El historial local depende de la carpeta `.allure-history`; en CI, de la caché de GitHub, que puede expirar.
- El reporte necesita un servidor web local para verse (no abre con doble clic).
- El pipeline no ejecuta las pruebas; reutiliza resultados locales.
