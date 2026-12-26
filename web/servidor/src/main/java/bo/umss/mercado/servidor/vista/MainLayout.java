package bo.umss.mercado.servidor.vista;

import com.vaadin.flow.component.applayout.AppLayout;
import com.vaadin.flow.component.applayout.DrawerToggle;
import com.vaadin.flow.component.button.Button;
import com.vaadin.flow.component.html.H1;
import com.vaadin.flow.component.html.Span;
import com.vaadin.flow.component.icon.Icon;
import com.vaadin.flow.component.icon.VaadinIcon;
import com.vaadin.flow.component.orderedlayout.FlexComponent;
import com.vaadin.flow.component.orderedlayout.HorizontalLayout;
import com.vaadin.flow.component.tabs.Tab;
import com.vaadin.flow.component.tabs.Tabs;
import com.vaadin.flow.router.RouterLink;
import com.vaadin.flow.server.VaadinSession;
import com.vaadin.flow.component.Component;

public class MainLayout extends AppLayout {

    public MainLayout() {
        String usuario = getUsuarioAutenticado();

        H1 titulo = new H1("Mercado Titulados · Ing. Sistemas UMSS");
        titulo.getStyle().set("font-size", "1.2em").set("margin", "0");

        Span usuarioSpan = new Span("Usuario: " + usuario);
        usuarioSpan.getStyle().set("font-size", "11px").set("color", "#666")
                .set("margin-left", "8px");

        Button btnLogout = new Button("Cerrar sesión", new Icon(VaadinIcon.SIGN_OUT));
        btnLogout.getStyle()
                .set("background", "#e17055").set("color", "white")
                .set("border", "none").set("padding", "6px 14px")
                .set("border-radius", "6px").set("font-weight", "600")
                .set("font-size", "12px").set("cursor", "pointer");
        btnLogout.addClickListener(e -> {
            cerrarSesion();
            getUI().ifPresent(ui -> ui.navigate("login"));
        });

        HorizontalLayout barra = new HorizontalLayout(new DrawerToggle(), titulo, usuarioSpan, btnLogout);
        barra.setAlignItems(FlexComponent.Alignment.CENTER);
        barra.getStyle().set("gap", "12px");
        addToNavbar(barra);

        Tabs menu = new Tabs(
                pestañaPara("Panel", VistaPanel.class),
                pestañaPara("Titulados", VistaTitulados.class),
                pestañaPara("Empleadores", VistaEmpleadores.class),
                pestañaPara("Simulación", VistaSimulacion.class),
                pestañaPara("Registrar", VistaRegistro.class),
                pestañaPara("Importar CSV", VistaImportar.class),
                pestañaPara("Exportar", VistaExportar.class));
        menu.setOrientation(Tabs.Orientation.VERTICAL);
        addToDrawer(menu);
    }

    private String getUsuarioAutenticado() {
        Object atributo = VaadinSession.getCurrent().getAttribute("usuario_autenticado");
        return atributo == null ? "" : atributo.toString();
    }

    private void cerrarSesion() {
        VaadinSession.getCurrent().setAttribute("usuario_autenticado", null);
    }

    private Tab pestañaPara(String texto, Class<? extends Component> vista) {
        RouterLink enlace = new RouterLink(texto, vista);
        return new Tab(enlace);
    }
}
