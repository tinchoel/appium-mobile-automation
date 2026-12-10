# Avance 5.3 – Escritura de escenarios en Gherkin para Mobile

## Objetivo

Escribir los 5 escenarios requeridos para la Entrega 3 (login exitoso, login inválido, agregar al carrito, flujo completo de compra y logout) en sintaxis Gherkin, orientados al comportamiento funcional de la aplicación.

## Estado

Estos escenarios ya estaban escritos desde los avances 5.1 y 5.2 y la Entrega Final, y se ejecutan en verde. Este avance los documenta frente a cada requerimiento. No se modificó ningún `.feature`.

La consigna habla de Sauce Demo. El proyecto automatiza la app Android **My Demo App** de Sauce Labs, con los mismos flujos (login, productos, carrito, checkout y logout).

## Requerimientos y escenarios

| # | Requerimiento | Escenario | Archivo |
|---|---------------|-----------|---------|
| 1 | Login exitoso | "Inicio de sesión exitoso" | `Login.feature` |
| 2 | Login inválido, con el mensaje de error | "Inicio de sesión con un usuario bloqueado", "sin ingresar el usuario" y "sin ingresar la contraseña" | `Login.feature` |
| 3 | Agregar al carrito | "Agregar un producto al carrito" | `Carrito.feature` |
| 4 | Flujo completo de compra | "Compra completa de un producto" | `Checkout.feature` |
| 5 | Logout | "Cierre de sesión exitoso" | `Logout.feature` |

Hay escenarios adicionales: catálogo y detalle de producto (`Productos.feature`) y un `Scenario Outline` de login con múltiples usuarios.

## Login inválido y defecto de la app

Los escenarios "contraseña incorrecta" y "usuario inexistente" también están escritos, pero My Demo App **acepta** esas credenciales y permite iniciar sesión. El resultado esperado (rechazar el acceso) no se modificó para lograr una ejecución exitosa: los escenarios llevan el tag `@known-issue`, se excluyen de la ejecución normal y quedan documentados en `docs/bdd-step-definitions.md`.

## Palabras clave y estructura

- `Feature`, `Scenario`, `Given`, `When`, `Then` y `And` en todos los features.
- Extras: `But` (`Logout.feature`), `Background`, `Scenario Outline` y `Examples`.
- Cada escenario es independiente: arranca con una sesión nueva de Appium (la abre y la cierra `Hooks`) y define su precondición en el `Background`.
- Los pasos describen acciones y resultados del usuario, sin localizadores ni detalles de Appium.

Ejemplo (`Carrito.feature`):

```text
@Android @carrito
Feature: Carrito de compras

  Background:
    Given que el usuario se encuentra en el catálogo de productos

  @smoke
  Scenario: Agregar un producto al carrito
    When selecciona el producto "Sauce Labs Backpack"
    And agrega el producto al carrito
    And abre el carrito
    Then debería visualizar el producto "Sauce Labs Backpack" en el carrito
    And el carrito debería contener 1 ítem
```

## Entregables

- Archivos `.feature` con los 5 escenarios en Gherkin: `src/test/resources/features`
- Uso de `Feature`, `Scenario`, `Given`, `When`, `Then` y `And`
- Escenarios claros, independientes y funcionales
- Pasos para las acciones del usuario y las validaciones esperadas
