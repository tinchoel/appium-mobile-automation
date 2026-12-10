# Avance 5.4 – Implementación de Step Definitions (Login exitoso, Login inválido y Logout)

Los tres flujos de autenticación ya tenían Step Definitions desde la Entrega Final. En este avance se
reforzaron las verificaciones para cumplir lo que pide la consigna: comprobar el **texto exacto del
mensaje de error** y la **ausencia del indicador de autenticación**.

## Qué se cambió

| Archivo | Cambio |
|---------|--------|
| `screens/HomeScreen.java` | Nuevo `isCatalogAbsent()`: comprobación inmediata (sin espera) de que el catálogo no está en pantalla. |
| `steps/LoginSteps.java` | `permaneceEnLogin()` ahora también exige que no se vea el catálogo. Nuevo paso con parámetro `debería visualizar el mensaje de error {string}`, que reemplaza a los dos pasos genéricos anteriores (`un mensaje de error` y `mensaje indicando que el usuario está bloqueado`). |
| `steps/LogoutSteps.java` | `noVisualizaElCatalogo()` usa `isCatalogAbsent()`: verifica la ausencia sin esperar el timeout completo. |
| `features/Login.feature` | Los escenarios inválidos verifican un texto concreto. Mismo propósito de los escenarios, solo que el resultado esperado es más preciso. |
| `data/usuarios.csv` | Columnas `resultado` (`catálogo` o `rechazo`) y nueva columna `mensaje` con el texto esperado. |

## Qué verifica cada flujo

| Flujo | Verificaciones |
|-------|----------------|
| **Login exitoso** | Parte de la pantalla de login (Background). Ingresa credenciales válidas y verifica que se ve el catálogo y que su título es "Products". Ese catálogo es el indicador del área autenticada. |
| **Login inválido** | Verifica que sigue visible la pantalla de login, que **no** se ve el catálogo y que el mensaje de error contiene el texto esperado. |
| **Logout** | El Background inicia sesión dentro del propio escenario. Cierra la sesión y verifica que se ven los controles de acceso (botón Login) y que el catálogo no está. |

## Textos de error esperados

| Caso | Texto esperado |
|------|----------------|
| Usuario bloqueado | `locked out` |
| Sin usuario | `Username is required` |
| Sin contraseña | `Enter Password` |
| Contraseña incorrecta / usuario inexistente | `Provided credentials do not match any user in this service.` (escenarios `@known-issue`) |

Se compara con `contains`, no con igualdad exacta. Así la verificación no se rompe por signos de
puntuación o por texto adicional del mensaje.

## Vinculación y reutilización

- Cada paso de los `.feature` tiene una sola definición, sin ambigüedades.
- Los datos de acceso se parametrizan con `{string}` y con el archivo `data/usuarios.csv`.
- El mismo paso `debería visualizar el mensaje de error {string}` sirve para todos los escenarios inválidos.
- Los escenarios son independientes: `Hooks` abre y cierra la app en cada uno.

## Defecto conocido de la app

La app acepta cualquier contraseña y usuarios que no existen. Esos escenarios siguen marcados con
`@known-issue` y se excluyen de la ejecución normal. No se cambió el resultado esperado para
conseguir una ejecución verde. Para correrlos: `mvn test "-Dtest=CucumberTestRunner" "-Dcucumber.filter.tags=@known-issue"`.

## Cómo ejecutar

```powershell
mvn clean test "-Dtest=CucumberTestRunner"
```
