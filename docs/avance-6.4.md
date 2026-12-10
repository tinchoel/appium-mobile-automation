# Avance 6.4 – Generación y visualización de reportes (historial)

Este documento cubre el mecanismo de historial entre ejecuciones. El pipeline de CI/CD y el paquete
comprimido con el informe final se agregan en los pasos siguientes del avance.

## Mecanismo de historial (Allure Report 2)

Allure arma las tendencias con la carpeta `history`, que genera en cada reporte. Para que sobreviva a
`mvn clean` (que borra `allure-report/`), se guarda fuera de las carpetas que se limpian:

```text
allure-report/history        reporte anterior   → se copia a
.allure-history/<plataforma>/history             (copia persistente, fuera de target)
.allure-history/<plataforma>/history → allure-results/history → allure:report → allure-report/history
```

| Carpeta | Qué es | ¿Se versiona? |
|---------|--------|---------------|
| `allure-results/` | Resultados de la ejecución actual, con el historial copiado adentro | No |
| `allure-report/` | Reporte HTML de la ejecución actual, con el historial actualizado | No |
| `.allure-history/android/history` | Historial persistente de Android | No (está en `.gitignore`) |
| `.allure-history/ios/history` | Historial de iOS, separado del de Android | No |

La separación por plataforma evita que una serie de tendencias mezcle dispositivos y tiempos distintos.
Hoy solo se ejecuta Android; iOS queda previsto y se desarrolla en el avance 6.5 (teórico).

## Comando

```text
scripts\reporte-con-historial.cmd android
```

Con el emulador en marcha y el servidor `appium` corriendo. El primer argumento solo elige la carpeta del
historial: no configura Appium ni selecciona un dispositivo. Los argumentos que se agreguen después se pasan a Maven.

Orden de los pasos (importa):

1. `mvn clean test` borra las salidas anteriores y ejecuta la suite (con las exclusiones `@known-issue` ya documentadas).
2. Se copia el historial persistente a `allure-results/history`. Es **después** del clean y **antes** de generar.
3. `mvn allure:report` genera el reporte combinando resultados e historial.
4. Se guarda el historial actualizado en `.allure-history/android/history`. Primero se copia a una carpeta temporal y recién
   después reemplaza al historial anterior, para no perderlo si algo falla a mitad de camino.
5. Se comprime el reporte en `allure-report.zip`.

El script devuelve el código de salida de las pruebas, así que una falla no queda oculta aunque el reporte se genere bien.
Si Maven falla antes de ejecutar pruebas y no hay resultados, no genera un reporte vacío.

## Dos ejecuciones consecutivas

1. Ejecutar `scripts\reporte-con-historial.cmd android`. Es la primera ejecución: no hay historial previo.
2. Ejecutar el mismo comando otra vez, con el mismo emulador y la misma selección de escenarios.
3. Comprobar la cantidad de entradas de la tendencia:

```powershell
(Get-Content allure-report\history\history-trend.json | ConvertFrom-Json).Count
```

Resultado esperado: 1 entrada después de la primera ejecución y 2 después de la segunda.
4. Abrir el reporte con `mvn allure:serve` y mirar, en **Overview**, el gráfico de tendencias y, en un escenario, su historial.

No usar `allure:serve` como parte del circuito: genera un reporte temporal. El historial se toma de `allure-report/`.

## Cuidados

- No ejecutar dos instancias a la vez sobre la misma carpeta: compartirían `allure-results/` y el historial.
- Para comparar duraciones, mantener condiciones similares (mismo emulador, mismos escenarios). Un aumento no prueba por sí solo una regresión.
- Si se renombra un escenario, Allure lo trata como un caso distinto y pierde su historial individual.

## Pipeline de CI/CD (GitHub Actions)

Archivo: `.github/workflows/reporte-allure.yml`. Se ejecuta a mano (`workflow_dispatch`) y cuando cambian
`ci-resultados/`, el `pom.xml` o el propio workflow.

**Las pruebas no se ejecutan en CI.** GitHub Actions no dispone de emulador Android ni de servidor Appium para
este proyecto. Siguiendo la consigna, el pipeline usa los resultados de una ejecución local, guardados en
`ci-resultados/android/`. Eso queda marcado en el reporte: el panel Environment indica `Pruebas.ejecutadas.en.CI=No`.

| Paso del pipeline | Qué hace |
|-------------------|----------|
| Recuperar historial | Restaura la caché `.allure-history/android` de la ejecución anterior de la misma rama |
| Preparar los resultados | Copia `ci-resultados/android/` a `allure-results/`, copia el historial adentro y agrega datos del entorno |
| Generar el reporte | `mvn -B allure:report` |
| Guardar historial | Copia `allure-report/history` a `.allure-history/android/history` |
| Comprimir y publicar | `allure-report.zip` como artefacto `allure-report-android` (siempre, con `if: always()`) |
| Guardar caché | Guarda el historial actualizado para la próxima ejecución |
| Verificar el estado | Falla el job si algún resultado es `failed` o `broken`: el reporte se publica, pero el estado no se oculta |

- El orden es el del circuito de historial: recuperar → generar → guardar.
- La caché es práctica pero puede expirar o ser eliminada. Para conservación garantizada haría falta almacenamiento persistente.
- `concurrency` serializa las ejecuciones: dos jobs en paralelo partirían del mismo historial y generarían series independientes.
- El artefacto descargable de GitHub contiene el `allure-report.zip` adentro.

### Actualizar los resultados que usa CI

Después de una ejecución local de la suite:

```text
scripts\guardar-resultados-ci.cmd
```

Copia `allure-results/` (sin `history`) a `ci-resultados/android/`. Luego se hace commit y push, y el pipeline arranca solo.
La carpeta no se llama `allure-results` para que el `.gitignore` no la excluya.

## Paquete de entrega (ZIP con informe y evidencias)

Comando: `scripts\empaquetar-entrega-6.4.cmd`. Parte de `allure-results/` de la última ejecución local (que ya trae el
historial), escribe los datos del entorno, regenera el reporte con Maven guardando el registro, comprueba que el
historial tenga 2 entradas y arma `reporte-allure-6.4.zip`.

| Elemento del ZIP | De dónde sale |
|------------------|---------------|
| `allure-report/` | Reporte regenerado con Maven |
| `LEEME.md`, `abrir-reporte.cmd` | `entrega-reporte/` del repositorio |
| `INFORME.md` | `entrega-reporte/INFORME.plantilla.md`, con identificador, fecha y commit completados por el script |
| `evidencias/generacion-reporte.log` | Salida de `mvn allure:report` |
| `evidencias/*.png` | `docs/capturas/24` a `28` |
| `evidencias/verificacion-descompresion.md` | `docs/evidencias-6.4/` (se escribe a mano tras la verificación) |

El reporte se abre con `abrir-reporte.cmd`, que levanta un servidor local (JDK 18+, Python 3 o Allure CLI),
porque Allure no se ve con doble clic en `index.html`.

`scripts\reporte-con-historial.cmd` también escribe `environment.properties` en cada ejecución, para que el panel
Environment del reporte muestre plataforma, emulador, versiones y commit.
