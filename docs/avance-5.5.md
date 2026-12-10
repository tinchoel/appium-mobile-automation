# Avance 5.5 – Hooks y configuración avanzada

Ya existía una clase `Hooks` desde la Entrega Final. En este avance se revisó y se reforzó, sin agregar
otra que duplique sus responsabilidades.

## Dónde se prepara y se limpia el entorno

| Responsabilidad | Dónde está |
|-----------------|------------|
| Abrir la sesión de Appium antes de cada escenario | `Hooks.abrirApp()` (`@Before`) → `TestContext.start()` |
| Captura de pantalla si el escenario falla | `Hooks.cerrarApp()` (`@After`) |
| Cerrar la sesión al terminar | `Hooks.cerrarApp()` → `TestContext.quit()` |
| Pasos del escenario (acciones y verificaciones) | `steps/*Steps.java`, sin tocar el driver |

## Qué se ajustó

- **Cierre garantizado:** `context.quit()` está en un `finally`. Se ejecuta aunque el escenario haya fallado
  o aunque no se haya podido tomar la captura.
- **Captura tolerante:** si la captura falla (por ejemplo, la sesión ya cayó), se registra un aviso en el
  escenario y no se tapa el error real.
- **`quit()` seguro:** si la sesión ya estaba caída, igual deja el contexto limpio (`driver = null`).

## Alcance de los Hooks

- Los dos Hooks no tienen etiquetas ni filtros: corren en **todos** los escenarios, y en cada fila de un
  `Scenario Outline`. No se ejecutan una sola vez por suite.
- Los escenarios con `@known-issue` quedan fuera de la corrida por el filtro de tags, así que sus Hooks
  tampoco se ejecutan.

## Un solo responsable del ciclo de vida

El driver se abre y se cierra únicamente en `Hooks`. Ningún paso llama a `quit()` (se verificó con una
búsqueda en `steps/`). El contexto del escenario (`TestContext`) lo crea PicoContainer para cada escenario
y lo descarta al terminar.

## Estado inicial conocido

Cada escenario abre una sesión nueva. Como la configuración del driver no usa `noReset`, Appium deja la
app en su estado inicial: sin sesión iniciada y con el carrito vacío. Por eso los escenarios no dependen
del orden de ejecución. El Logout y el Checkout inician sesión dentro de sus propios pasos.

## Lo que no está en los Hooks

Las verificaciones funcionales (catálogo, mensajes de error, carrito, confirmación de compra) siguen en
los Step Definitions. Los Hooks solo preparan y limpian.
