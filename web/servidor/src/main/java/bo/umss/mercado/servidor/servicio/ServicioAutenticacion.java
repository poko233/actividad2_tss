package bo.umss.mercado.servidor.servicio;

import com.vaadin.flow.server.VaadinSession;
import org.springframework.stereotype.Service;

@Service
public class ServicioAutenticacion {

    private static final String USUARIO_ADMIN = "admin";
    private static final String CLAVE_ADMIN = "#TallerDeSimulaciondeS1st3m4s2026";
    private static final String ATRIBUTO_AUTENTICADO = "usuario_autenticado";

    public boolean autenticar(String usuario, String clave) {
        if (usuario == null || clave == null) {
            return false;
        }
        return USUARIO_ADMIN.equals(usuario.trim())
                && CLAVE_ADMIN.equals(clave.trim());
    }

    public void iniciarSesion(String usuario) {
        VaadinSession.getCurrent().setAttribute(ATRIBUTO_AUTENTICADO, usuario);
    }

    public void cerrarSesion() {
        VaadinSession.getCurrent().setAttribute(ATRIBUTO_AUTENTICADO, null);
    }

    public boolean estaAutenticado() {
        Object atributo = VaadinSession.getCurrent().getAttribute(ATRIBUTO_AUTENTICADO);
        return atributo != null && !atributo.toString().isEmpty();
    }

    public String getUsuarioAutenticado() {
        Object atributo = VaadinSession.getCurrent().getAttribute(ATRIBUTO_AUTENTICADO);
        if (atributo == null) {
            return "";
        }
        return atributo.toString();
    }
}
