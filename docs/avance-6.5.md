# Avance 6.5 – Introducción teórica a iOS: contexto y diferencias conceptuales

Avance teórico y de diseño. No se implementó nada ni se ejecutó en iOS: no se dispone de Mac, iPhone ni de una
aplicación iOS lista. Todo valor desconocido figura como **por confirmar**.

## 1. Punto de partida: estado real del proyecto

| Aspecto | Estado actual |
|---------|---------------|
| Plataforma | Solo Android: emulador `emulator-5554`, Android 16 (API 36) |
| Aplicación | My Demo App de Sauce Labs, app **nativa** de Android (`com.saucelabs.mydemoapp.android`). No es el sitio web `saucedemo.com`: no se usa navegador ni sus localizadores |
| Lenguaje y herramientas | Java 17, Maven, JUnit 5, Cucumber 7 (BDD), Allure Report |
| Cliente y servidor Appium | `java-client` 10.1.1; servidor Appium 3.8.0 con el driver UiAutomator2 8.7.0 |
| Driver | `config/DriverFactory` arma `UiAutomator2Options` con los valores de `config/ConfigReader`, que lee `src/test/resources/config.properties` |
| Pantallas y localizadores | `screens/` con Page Factory (`@AndroidFindBy`), todos con `resource-id` o accessibility id de Android. `BaseScreen` usa `AndroidDriver` |
| Pasos funcionales | `steps/` (Cucumber), escritos con el lenguaje del negocio y sin referencias a la plataforma |
| Ciclo de vida de la sesión | `steps/Hooks` abre y cierra la sesión en cada escenario; `support/TestContext` guarda el driver y las pantallas |

**Pendiente de implementar** (no existe hoy): selección de plataforma, driver iOS, localizadores iOS y configuración iOS.

**Escenario elegido para explicar la propuesta:** *Inicio de sesión exitoso* (`Login.feature`). Ingresa el usuario y la contraseña, presiona
Login y verifica el catálogo. No se agrega ningún flujo nuevo.

**Datos desconocidos y qué hace falta obtener**

| Dato por confirmar | Cómo obtenerlo |
|--------------------|----------------|
| Si existe una versión iOS de My Demo App y qué flujo tiene | Revisar la distribución de Sauce Labs de la app |
| Artefacto iOS (`.app` para simulador o `.ipa` para dispositivo) | Descargarlo o compilarlo |
| Bundle identifier de la app iOS | Del `Info.plist` del artefacto |
| Versión de iOS y simulador disponibles | `xcrun simctl list devices available` en la Mac |
| Localizadores de la pantalla de login en iOS | Inspeccionarla con Appium Inspector |
| Si el login iOS tiene el mismo flujo (campos, botón, mensajes) | Revisión manual de la app |

## 2. Comparación Android e iOS

| Aspecto | Android (hoy) | iOS (propuesta) | Consecuencia para el proyecto |
|---------|---------------|-----------------|-------------------------------|
| Automatización | Driver **UiAutomator2**: usa el framework de pruebas de Android (UiAutomator) | Driver **XCUITest**: usa XCUITest de Apple a través de **WebDriverAgent (WDA)**, una app que se instala en el dispositivo o simulador | Cambia el driver, sus capabilities y la forma de compilar y arrancar la automatización. Hay que instalar el driver en el servidor Appium (`appium driver install xcuitest`) |
| Entorno y herramientas | Emulador, dispositivo físico. Corre en Windows, macOS o Linux. Android SDK y ADB | Simulador o iPhone físico. El host debe ser **macOS con Xcode**. Se consulta con `xcrun simctl` | El servidor Appium para iOS local necesita una Mac. En Windows solo se puede apuntar a un servidor remoto o a un proveedor en la nube |
| Aplicación | `.apk`. Se identifica con `appPackage` y `appActivity` | `.app` (simulador) o `.ipa` firmado (dispositivo). Se identifica con el **bundle identifier** | Un APK no sirve para XCUITest, ni un `.app` de simulador para un iPhone físico. Hay que conseguir y mantener un artefacto por destino |
| Interfaz | `resource-id`, `content-desc`; botón Atrás del sistema; menú de permisos de Android | Accessibility id, `name`, `label`, predicados y class chain; sin botón Atrás; alertas de permisos propias de iOS | Los localizadores no se reutilizan tal cual. Navegación, teclado y alertas necesitan manejo por plataforma |

## 3. Perfiles de capabilities

Ilustrativos. Usan el prefijo `appium:` para las capabilities propias de Appium y marcadores `<...>` para los valores desconocidos.
No contienen datos sensibles. Son válidos como JSON y están también en `docs/capabilities/`.

**Android** (`android.capabilities.json`). Basado en la configuración actual del proyecto:

```json
{
  "platformName": "Android",
  "appium:automationName": "UiAutomator2",
  "appium:deviceName": "emulator-5554",
  "appium:udid": "emulator-5554",
  "appium:platformVersion": "16",
  "appium:app": "<RUTA_APP_ANDROID>",
  "appium:appPackage": "com.saucelabs.mydemoapp.android",
  "appium:appActivity": "com.saucelabs.mydemoapp.android.view.activities.SplashActivity",
  "appium:appWaitActivity": "*",
  "appium:noReset": false
}
```

**iOS** (`ios.capabilities.json`). Para un simulador:

```json
{
  "platformName": "iOS",
  "appium:automationName": "XCUITest",
  "appium:deviceName": "<NOMBRE_SIMULADOR_IOS>",
  "appium:udid": "<UDID_SIMULADOR_IOS>",
  "appium:platformVersion": "<VERSION_IOS>",
  "appium:app": "<RUTA_APP_IOS>",
  "appium:bundleId": "<BUNDLE_ID_APP_IOS>",
  "appium:noReset": false,
  "appium:wdaLaunchTimeout": 120000
}
```

| Capability | Plataforma | Propósito | Procedencia del valor | Estado |
|------------|------------|-----------|-----------------------|--------|
| `platformName` | Ambas | Plataforma objetivo | `config.properties` (Android); estándar W3C (iOS) | Definido |
| `appium:automationName` | Ambas | Selecciona el driver: `UiAutomator2` o `XCUITest` | `config.properties` (Android); documentación del driver (iOS) | Definido |
| `appium:deviceName` | Ambas | Nombre del dispositivo | `emulator-5554` (Android, real); iOS por `xcrun simctl` | Android definido; iOS por confirmar |
| `appium:udid` | Ambas | Identifica sin ambigüedad el dispositivo, emulador o simulador de destino | `adb devices -l` (Android); `xcrun simctl list` (iOS) | Android definido; iOS por confirmar |
| `appium:platformVersion` | Ambas | Versión del sistema operativo del destino | Android 16 (real); iOS por confirmar | Android definido; iOS por confirmar |
| `appium:app` | Ambas | Artefacto a instalar: APK en Android, `.app` en simulador iOS | Ruta en el host del servidor Appium | Por confirmar (en el proyecto es `src/test/resources/apks/mda-2.2.0-25.apk`) |
| `appium:appPackage` / `appium:appActivity` / `appium:appWaitActivity` | Android | Identifican la app y la actividad que se abre | `config.properties` | Definido |
| `appium:bundleId` | iOS | Identifica la app instalada en iOS | `Info.plist` del artefacto | Por confirmar |
| `appium:noReset` | Ambas | Política de conservación del estado de la app | Hoy no se define y se usa el valor por defecto de Appium (`false`) | Ilustrativo |
| `appium:wdaLaunchTimeout` | iOS | Tiempo para que arranque WebDriverAgent, que en la primera ejecución puede ser lento | Valor orientativo | Ilustrativo |
| `appium:xcodeOrgId`, `appium:xcodeSigningId`, `appium:updatedWDABundleId` | iOS físico | Firma y provisionamiento de WebDriverAgent | Equipo de desarrollo y entorno real | Por confirmar (no se incluyen en el JSON) |

**`deviceName` no garantiza una selección inequívoca.** Es un nombre informativo: no alcanza para elegir un dispositivo concreto, sobre todo si hay varios conectados o varios
simuladores con el mismo nombre. **`udid`** es el identificador único del destino (el que informa `adb devices` o `xcrun simctl list`) y hace que Appium apunte siempre al mismo dispositivo.

**Estado de la aplicación.** Con `noReset: false`, cada sesión parte de un estado inicial conocido de la app, lo que hace independientes a los escenarios. No debe
interpretarse como una limpieza total garantizada: el comportamiento depende del driver y de otras opciones, por eso el aislamiento no se apoya solo en esta capability sino también en que
cada escenario abre una sesión nueva (`Hooks`) y en que los pasos preparan sus propios datos. Conservar el estado (`true`) sería útil solo para acelerar una ejecución sin login, a costa de dependencia entre pruebas.

## 4. Separación de responsabilidades

Se adapta la estructura actual. Solo cambian o se agregan los elementos marcados:

```text
src/test/
├── java/
│   ├── config/
│   │   ├── Plataforma.java        (nuevo)  enum ANDROID, IOS
│   │   ├── ConfigReader.java      (ajuste) lee common + <plataforma>.properties
│   │   └── DriverFactory.java     (ajuste) crea el driver según la Plataforma
│   ├── screens/                    (ajuste) BaseScreen usa AppiumDriver, no AndroidDriver
│   │   ├── BaseScreen.java
│   │   ├── LoginScreen.java        @AndroidFindBy + @iOSXCUITFindBy en cada elemento
│   │   └── ...
│   ├── steps/                      sin cambios (lógica funcional compartida)
│   └── support/TestContext.java    sin cambios en su rol
└── resources/
    ├── features/                   sin cambios
    ├── config/
    │   ├── common.properties       (nuevo) URL de Appium y datos compartidos
    │   ├── android.properties      (nuevo) hoy en config.properties
    │   └── ios.properties          (nuevo) con valores por confirmar
    └── apks/ y apps/               un artefacto por plataforma
```

| Capa | Responsabilidad | Plataforma |
|------|-----------------|------------|
| **Configuración** | Elegir la plataforma y reunir sus capabilities | Datos por plataforma en archivos `.properties` |
| **Creación del driver** | Interpretar la configuración, armar `UiAutomator2Options` o `XCUITestOptions` y abrir la sesión | La única clase que conoce las dos plataformas |
| **Pantallas** | Acciones y localizadores. Con Page Factory se pueden anotar los dos localizadores en el mismo elemento, y el decorador elige según la plataforma del driver | Compartidas. Si un flujo difiere, una subclase por plataforma |
| **Pruebas** | Comportamiento funcional esperado en Gherkin | Idénticas. No mencionan la plataforma |

**Recorrido: de la selección de plataforma a una acción en pantalla**

1. Se ejecuta `mvn test -Dplataforma=ios` (si no se indica, se usa Android).
2. `ConfigReader` determina la `Plataforma` y carga `common.properties` más el archivo de esa plataforma. **Es el único lugar donde se decide.**
3. El Hook `@Before` llama a `TestContext.start()`, que pide el driver a `DriverFactory`.
4. `DriverFactory` arma las opciones de la plataforma y abre la sesión (`AppiumDriver`).
5. `TestContext` crea las pantallas con ese driver; Page Factory resuelve los localizadores de la plataforma.
6. Un paso como `ingresa el usuario "..."` llama a `LoginScreen.enterUsername(...)`, sin saber qué plataforma es.

Así la decisión no se repite en cada prueba: los `.feature`, los `steps` y los Hooks no cambian.

**Qué se comparte y qué admite diferencias**

| Se comparte | Admite diferencias por plataforma |
|-------------|-----------------------------------|
| Escenarios Gherkin y Step Definitions | Localizadores (cuando el elemento no tiene el mismo identificador) |
| Hooks, `TestContext` y datos de prueba | Gestos y scroll (`scrollToId` usa UiAutomator en Android) |
| Reglas de espera explícita | Teclado, navegación hacia atrás y alertas del sistema |
| Reporte Allure (con historial separado por plataforma, ver 6.4) | Capabilities, driver y artefacto de la app |

## 5. Infraestructura para una ejecución futura

| | Local | Proveedor remoto |
|---|-------|------------------|
| Android | Windows, macOS o Linux con Android SDK, emulador y Appium | Dispositivos o emuladores en la nube, subiendo el APK |
| iOS | **Mac** con Xcode, simulador y Appium; para iPhone físico, además firma y provisionamiento de WDA | Dispositivos iOS reales o simuladores del proveedor, subiendo la app firmada. Es la opción viable desde Windows |

Para remoto: el artefacto se sube al proveedor, la URL del servidor y las credenciales salen de variables de entorno (nunca del repositorio) y las capabilities propias del proveedor se suman a las ya descriptas.
Por confirmar: proveedor, plan, nombres exactos de sus capabilities y soporte para la versión de iOS elegida.

## 6. Supuestos, riesgos y pendientes

| Tipo | Detalle |
|------|---------|
| Supuesto | My Demo App tiene una versión iOS con un flujo de login equivalente |
| Supuesto | Los mismos escenarios en Gherkin sirven para las dos plataformas |
| Riesgo | Los identificadores iOS pueden no coincidir; habría que agregar localizadores o ajustar la app |
| Riesgo | Sin Mac no se puede validar nada local; depende de acceso a una Mac o a un proveedor remoto |
| Riesgo | Primera ejecución de WebDriverAgent lenta, y firma y provisionamiento en dispositivos físicos |
| Riesgo | Código que asume Android (`AndroidDriver`, `ID_PREFIX`, `scrollToId`) debe generalizarse sin romper los 13 escenarios actuales |
| Pendiente | Todos los datos "por confirmar" de la sección 1 y de la tabla de capabilities |
| Pendiente | Implementar `Plataforma`, `DriverFactory` por plataforma, `@iOSXCUITFindBy` y los `.properties` |

## 7. Plan de validación futuro

| # | Validación | Resultado esperado | Evidencia futura |
|---|------------|--------------------|------------------|
| 1 | Los dos JSON son válidos | Se parsean sin errores | Salida del validador |
| 2 | Driver instalado en el servidor | `appium driver list --installed` muestra `xcuitest` | Captura de la terminal |
| 3 | Destino disponible | `xcrun simctl list devices available` lista el simulador elegido; su UDID reemplaza al marcador | Salida del comando |
| 4 | Sesión iOS abierta | Se crea la sesión y la app abre | Log del servidor Appium |
| 5 | Escenario *Inicio de sesión exitoso* en iOS | Pasa sin cambiar el `.feature` | Reporte Allure de iOS |
| 6 | Regresión en Android | Siguen pasando los 13 escenarios | Reporte Allure de Android |
| 7 | Historial separado | `.allure-history/android` y `.allure-history/ios` con tendencias independientes | Capturas del Overview de cada reporte |
