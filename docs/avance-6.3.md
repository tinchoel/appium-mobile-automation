# Avance 6.3 – Anotaciones y metadatos

Cada escenario de la suite queda asociado a una **Épica** y a una **Feature** mediante etiquetas que
interpreta el adaptador de Allure (`allure-cucumber7jvm`). No se reescribió ningún paso ni se tocó el
código: es una capa de clasificación sobre los `.feature` existentes.

## Mecanismo

En la primera línea de cada `.feature` (etiquetas de la Feature) se agregaron dos etiquetas de Allure:

```gherkin
@Android @login @allure.label.epic:Autenticación @allure.label.feature:Login
Feature: Login
```

- `@allure.label.epic:<Épica>` y `@allure.label.feature:<Feature>` las convierte el adaptador en las
  etiquetas Epic y Feature del reporte.
- Al estar a nivel de Feature, las **heredan todos los escenarios** del archivo, incluidas las filas de
  un `Scenario Outline`. No hay escenarios sin clasificar.
- Las etiquetas de Gherkin no admiten espacios, por eso los nombres son de una sola palabra.
- No hizo falta agregar dependencias ni configuración: el adaptador y el plugin de Cucumber ya estaban registrados.

## Coherencia de nombres

El título de cada `Feature:` se cambió para que sea **idéntico** al valor de su etiqueta `feature`. Así, el
nombre que Allure toma del título y el que toma de la etiqueta es el mismo, y no aparecen variantes en el reporte.

| Archivo | Título `Feature:` | Etiqueta `feature` | Etiqueta `epic` |
|---------|-------------------|--------------------|-----------------|
| `Login.feature` | Login | Login | Autenticación |
| `Logout.feature` | Logout | Logout | Autenticación |
| `Productos.feature` | Productos | Productos | Compra |
| `Carrito.feature` | Carrito | Carrito | Compra |
| `Checkout.feature` | Checkout | Checkout | Compra |

## Inventario de escenarios al iniciar el avance

12 definiciones, que dan 16 ejecuciones (el `Scenario Outline` tiene 5 filas). 13 se ejecutan y 3 están
excluidas por `@known-issue` (defecto conocido de la app, ver `avance-5.4.md`).

| # | Épica | Feature | Escenario | Ejecución |
|---|-------|---------|-----------|-----------|
| 1 | Autenticación | Login | Inicio de sesión exitoso | Sí |
| 2 | Autenticación | Login | Inicio de sesión con contraseña incorrecta | Excluido (`@known-issue`) |
| 3 | Autenticación | Login | Inicio de sesión con un usuario que no existe | Excluido (`@known-issue`) |
| 4 | Autenticación | Login | Inicio de sesión con un usuario bloqueado | Sí |
| 5 | Autenticación | Login | Inicio de sesión sin ingresar el usuario | Sí |
| 6 | Autenticación | Login | Inicio de sesión sin ingresar la contraseña | Sí |
| 7 | Autenticación | Login | Inicio de sesión con múltiples usuarios (Outline, 5 filas) | 4 sí, 1 excluida (`clave_incorrecta`) |
| 8 | Autenticación | Logout | Cierre de sesión exitoso | Sí |
| 9 | Compra | Productos | Visualizar el catálogo de productos | Sí |
| 10 | Compra | Productos | Ver el detalle de un producto | Sí |
| 11 | Compra | Carrito | Agregar un producto al carrito | Sí |
| 12 | Compra | Checkout | Compra completa de un producto | Sí |

## Cómo comprobarlo en el reporte

1. Ejecutar `ejecutar-suite.cmd`. Hace `mvn clean` antes de correr, así que el reporte corresponde solo a esa
   ejecución, sin resultados anteriores ni duplicados.
2. Abrir el reporte con `mvn allure:serve` y entrar a la pestaña **Behaviors**.
3. Se ve la jerarquía Épica → Feature → escenarios: Autenticación (Login, Logout) y Compra (Productos, Carrito, Checkout).
   Debe sumar los 13 escenarios ejecutados, y ninguno bajo "Unknown" ni fuera de estas dos épicas.
4. Las excluidas por `@known-issue` no figuran en el reporte porque no se ejecutan; sí tienen sus etiquetas, porque las heredan de la Feature.
