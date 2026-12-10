package steps;

import io.cucumber.java.After;
import io.cucumber.java.Before;
import io.cucumber.java.Scenario;
import org.openqa.selenium.OutputType;
import org.openqa.selenium.TakesScreenshot;
import support.TestContext;

import java.net.MalformedURLException;

/**
 * Hooks de Cucumber: se ejecutan alrededor de CADA escenario (y de cada fila de un Scenario Outline), sin
 * filtros por etiqueta, así que alcanzan a todos los escenarios de la suite.
 *
 * Responsabilidades:
 * - @Before: abrir una sesión nueva de Appium. Al no usar noReset, Appium reinstala el estado inicial de la app,
 *   por lo que cada escenario parte sin sesión iniciada y con el carrito vacío.
 * - @After: adjuntar una captura si el escenario falló y cerrar la sesión.
 *
 * Esta clase es la única responsable de abrir y cerrar el driver: ningún paso llama a quit().
 * Las verificaciones funcionales quedan en los pasos; los Hooks no comprueban nada del negocio.
 */
public class Hooks {

    private final TestContext context;

    public Hooks(TestContext context) {
        this.context = context;
    }

    @Before
    public void abrirApp() throws MalformedURLException {
        context.start();
    }

    @After
    public void cerrarApp(Scenario scenario) {
        try {
            if (scenario.isFailed() && context.hasDriver()) {
                adjuntarCaptura(scenario);
            }
        } finally {
            // Se cierra siempre, aunque el escenario haya fallado o la captura no se haya podido tomar
            context.quit();
        }
    }

    /** Si la captura falla (por ejemplo, sesión caída), se ignora para no ocultar el error real del escenario. */
    private void adjuntarCaptura(Scenario scenario) {
        try {
            byte[] captura = ((TakesScreenshot) context.driver()).getScreenshotAs(OutputType.BYTES);
            scenario.attach(captura, "image/png", "Captura al fallar");
        } catch (RuntimeException e) {
            scenario.log("No se pudo tomar la captura: " + e.getMessage());
        }
    }
}
