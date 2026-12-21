package bo.umss.mercado.servidor.servicio;

import bo.umss.mercado.nucleo.limpieza.LimpiezaDatos;
import bo.umss.mercado.nucleo.stats.Frecuencias;
import bo.umss.mercado.nucleo.stats.Numeros;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import org.springframework.stereotype.Service;

// ServicioRecomendaciones: reglas if-then sobre los datos (cap.6 del
// informe). Cada regla cruza un umbral con su acción concreta y cita su
// fuente (tabla/anexo + n) para trazabilidad ARCUSUR (I5.5).
@Service
public class ServicioRecomendaciones {

    private final ServicioAnalisis analisis;

    public ServicioRecomendaciones(ServicioAnalisis analisis) {
        this.analisis = analisis;
    }

    public List<String> generar() {
        List<String> recomendaciones = new ArrayList<>();
        List<Map<String, String>> mapas = analisis.mapasTitulados();
        int total = Math.max(1, mapas.size());

        // Regla 1: Alta demanda en IA
        long interesadosIA = mapas.stream()
                .filter(f -> "IA".equals(f.getOrDefault("area_interes_posgrado", "")))
                .count();
        if (interesadosIA * 100.0 / total > 30) {
            recomendaciones.add("Alta demanda en IA (" + interesadosIA + " de " + total
                    + " titulados, fuente: tabla 3.3 Áreas de interés) -> abrir maestría modular en IA.");
        }

        // Regla 2: Recursos propios
        double recursosPropios = analisis.proporcionDonde(mapas,
                "financiamiento_formacion",
                v -> LimpiezaDatos.normalizar(v).contains("PROPIO"));
        if (!Double.isNaN(recursosPropios) && recursosPropios > 0.5) {
            recomendaciones.add("Más del 50% usa recursos propios ("
                    + String.format("%.0f", recursosPropios * 100)
                    + "%, fuente: tabla 3.4 Fuente de financiamiento, n=" + total
                    + ") -> convenio con banca / becas parciales.");
        }

        // Regla 3: Consulta al empleador baja
        List<Double> consulta = analisis.likertDe(analisis.mapasEmpleadores(),
                "likert_consulta_regular");
        long deAcuerdo = consulta.stream().filter(p -> p >= 2).count();
        int nEmpl = analisis.nValidosEmpleadores();
        if (!consulta.isEmpty() && deAcuerdo * 100.0 / consulta.size() < 50) {
            recomendaciones.add("Consulta al empleador baja ("
                    + String.format("%.0f", deAcuerdo * 100.0 / consulta.size())
                    + "%, fuente: matriz Likert ítem L3, n=" + nEmpl
                    + ") -> activar observatorio permanente.");
        }

        // Regla 4: Satisfacción menor a 3.0
        List<Double> satisfaccion = analisis.likertDe(mapas, "satisfaccion_formacion");
        if (!satisfaccion.isEmpty() && Numeros.promedio(satisfaccion) < 3.0) {
            recomendaciones.add("Satisfacción menor a 3.0 (media "
                    + String.format(Locale.US, "%.2f", Numeros.promedio(satisfaccion))
                    + ", fuente: tabla 4.2 Satisfacción con la formación, n=" + total
                    + ") -> revisar malla curricular.");
        }

        // Regla 5: Inserción lenta
        Map<String, Integer> tiempos = Frecuencias.contar(
                analisis.columnaDe(mapas, "tiempo_primer_empleo"));
        int lentos = tiempos.getOrDefault("8_12_MESES", 0)
                + tiempos.getOrDefault("MAS_12_MESES", 0);
        if (lentos * 1.0 / total > 0.25) {
            recomendaciones.add("Inserción lenta (más del 25% tarda 8+ meses, fuente: "
                    + "tabla 2.2 Tiempo al primer empleo, n=" + total
                    + ") -> fortalecer bolsa de trabajo.");
        }

        // Regla 6 (NUEVA): Más del 50% quiere posgrado
        double interesPosgrado = analisis.proporcionDonde(mapas, "interes_posgrado",
                v -> v.equals("SI"));
        if (!Double.isNaN(interesPosgrado) && interesPosgrado > 0.5) {
            recomendaciones.add("Más del 50% quiere posgrado ("
                    + String.format("%.0f", interesPosgrado * 100)
                    + "%, fuente: KPI tabla 1, n=" + total
                    + ") -> fortalecer oferta de posgrado.");
        }

        // Regla 7 (NUEVA): Menos del 30% prefiere UMSS para posgrado
        double prefiereUMSS = analisis.proporcionDonde(mapas, "institucion_futura_posgrado",
                v -> v.equals("DIR_POSGRADO_FCyT") || v.equals("EUPG"));
        if (!Double.isNaN(prefiereUMSS) && prefiereUMSS < 0.3) {
            recomendaciones.add("Menos del 30% prefiere UMSS para posgrado ("
                    + String.format("%.0f", prefiereUMSS * 100)
                    + "%, fuente: tabla 3.5 Institución futura preferida, n=" + total
                    + ") -> revisar oferta académica de la FCyT.");
        }

        // Regla 8 (NUEVA): El 70% de la demanda viene de empresas grandes/medianas
        List<Map<String, String>> empMapas = analisis.mapasEmpleadores();
        int nEmp = Math.max(1, empMapas.size());
        long grandeMediana = empMapas.stream()
                .filter(f -> "GRANDE".equals(f.getOrDefault("tamano_organizacion", ""))
                        || "MEDIANA".equals(f.getOrDefault("tamano_organizacion", "")))
                .count();
        if (grandeMediana * 100.0 / nEmp > 70) {
            recomendaciones.add("El 70% de la demanda viene de empresas grandes/medianas ("
                    + grandeMediana + " de " + nEmp
                    + ", fuente: tabla 4.1 Tamaño de organización, n=" + nEmp
                    + ") -> priorizar convenios con empresas.");
        }

        if (recomendaciones.isEmpty()) {
            recomendaciones.add(
                    "Muestra estable: mantener oferta actual y monitorear anualmente.");
        }
        return recomendaciones;
    }
}
