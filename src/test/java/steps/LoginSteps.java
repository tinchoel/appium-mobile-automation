package steps;

import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import support.CsvReader;
import support.TestContext;

import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

/** Pasos del login, resueltos con HomeScreen y LoginScreen. */
public class LoginSteps {

    private static final String ARCHIVO_USUARIOS = "data/usuarios.csv";

    private final TestContext context;

    public LoginSteps(TestContext context) {
        this.context = context;
    }

    @Given("que el usuario se encuentra en la pantalla de inicio de sesión")
    public void usuarioEnPantallaDeLogin() {
        context.home().goToLogin();
        assertTrue(context.login().isDisplayed(), "Debe verse la pantalla de inicio de sesión");
    }

    @Given("que el usuario inició sesión con el usuario {string} y la contraseña {string}")
    public void usuarioIniciaSesion(String usuario, String contrasena) {
        context.home().goToLogin();
        context.login().login(usuario, contrasena);
        assertTrue(context.home().isProductScreenDisplayed(), "Después del login debe verse el catálogo");
    }

    /** Completa usuario y contraseña con los datos del caso indicado en data/usuarios.csv. */
    @When("ingresa las credenciales del caso {string}")
    public void ingresaLasCredencialesDelCaso(String caso) {
        Map<String, String> datos = CsvReader.row(ARCHIVO_USUARIOS, "caso", caso);
        ingresaElUsuario(datos.get("usuario"));
        ingresaLaContrasena(datos.get("contrasena"));
    }

    @When("ingresa el usuario {string}")
    public void ingresaElUsuario(String usuario) {
        if (!usuario.isEmpty()) { // una celda vacía de un Examples significa "no completar el campo"
            context.login().enterUsername(usuario);
        }
    }

    @When("ingresa la contraseña {string}")
    public void ingresaLaContrasena(String contrasena) {
        if (!contrasena.isEmpty()) {
            context.login().enterPassword(contrasena);
        }
    }

    @When("presiona el botón de iniciar sesión")
    public void presionaIniciarSesion() {
        context.login().clickLogin();
    }

    @Then("debería visualizar el catálogo de productos")
    public void visualizaElCatalogo() {
        assertTrue(context.home().isProductScreenDisplayed(), "Debe verse el catálogo de productos");
        assertEquals("Products", context.home().getProductTitle(), "Título del catálogo");
    }

    /** Rechazo del acceso: sigue visible el login y no aparece el indicador del área autenticada (el catálogo). */
    @Then("debería permanecer en la pantalla de inicio de sesión")
    public void permaneceEnLogin() {
        assertTrue(context.login().isDisplayed(), "Debe seguir visible la pantalla de inicio de sesión");
        assertTrue(context.home().isCatalogAbsent(), "No debe verse el catálogo: el usuario no está autenticado");
    }

    /** Verifica el texto del mensaje de error; alcanza con que el mensaje de la app contenga el texto esperado. */
    @Then("debería visualizar el mensaje de error {string}")
    public void visualizaElMensajeDeError(String esperado) {
        String mensaje = context.login().getErrorMessage();
        assertTrue(mensaje.contains(esperado),
                "Mensaje de error esperado: \"" + esperado + "\". Se vio: \"" + mensaje + "\"");
    }

    /** Verifica el resultado esperado que figura en data/usuarios.csv para el caso indicado. */
    @Then("debería ver el resultado esperado del caso {string}")
    public void veElResultadoDelCaso(String caso) {
        verificarResultado(CsvReader.row(ARCHIVO_USUARIOS, "caso", caso));
    }

    /** Resultados posibles: "catálogo" (login correcto) o "rechazo" (sigue en el login con el mensaje de la columna mensaje). */
    private void verificarResultado(Map<String, String> datos) {
        switch (datos.get("resultado")) {
            case "catálogo" -> visualizaElCatalogo();
            case "rechazo" -> {
                permaneceEnLogin();
                visualizaElMensajeDeError(datos.get("mensaje"));
            }
            default -> throw new IllegalArgumentException("Resultado no reconocido: " + datos.get("resultado"));
        }
    }
}
