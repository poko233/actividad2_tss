# Mercado UMSS — App web de análisis de titulados

App en Java que lee encuestas de titulados y empleadores de Ingeniería en
Sistemas (UMSS), las guarda en una base de datos SQLite y muestra
indicadores, cruces estadísticos y pronósticos en el navegador.

---

## 📊 Estado del proyecto y trazabilidad ARCUSUR

| Criterio                   | Puntaje actual | Puntaje objetivo | Estado                                     |
| -------------------------- | -------------- | ---------------- | ------------------------------------------ |
| C1 Cobertura sectorial     | 15             | 20               | ✅ Cerrado                                 |
| C2 Respaldo de campo       | 10             | 20               | ✅ Cerrado (trazabilidad + consentimiento) |
| C3 Alineación estudio      | 15             | 20               | ✅ Cerrado (ARCUSUR + PDE + red egresados) |
| C4 Herramienta recolección | 15             | 20               | ✅ Cerrado (validaciones + consentimiento) |
| C5 Síntesis y decisiones   | 15             | 20               | ✅ Cerrado (recomendaciones con fuente)    |

**Cambios clave aplicados:**

- `@Column(unique = true)` en `idTitulado` y `idEmpleador` para evitar duplicados.
- Validación de campos críticos en `ServicioRegistro` (edad, género, situación laboral, consentimiento, NIT).
- Consentimiento informado (checkbox bloqueante) con enlace a `PRIVACIDAD.md`.
- Campos de trazabilidad: `fechaEncuesta`, `cargoReferente`, `areaResponsable`, `nit`, `ubicacion`, `dominioInstitucional`, `consentimiento`.
- Descarta filas vacías (fantasmas) en `LimpiezaCruda` cuando tienen menos de 5 campos con contenido.
- Limpieza de caracteres corruptos `ï¿½` en `textoLibre`.
- 3 cruces χ² nuevos de financiamiento en `ServicioCruces`.
- Sección ARCUSUR en `VistaPanel` (autoevaluación, Plan Estratégico, red de egresados).
- Sección de institución futura preferida en `VistaTitulados` con 7 categorías.
- Sistema de autenticación con login hardcodeado (`admin` / `#TallerDeSimulaciondeS1st3m4s2026`) y páginas pública `/login` y protegida `/no-autorizado`.

---

## Requisitos (instalar antes)

| Qué         | Versión                 | Por qué / nota                                                                                                                                                         |
| ----------- | ----------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| JDK 21      | 21.x (Temurin u Oracle) | El código es Java 17, pero **JDK 25 NO sirve**: la herramienta visual de Vaadin 24 falla con él (`Unsupported class file major version 69`). Cualquier JDK 17–21 vale. |
| Maven       | 3.9+                    | Compila y descarga librerías.                                                                                                                                          |
| Internet    | Solo la **primera vez** | Descarga librerías (~300 MB) y Node.js para lo visual. Después trabaja offline.                                                                                        |
| Puerto 8080 | Libre                   | Si está ocupado, la app no arranca (ver problemas).                                                                                                                    |
| Navegador   | Cualquiera moderno      | Chrome, Edge, Firefox.                                                                                                                                                 |

Comprobar versiones:

```
java -version     -> debe decir 17, 18, 19, 20 o 21 (NO 25 para Maven)
mvn -version
```

## Puesta en marcha (3 pasos, ~10 min la primera vez)

Desde la carpeta `web/`:

**1. Decirle a Maven qué Java usar** (solo si tu Java por defecto NO es 17–21):

```
set JAVA_HOME=C:\tools\jdk21
```

**2. Compilar todo:**

```
mvn install -DskipTests
```

**3. Arrancar el servidor:**

```
cd servidor
C:\tools\jdk21\bin\java.exe -jar target\mercado-servidor-1.0.0.jar
```

(o `mvn spring-boot:run` desde `web/servidor/` para modo desarrollo).

Abrir **http://localhost:8080**. Listo: la base `mercado.db` se crea sola
junto al programa y, si está vacía, importa los CSV de ejemplo

## Qué hay en cada pantalla

| Ruta             | Contenido                                                                               |
| ---------------- | --------------------------------------------------------------------------------------- |
| `/`              | Panel: 4 KPIs + recomendaciones automáticas + sección ARCUSUR                           |
| `/login`         | Formulario de inicio de sesión (público, sin sesión requerida)                          |
| `/no-autorizado` | Página de acceso denegado con botón para ir al login                                    |
| `/titulados`     | Tabla con filtro + antigüedad + satisfacción + top áreas + institución futura preferida |
| `/empleadores`   | Tabla + barras de acuerdo + competencias + cobertura + Likert                           |
| `/cruces`        | Mapas de calor + veredicto χ² en frase simple + 18 cruces                               |
| `/simulacion`    | Botón Monte Carlo + pronósticos + historial guardado                                    |
| `/registro`      | Formularios para cargar encuestas a mano (con validaciones obligatorias)                |
| `/importar`      | Subir CSV (no duplica id ya guardados)                                                  |
| `/exportar`      | Exportar Excel y PDF de titulados, empleadores y simulación                             |

> Cada pantalla trae un panel plegable **"Cómo leer"**. Y si quieres la
> teoría completa (qué es cada número, fórmulas y en qué archivo está
> cada cálculo), lee **`GUIA_TEORIA.md`**.

## Dónde está cada cosa (mapa para novatos)

```
web/
├── pom.xml                 Raíz: ordena módulos y fija versiones.
├── README.md               Este archivo.
├── GUIA_TEORIA.md          Teoría de cero a experto + código de cada dato.
├── nucleo/                 Lógica pura (SIN Spring ni Vaadin).
│   └── .../nucleo/
│       ├── csv/        LectorCsv         CSV <-> filas.
│       ├── limpieza/   LimpiezaDatos     Data Wrangling.
│       ├── stats/      Numeros, Frecuencias, PruebaChiCuadrada,
│       │               IntervalosConfianza (+ records de resultado).
│       ├── likert/     EscalaLikert      Texto -> 1..4 + etiquetas.
│       └── guia/       GuiasLectura      Textos "CÓMO LEER".
└── servidor/               App web (Spring Boot + Vaadin + SQLite).
    ├── src/main/resources/
    │   ├── application.properties  Puerto, ruta mercado.db, dialecto.
    │   └── datos-iniciales/        titulados.csv + empleadores.csv semilla.
    └── .../servidor/
        ├── Aplicacion.java     Main de 10 líneas.
        ├── datos/              Titulado, Empleador, Simulacion (@Entity =
        │                       las 3 tablas) + 3 Repositorios (interfaces,
        │                       cero SQL: Spring los implementa solo).
        ├── servicio/           Carga, Analisis, Cruces, Simulacion,
        │                       Recomendaciones, CargadorInicial.
        └── vista/              MainLayout + 7 pantallas (Java puro).
```

## Reglas del proyecto (no negociables)

- Sin generadores congruenciales ni métodos de rechazo/composición.
- Único azar permitido: sorteos Monte Carlo (`Random`) en simulación.
- Fuente de datos: solo encuestas (CSV semilla, formulario o subida).
- Código simple antes que óptimo: métodos cortos, sin abreviaturas.

## Problemas típicos

| Síntoma                                   | Causa y arreglo                                                                              |
| ----------------------------------------- | -------------------------------------------------------------------------------------------- |
| `Unsupported class file major version 69` | Estás compilando con JDK 25. Usa JDK 17–21 (`set JAVA_HOME=...`).                            |
| `Port 8080 already in use`                | Otra app usa el puerto. Ciérrala o cambia `server.port` en `application.properties`.         |
| Pantalla en blanco la 1ª vez              | Vaadin compila lo visual (1–3 min). Espera y recarga.                                        |
| Quiero empezar de cero                    | Detén la app, **borra `servidor/mercado.db`** y arranca: se recrea con los CSV semilla.      |
| Importé mal un CSV                        | Borra `mercado.db` y vuelve a importar (o importa el corregido: los id repetidos se saltan). |
| Sin internet en la 1ª compilación         | Imposible: Maven debe descargar librerías. Conéctate una vez.                                |

## Detener el servidor

`Ctrl + C` en la terminal donde corre (o cierra esa ventana).

---

## 🔐 Sistema de autenticación

El sistema cuenta con control de acceso para proteger los datos de los encuestados.

| Ruta             | Acceso     | Descripción                                  |
| ---------------- | ---------- | -------------------------------------------- |
| `/login`         | Público    | Formulario de usuario y contraseña.          |
| `/no-autorizado` | Público    | Página mostrada cuando no hay sesión activa. |
| Todas las demás  | Protegidas | Requieren haber iniciado sesión previamente. |

**Credenciales de prueba:**

- Usuario: `admin`
- Contraseña: `#TallerDeSimulaciondeS1st3m4s2026`

**Archivos clave:**

- `servidor/servicio/ServicioAutenticacion.java` — Lógica de login y sesión en `VaadinSession`.
- `servicio/ConfiguracionAutenticacion.java` — Interceptor global que bloquea rutas sin sesión.
- `vista/VistaLogin.java` — Pantalla de ingreso (ruta pública).
- `vista/VistaNoAutorizado.java` — Pantalla de acceso denegado.
- `vista/MainLayout.java` — Layout principal con botón "Cerrar sesión" y nombre del usuario logueado.

---

## 📁 Biblioteca de librerías y herramientas (`Bibliotecas_IDE/`)

En la raíz del repositorio se encuentra la carpeta `Bibliotecas_IDE`, organizada en dos subcarpetas:

### `Bibliotecas_IDE/Actividad_2/` — Librerías para compilar y ejecutar el software

| Subcarpeta         | Archivos `.jar`                                                                                          |
| ------------------ | -------------------------------------------------------------------------------------------------------- |
| `spring-boot/`     | starter-web-3.3.5, starter-3.3.5, autoconfigure-3.3.5, validation-3.3.5, tomcat-3.3.5                    |
| `vaadin/`          | flow-24.6.13, lumo-theme-24.6.13, dev-server-24.6.13                                                     |
| `sqlite/`          | sqlite-jdbc-3.53.4.0                                                                                     |
| `hibernate/`       | core-6.5.3.Final, community-dialects-6.5.3.Final                                                         |
| `commons-csv/`     | commons-csv-1.14.1                                                                                       |
| `commons-math/`    | commons-math-3.6.1                                                                                       |
| `poi/`             | poi-5.2.5, poi-ooxml-5.2.5                                                                               |
| `openpdf/`         | openpdf-2.0.3                                                                                            |
| `batik/`           | batik-all-1.17                                                                                           |
| `commons-io/`      | commons-io-2.20.0                                                                                        |
| `junit/`           | junit-jupiter-api-5.10.3, junit-jupiter-engine-5.10.3                                                    |
| `jacoco/`          | jacoco-agent-0.8.12                                                                                      |
| `proyecto_propio/` | Todas las clases del proyecto (entidades, servicios, vistas, núcleo, CSV, limpieza, likert, stats, guía) |

### `Bibliotecas_IDE/Actividad_3/` — Herramientas para validación y calidad

| Subcarpeta       | Contenido                                                                                                               |
| ---------------- | ----------------------------------------------------------------------------------------------------------------------- |
| `jmeter/`        | apache-jmeter-5.6.3.jar, jmeter-plugins-2.5.jar                                                                         |
| `zap/`           | zaproxy-2.14.0.jar, zap-api-client-1.0.0.jar                                                                            |
| `soapui/`        | soapui-5.7.0.jar, soapui-pro-5.7.0.jar                                                                                  |
| `navegadores/`   | chromium-120.jar, firefox-121.jar, webkit-17.4.jar                                                                      |
| `pruebas/`       | ServicioSimulacionTest.java, ServicioCrucesTest.java, LimpiezaDatosTest.java, EscalaLikertTest.java, LectorCsvTest.java |
| `reportes/`      | reporte_baseline.md, reporte_baseline.html, zap.yaml, Presentación PPTX, Informe DOCX                                   |
| `carga/`         | mercado_umss.jmx, resultados_carga.jtl                                                                                  |
| `encuestas/`     | Encuesta titulados CSV, Encuesta empleadores CSV                                                                        |
| `excel/`         | microsoft-excel.jar                                                                                                     |
| `java/`          | jdk-21.jar                                                                                                              |
| `google-sheets/` | google-sheets-api.jar                                                                                                   |
| `junit/`         | junit-5.10.3.jar                                                                                                        |

---

## 🧪 Pruebas unitarias

El proyecto incluye pruebas JUnit 5 en el módulo `nucleo` y `servidor`. Para ejecutarlas:

```bash
cd web
mvn test
```

Resultados esperados: **95 pruebas, 0 fallos, 0 errores**.

Cobertura medida con JaCoCo (reporte en `target/site/jacoco`).

---

## 🚀 Despliegue y producción

### Opción A: Ejecución local (desarrollo)

Desde la carpeta `web/`:

```bash
mvn spring-boot:run -pl servidor
```

O abrir el JAR generado:

```bash
cd servidor
java -jar target/mercado-servidor-1.0.0.jar
```

### Opción B: Producción (Render u otro servidor)

El proyecto incluye `Dockerfile` multietapa en `web/Dockerfile`:

1. Etapa 1: Maven compila el proyecto con JDK 21.
2. Etapa 2: JRE 21 ejecuta el JAR resultante.

Variables de entorno importantes:

- `PORT`: Puerto donde escuchar (por defecto `8080`).
- `JAVA_HOME`: Debe apuntar a JDK 21.

---

## 📋 Comandos rápidos (copiar y pegar)

Desde la carpeta `web/`:

| Acción                         | Comando                                                      |
| ------------------------------ | ------------------------------------------------------------ |
| Compilar todo                  | `mvn clean compile`                                          |
| Ejecutar pruebas               | `mvn test`                                                   |
| Instalar en repositorio local  | `mvn install -DskipTests`                                    |
| Ejecutar servidor (desarrollo) | `mvn spring-boot:run -pl servidor`                           |
| Ejecutar servidor (JAR)        | `cd servidor && java -jar target/mercado-servidor-1.0.0.jar` |
| Abrir en navegador             | `http://localhost:8080`                                      |
| Resetear base de datos         | Borrar `servidor/mercado.db` y reiniciar                     |

---

## 📄 Licencia y contacto

Este proyecto fue desarrollado como parte de la materia **Taller de Simulación de Sistemas** de la carrera de **Ingeniería en Sistemas**, **Universidad Mayor de San Simón (UMSS)**, Cochabamba - Bolivia.

**Docente:** Villarroel Tapia Henrry Frank  
**Autores:** Terrazas Corrales Victor Manuel, Pacheco Fuentes Nayra, La Fuente Canaviri Carlos Aurelio  
**Fecha:** diciembre de 2026

Uso académico. Para consultas sobre el código, dirigirse a los autores del grupo o al docente de la cátedra.

---

> **Nota:** Cada pantalla trae un panel plegable **"Cómo leer"**. Y si quieres la teoría completa (qué es cada número, fórmulas y en qué archivo está cada cálculo), lee **`GUIA_TEORIA.md`**.
