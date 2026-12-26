package bo.umss.mercado.servidor.vista;

import com.vaadin.flow.component.button.Button;
import com.vaadin.flow.component.html.Div;
import com.vaadin.flow.component.html.H1;
import com.vaadin.flow.component.icon.Icon;
import com.vaadin.flow.component.icon.VaadinIcon;
import com.vaadin.flow.component.orderedlayout.FlexComponent;
import com.vaadin.flow.component.orderedlayout.VerticalLayout;
import com.vaadin.flow.router.PageTitle;
import com.vaadin.flow.router.Route;

@Route(value = "no-autorizado")
@PageTitle("No autorizado | Mercado UMSS")
public class VistaNoAutorizado extends VerticalLayout {

    public VistaNoAutorizado() {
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
                .set("max-width", "500px")
                .set("width", "100%");

        Icon icono = new Icon(VaadinIcon.LOCK);
        icono.getStyle().set("color", "#e17055").set("font-size", "48px");

        H1 titulo = new H1("No autorizado");
        titulo.getStyle().set("color", "#e17055").set("font-size", "24px")
                .set("font-weight", "700").set("margin-top", "16px")
                .set("margin-bottom", "8px");

        Div mensaje = new Div();
        mensaje.setText("Debes iniciar sesión para acceder a esta página.");
        mensaje.getStyle().set("color", "#666").set("font-size", "14px")
                .set("margin-bottom", "24px");

        Button btnIngresar = new Button("Ir al login", e -> getUI().ifPresent(ui -> ui.navigate("login")));
        btnIngresar.getStyle()
                .set("background", "#0b3d62").set("color", "white")
                .set("border", "none").set("padding", "12px 24px")
                .set("border-radius", "8px").set("font-weight", "600")
                .set("font-size", "14px").set("cursor", "pointer");

        tarjeta.add(icono, titulo, mensaje, btnIngresar);
        add(tarjeta);
    }
}
