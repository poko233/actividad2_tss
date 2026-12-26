package bo.umss.mercado.servidor.vista;

import bo.umss.mercado.servidor.servicio.ServicioAutenticacion;
import com.vaadin.flow.component.button.Button;
import com.vaadin.flow.component.html.Div;
import com.vaadin.flow.component.html.H1;
import com.vaadin.flow.component.notification.Notification;
import com.vaadin.flow.component.orderedlayout.FlexComponent;
import com.vaadin.flow.component.orderedlayout.VerticalLayout;
import com.vaadin.flow.component.textfield.PasswordField;
import com.vaadin.flow.component.textfield.TextField;
import com.vaadin.flow.router.BeforeEnterEvent;
import com.vaadin.flow.router.BeforeEnterObserver;
import com.vaadin.flow.router.PageTitle;
import com.vaadin.flow.router.Route;
import com.vaadin.flow.server.VaadinSession;

@Route(value = "login")
@PageTitle("Login | Mercado UMSS")
public class VistaLogin extends VerticalLayout implements BeforeEnterObserver {

    private final ServicioAutenticacion auth = new ServicioAutenticacion();

    private final TextField campoUsuario = new TextField("Usuario");
    private final PasswordField campoClave = new PasswordField("Contraseña");
    private final Button botonIngresar = new Button("Ingresar");

    public VistaLogin() {
        setSizeFull();
        setJustifyContentMode(FlexComponent.JustifyContentMode.CENTER);
        setAlignItems(FlexComponent.Alignment.CENTER);
        getStyle().set("background", "#f8fafc").set("min-height", "100vh");

        Div tarjeta = new Div();
        tarjeta.getStyle()
                .set("background", "#ffffff")
                .set("padding", "40px")
                .set("border-radius", "12px")
                .set("box-shadow", "0 8px 24px rgba(0,0,0,.1)")
                .set("max-width", "400px")
                .set("width", "100%");

        H1 titulo = new H1("Mercado UMSS");
        titulo.getStyle().set("color", "#0b3d62").set("font-size", "24px")
                .set("font-weight", "700").set("margin-bottom", "8px");

        Div subtitulo = new Div();
        subtitulo.setText("Ingreso al sistema de análisis de mercado laboral");
        subtitulo.getStyle().set("color", "#666").set("font-size", "13px")
                .set("margin-bottom", "24px");

        campoUsuario.setPlaceholder("Ingresa tu usuario");
        campoUsuario.setWidthFull();
        campoUsuario.setRequiredIndicatorVisible(true);

        campoClave.setPlaceholder("Ingresa tu contraseña");
        campoClave.setWidthFull();
        campoClave.setRequiredIndicatorVisible(true);

        botonIngresar.getStyle()
                .set("background", "#0b3d62").set("color", "white")
                .set("border", "none").set("padding", "12px 24px")
                .set("border-radius", "8px").set("font-weight", "600")
                .set("font-size", "14px").set("cursor", "pointer")
                .set("width", "100%");
        botonIngresar.addClickListener(e -> intentarIngreso());

        campoUsuario.addKeyPressListener(Enter -> {
            if (Enter.getKey() == com.vaadin.flow.component.Key.ENTER) {
                campoClave.focus();
            }
        });
        campoClave.addKeyPressListener(Enter -> {
            if (Enter.getKey() == com.vaadin.flow.component.Key.ENTER) {
                intentarIngreso();
            }
        });

        tarjeta.add(titulo, subtitulo, campoUsuario, campoClave, botonIngresar);
        add(tarjeta);
    }

    @Override
    public void beforeEnter(BeforeEnterEvent event) {
        if (auth.estaAutenticado()) {
            event.forwardTo("");
        }
    }

    private void intentarIngreso() {
        String usuario = campoUsuario.getValue();
        String clave = campoClave.getValue();

        if (auth.autenticar(usuario, clave)) {
            auth.iniciarSesion(usuario);
            getUI().ifPresent(ui -> ui.navigate(""));
        } else {
            Notification.show("Usuario o contraseña incorrectos",
                    3000, Notification.Position.TOP_CENTER);
            campoClave.clear();
            campoClave.focus();
        }
    }
}
