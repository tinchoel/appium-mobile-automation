# Appium Mobile Automation

Automatización de pruebas de la app Android **My Demo App** (Sauce Labs) con Appium, Java, Maven, JUnit 5, Cucumber y Allure Report. Proyecto del curso de QA Automation Mobile de Alkemy.

Cubre el flujo de e-commerce completo: login, selección de productos, carrito, checkout y logout.

## Tecnologías

| Herramienta | Versión |
|-------------|---------|
| Java | 17 |
| Maven | Instalado y en el PATH |
| Appium Server / UiAutomator2 | 3.8.0 / 8.7.0 |
| Appium Java Client | 10.1.1 |
| JUnit 5 | 5.13.4 |
| Cucumber | 7.20.1 |
| Allure (adaptador / Report) | 2.29.1 / 2.29.0 |
| Dispositivo de prueba | Emulador Android 16 (API 36) |

## Estructura

```text
src/test/
├── java/
│   ├── config/      ConfigReader y DriverFactory (capabilities)
│   ├── screens/     Screen Objects con Page Factory (BaseScreen, Login, Home, Cart, Checkout)
│   ├── tests/       Pruebas JUnit 5 sobre los Screen Objects
│   ├── runners/     CucumberTestRunner
│   ├── steps/       Step Definitions y Hooks de Cucumber
│   └── support/     TestContext y CsvReader
└── resources/
    ├── apks/        APK de My Demo App
    ├── features/    Escenarios Gherkin
    ├── data/        Datos de prueba en CSV
    └── config.properties
scripts/             Scripts de Windows: reporte con historial, empaquetado de entrega y datos del entorno
entrega-reporte/     Plantillas del paquete de entrega del reporte (LEEME, informe y script de apertura)
ci-resultados/       Resultados de Allure de una ejecución local, que usa el pipeline de CI
.github/workflows/   Pipeline de GitHub Actions que genera y publica el reporte
ejecutar-suite.cmd   Ejecuta la suite, genera el reporte y lo comprime
docs/                Documentación de cada avance, capturas de evidencia y perfiles de capabilities
```

Patrón de diseño: **Page Object Model** con **Page Factory** (`@AndroidFindBy`). Todas las pantallas heredan de `BaseScreen`, que reúne las esperas explícitas y las acciones comunes.

## Configuración

Las capabilities están en `src/test/resources/config.properties`: URL de Appium, dispositivo, ruta del APK y actividad de la app. El APK está incluido en el repositorio.

## Cómo ejecutar

Orden de arranque:

1. Encender el emulador.
2. Verificar que aparece con `adb devices`.
3. Iniciar Appium en su propia terminal con `appium`.
4. Ejecutar Maven desde la raíz del proyecto.

Pruebas JUnit (suite completa o por etiqueta):

```text
mvn clean test
mvn clean test "-Dgroups=POM"
```

Escenarios Cucumber:

```text
mvn clean test "-Dtest=CucumberTestRunner"
mvn clean test "-Dtest=CucumberTestRunner" "-Dcucumber.filter.tags=@smoke"
```

## Reporte Allure

Suite completa con reporte (un solo comando; deja `allure-results/`, `allure-report/` y `allure-report.zip`):

```text
ejecutar-suite.cmd
```

Para ver el reporte en el navegador después de la ejecución:

```text
mvn allure:serve
```

| Carpeta | Contenido | ¿Se versiona? |
|---------|-----------|---------------|
| `allure-results/` | Resultados de la ejecución, que escribe el adaptador de Allure | No |
| `allure-report/` | Reporte HTML generado a partir de los resultados | No |
| `.allure-history/` | Historial entre ejecuciones, separado por plataforma | No |

`mvn clean` borra `target/`, `allure-results/` y `allure-report/`, y nada más. Cada ejecución produce un reporte que corresponde solo a esa corrida.

**Reporte con historial** (tendencias entre ejecuciones). Recupera el historial anterior, genera el reporte y guarda el historial actualizado:

```text
scripts\reporte-con-historial.cmd android
```

**Paquete de entrega** (ZIP con el reporte, `LEEME.md`, informe y evidencias), después de ejecutar el comando anterior dos veces:

```text
scripts\empaquetar-entrega-6.4.cmd
```

El reporte no se abre con doble clic en `index.html`: se necesita un servidor local (`mvn allure:serve`, o `abrir-reporte.cmd` dentro del ZIP).

## Pipeline de CI/CD

`.github/workflows/reporte-allure.yml` genera el reporte con Maven, gestiona el historial con la caché de GitHub Actions y publica el ZIP como artefacto. **Las pruebas no se ejecutan en CI** (no hay emulador ni Appium): usa los resultados de una ejecución local guardados en `ci-resultados/android/`. Para actualizarlos, después de ejecutar la suite:

```text
scripts\guardar-resultados-ci.cmd
```

Detalle en `docs/avance-6.4.md`.

## Escenarios BDD

| Feature | Escenarios |
|---------|-----------|
| `Login.feature` | Login exitoso, usuario bloqueado, sin usuario, sin contraseña y un `Scenario Outline` con datos del CSV |
| `Productos.feature` | Ver el catálogo y el detalle de un producto |
| `Carrito.feature` | Agregar un producto al carrito |
| `Checkout.feature` | Compra completa |
| `Logout.feature` | Cierre de sesión |

Tags: `@Android` en todos, más `@login`, `@productos`, `@carrito`, `@checkout`, `@logout`, `@multiusuario` y `@smoke`. Los datos del `Scenario Outline` están en `src/test/resources/data/usuarios.csv`.

**Clasificación en el reporte.** Cada `.feature` lleva etiquetas de Allure (`@allure.label.epic` y `@allure.label.feature`) que heredan todos sus escenarios y se ven en la pestaña **Behaviors**:

| Épica | Features |
|-------|----------|
| Autenticación | Login, Logout |
| Compra | Productos, Carrito, Checkout |

## Defectos conocidos de la app

My Demo App acepta cualquier contraseña para un usuario válido y permite iniciar sesión con un usuario inexistente. Los escenarios que describen el comportamiento esperado llevan el tag `@known-issue` y se excluyen de la ejecución normal. Para correrlos:

```text
mvn clean test "-Dtest=CucumberTestRunner" "-Dcucumber.filter.tags=@known-issue"
```

## Documentación

| Tema | Archivo |
|------|---------|
| Análisis del flujo, pantallas y plan de pruebas | `docs/flujo-compra.md`, `docs/mapeo-elementos.md`, `docs/plan-de-pruebas.md` |
| Arquitectura y diagrama de clases | `docs/arquitectura.md`, `docs/avance-4.1.md` |
| Screen Objects y Page Factory | `docs/avance-4.2.md`, `docs/avance-4.3.md`, `docs/avance-4.4.md` |
| BDD y Cucumber | `docs/avance-5.1.md`, `docs/avance-5.2.md`, `docs/bdd-step-definitions.md`, `docs/bdd-logout-outline.md`, `docs/bdd-datos-csv.md` |
| Escenarios Gherkin, Step Definitions y Hooks | `docs/avance-5.3.md`, `docs/avance-5.4.md`, `docs/avance-5.5.md` |
| Reporte Allure y carpetas de salida | `docs/allure-report.md`, `docs/avance-6.1.md`, `docs/avance-6.2.md` |
| Épicas y Features en el reporte | `docs/avance-6.3.md` |
| Historial, pipeline y paquete de entrega del reporte | `docs/avance-6.4.md`, `docs/evidencias-6.4/` |
| Extensión a iOS (propuesta teórica y capabilities) | `docs/avance-6.5.md`, `docs/capabilities/` |
| Entrega Final | `docs/entrega-final.md` |
