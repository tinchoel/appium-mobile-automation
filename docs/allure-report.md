# Reporte de ejecución con Allure Report

## Objetivo

Generar el reporte HTML de Allure con los resultados y métricas de los escenarios de Cucumber.
La configuración de carpetas, la limpieza y los comandos se detallan en `avance-6.1.md`.

## Qué se agregó

| Archivo | Cambio |
|---------|--------|
| `pom.xml` | Dependencia `allure-cucumber7-jvm`, plugin `allure-maven` y limpieza de las carpetas de Allure |
| `CucumberTestRunner` | El plugin de Cucumber `io.qameta.allure.cucumber7jvm.AllureCucumber7Jvm`, además de `pretty` |
| `src/test/resources/allure.properties` | Carpeta de resultados: `allure-results` (raíz del proyecto) |

El plugin de Maven descarga Allure por su cuenta, así que no hace falta instalar nada en la computadora.

## Cómo generar el reporte

1. Ejecutar los escenarios (con emulador y `appium` en marcha). `clean` borra los resultados y el reporte de corridas anteriores:

```text
mvn clean test "-Dtest=CucumberTestRunner"
```

Esto deja los resultados en `allure-results/`.

2. Generar el reporte HTML:

```text
mvn allure:report
```

Queda en `allure-report/`. Esa carpeta no se abre directo con doble clic: para verlo en el navegador, usar el siguiente comando.

3. Abrir el reporte:

```text
mvn allure:serve
```

Levanta un servidor local y abre el reporte en el navegador. Se cierra con `Ctrl + C` en la terminal.

## Qué muestra el reporte

- **Overview:** total de escenarios, porcentaje de éxito, duración y distribución por estado.
- **Suites / Behaviors:** escenarios agrupados por feature (Login, Productos, Carrito, Checkout, Logout).
- **Graphs y Timeline:** resultados por tag (`@Android`, `@login`, `@smoke`) y tiempos de cada escenario.
- **Detalle de cada escenario:** los pasos Given/When/Then con su resultado y, si falló, la captura de pantalla que adjunta el hook.

Los escenarios con `@known-issue` no aparecen porque se excluyen de la ejecución normal.

## Evidencia

`capturas/20-allure-reporte.png`: pestaña Overview con las métricas de la ejecución.

`allure-results/` y `allure-report/` son artefactos generados: no se suben a GitHub (están en `.gitignore`).
