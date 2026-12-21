package bo.umss.mercado.servidor.servicio;

import bo.umss.mercado.servidor.datos.Empleador;
import bo.umss.mercado.servidor.datos.RepositorioEmpleadores;
import bo.umss.mercado.servidor.datos.RepositorioTitulados;
import bo.umss.mercado.servidor.datos.Titulado;
import bo.umss.mercado.servidor.servicio.ServicioImportacionCruda.Accion;
import bo.umss.mercado.servidor.servicio.ServicioImportacionCruda.Resultado;
import java.io.InputStream;
import java.util.List;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.context.event.ApplicationReadyEvent;
import org.springframework.context.event.EventListener;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Component;

@Component
public class CargadorInicial {

    private static final Logger log = LoggerFactory.getLogger(CargadorInicial.class);

    private final ServicioImportacionCruda importacion;
    private final RepositorioTitulados repoTitulados;
    private final RepositorioEmpleadores repoEmpleadores;

    public CargadorInicial(ServicioImportacionCruda importacion,
            RepositorioTitulados repoTitulados,
            RepositorioEmpleadores repoEmpleadores) {
        this.importacion = importacion;
        this.repoTitulados = repoTitulados;
        this.repoEmpleadores = repoEmpleadores;
    }

    @EventListener(ApplicationReadyEvent.class)
    public void alEstarListo() {
        try {
            limpiarRegistrosFantasma();
            detectarYLimpiarDatosStale();
            cargarTituladosSiHaceFalta();
            cargarEmpleadoresSiHaceFalta();
        } catch (Exception ex) {
            log.error("Error en carga inicial de datos: {}", ex.getMessage(), ex);
        }
    }

    private void limpiarRegistrosFantasma() {
        List<Titulado> ts = repoTitulados.findAll();
        if (!ts.isEmpty()) {
            List<Titulado> fantasmas = ts.stream()
                    .filter(t -> esCamposCriticosVaciosTitulado(t))
                    .toList();
            if (!fantasmas.isEmpty() && fantasmas.size() == ts.size()) {
                repoTitulados.deleteAll();
                log.warn("Limpieza: se eliminaron {} titulados fantasma (todos con campos críticos vacíos)", fantasmas.size());
            } else if (!fantasmas.isEmpty()) {
                log.warn("Hay {} titulados con campos críticos vacíos mezclados con reales ({}). "
                        + "No se borran automáticamente. Revise manualmente si es necesario.",
                        fantasmas.size(), ts.size());
            }
        }

        List<Empleador> es = repoEmpleadores.findAll();
        if (!es.isEmpty()) {
            List<Empleador> fantasmasEmp = es.stream()
                    .filter(e -> esCamposCriticosVaciosEmpleador(e))
                    .toList();
            if (!fantasmasEmp.isEmpty() && fantasmasEmp.size() == es.size()) {
                repoEmpleadores.deleteAll();
                log.warn("Limpieza: se eliminaron {} empleadores fantasma (todos con campos críticos vacíos)", fantasmasEmp.size());
            } else if (!fantasmasEmp.isEmpty()) {
                log.warn("Hay {} empleadores con campos críticos vacíos mezclados con reales ({}). "
                        + "No se borran automáticamente.", fantasmasEmp.size(), es.size());
            }
        }
    }

    private boolean esCamposCriticosVaciosTitulado(Titulado t) {
        return esVacio(t.getEdad())
                && esVacio(t.getGenero())
                && esVacio(t.getSituacionLaboralActual());
    }

    private boolean esCamposCriticosVaciosEmpleador(Empleador e) {
        return esVacio(e.getNombreEmpresa())
                && esVacio(e.getTipoOrganizacion())
                && esVacio(e.getSectorRubro());
    }

    private boolean esVacio(String s) {
        return s == null || s.isEmpty();
    }

    private void detectarYLimpiarDatosStale() {
        List<Titulado> ts = repoTitulados.findAll();
        if (!ts.isEmpty()) {
            long conPertinencia = ts.stream()
                    .filter(t -> t.getPertinenciaTrabajo() != null
                            && !t.getPertinenciaTrabajo().isEmpty())
                    .count();
            if (conPertinencia < ts.size() * 0.05) {
                repoTitulados.deleteAll();
                log.warn("Datos stale detectados ({} con pertinencia de {}). "
                        + "Borrados para forzar recarga.", conPertinencia, ts.size());
            }
        }
        List<Empleador> es = repoEmpleadores.findAll();
        if (!es.isEmpty()) {
            long conDerivadas = es.stream()
                    .filter(e -> e.getTamanoAgrupado() != null
                            && !e.getTamanoAgrupado().isEmpty())
                    .count();
            if (conDerivadas < es.size() * 0.05) {
                repoEmpleadores.deleteAll();
                log.warn("Empleadores stale detectados. Borrados para forzar recarga.");
            }
        }
    }

    private void cargarTituladosSiHaceFalta() throws Exception {
        if (repoTitulados.count() > 0) {
            log.info("Titulados: ya hay {} registros en la BD, no se recarga", repoTitulados.count());
            return;
        }
        try (InputStream is = new ClassPathResource("datos-iniciales/titulados.csv").getInputStream()) {
            Resultado r = importacion.importarTitulados(is, Accion.DUPLICAR);
            log.info("Carga inicial titulados: {}", r);
            if (r.nuevos() == 0) {
                log.error("No se cargaron titulados. Verificar formato de datos-iniciales/titulados.csv");
            }
        }
    }

    private void cargarEmpleadoresSiHaceFalta() throws Exception {
        if (repoEmpleadores.count() > 0) {
            log.info("Empleadores: ya hay {} registros en la BD, no se recarga", repoEmpleadores.count());
            return;
        }
        try (InputStream is = new ClassPathResource("datos-iniciales/empleadores.csv").getInputStream()) {
            Resultado r = importacion.importarEmpleadores(is, Accion.DUPLICAR);
            log.info("Carga inicial empleadores: {}", r);
            if (r.nuevos() == 0) {
                log.error("No se cargaron empleadores. Verificar formato de datos-iniciales/empleadores.csv");
            }
        }
    }
}