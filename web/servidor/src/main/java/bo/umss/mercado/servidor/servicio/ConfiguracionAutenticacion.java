package bo.umss.mercado.servidor.servicio;

import org.springframework.stereotype.Service;
import com.vaadin.flow.server.ServiceInitEvent;
import com.vaadin.flow.server.VaadinServiceInitListener;
import com.vaadin.flow.server.VaadinSession;
import com.vaadin.flow.server.UIInitListener;
import com.vaadin.flow.router.BeforeEnterEvent;
import com.vaadin.flow.router.BeforeEnterListener;
import com.vaadin.flow.router.Location;
import com.vaadin.flow.component.UI;

@Service
public class ConfiguracionAutenticacion implements VaadinServiceInitListener {

    private static final String ATRIBUTO_AUTENTICADO = "usuario_autenticado";

    @Override
    public void serviceInit(ServiceInitEvent event) {
        event.getSource().addUIInitListener(uiInitEvent -> {
            UI ui = uiInitEvent.getUI();
            ui.addBeforeEnterListener(this::verificarAcceso);
        });
    }

    private void verificarAcceso(BeforeEnterEvent event) {
        Location destino = event.getLocation();
        String ruta = destino.getPath(); // sin "/" inicial: "login", "no-autorizado", "titulados", ""

        // Rutas públicas: permitir siempre
        if (ruta.equals("login") || ruta.equals("no-autorizado")) {
            return;
        }

        // Ruta raíz sin sesión -> ir al login
        if (ruta.isEmpty()) {
            if (!estaAutenticado()) {
                event.forwardTo("login");
            }
            return;
        }

        // Cualquier otra ruta requiere autenticación
        if (!estaAutenticado()) {
            event.forwardTo("no-autorizado");
        }
    }

    private boolean estaAutenticado() {
        Object atributo = VaadinSession.getCurrent().getAttribute(ATRIBUTO_AUTENTICADO);
        return atributo != null && !atributo.toString().isEmpty();
    }
}
