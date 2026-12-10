# Avance 6.1 – Introducción a Allure Report

Allure ya estaba integrado desde la Entrega Final. En este avance solo se movieron las carpetas de
salida a la raíz del proyecto y se definió una limpieza explícita.

## Herramientas y versiones

| Componente | Versión | Dónde se declara |
|------------|---------|------------------|
| Adaptador `allure-cucumber7-jvm` | 2.29.1 | `pom.xml` (`allure.version`) |
| Allure Report (CLI que genera el HTML) | 2.29.0 | `pom.xml` (`allure.cli.version`) |
| Plugin `allure-maven` | 2.12.0 | `pom.xml` |
| Plugin `maven-clean-plugin` | 3.2.0 | `pom.xml` |
| Cucumber | 7.20.1 | `pom.xml` |

No hay que instalar Allure en la computadora: el plugin `allure-maven` descarga el CLI en la primera
ejecución (necesita internet y acceso a Maven Central). El único requisito externo es tener Maven.
Para comprobarlo: `mvn -v`.

## Carpetas de salida (ambas en la raíz del proyecto)

| Carpeta | Contenido | Quién la escribe | Dónde se define |
|---------|-----------|------------------|-----------------|
| `allure-results/` | Resultados crudos de la ejecución (JSON y adjuntos) | El adaptador de Allure, mientras corren las pruebas | `src/test/resources/allure.properties` → `allure.results.directory=allure-results` |
| `allure-report/` | Reporte HTML | `mvn allure:report` | `pom.xml` → `reportDirectory` del plugin `allure-maven` |

El plugin `allure-maven` lee los resultados de la misma carpeta (`resultsDirectory` en el `pom.xml`).
Todo está en archivos versionados, no depende de opciones escritas a mano ni de ajustes del IDE.

## Ejecución limpia

| Pregunta | Respuesta |
|----------|-----------|
| ¿Qué se elimina? | `target/`, `allure-results/` y `allure-report/` |
| ¿Cuándo? | Al principio, en la fase `clean` de Maven, antes de compilar y ejecutar |
| ¿Qué comando? | `mvn clean test "-Dtest=CucumberTestRunner"` |
| ¿Cómo se evita borrar archivos ajenos? | `maven-clean-plugin` tiene declaradas solo esas dos carpetas (más `target/`, que borra por defecto). No usa comodines ni sigue enlaces simbólicos (`followSymLinks=false`) |

Así el reporte representa una única ejecución: no se acumulan resultados anteriores y no queda un
reporte viejo mezclado con el nuevo. No se conserva historial.

## Circuito completo

Requisitos: emulador en marcha y servidor `appium` corriendo.

```text
mvn clean test "-Dtest=CucumberTestRunner"
mvn allure:report
mvn allure:serve
```

1. Ejecuta los escenarios y deja los resultados en `allure-results/`.
2. Genera el HTML en `allure-report/`.
3. Abre el reporte en el navegador (se cierra con `Ctrl + C`).

`allure-results/` y `allure-report/` están en el `.gitignore`: son generados y se reconstruyen con estos comandos.
