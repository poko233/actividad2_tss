#!/usr/bin/env bash
###############################################################################
# INSTALADOR Y EJECUTOR - MERCADO UMSS (TallerSS - Ingeniería en Sistemas)
# ---------------------------------------------------------------
# Requisitos: JDK 21 (Temurin), Maven 3.9.9, conexión a Internet.
# Este script verifica/instala Java y Maven, compila el proyecto, ejecuta
# el servidor Spring Boot y abre el navegador en http://localhost:8080.
#
# Uso:    chmod +x instalar.sh && ./instalar.sh
###############################################################################
set -euo pipefail

CARPETA_PROYECTO="$(cd "$(dirname "$0")/web" && pwd)"
JAVA_VERSION="21"
MAVEN_VERSION="3.9.9"
PUERTO="8080"

echo "============================================================================="
echo " INSTALADOR Y EJECUTOR - MERCADO UMSS"
echo "============================================================================="
echo

# ----------------------------------------------------------------------------
# 1. Detectar carpeta del proyecto
# ----------------------------------------------------------------------------
if [[ ! -f "$CARPETA_PROYECTO/pom.xml" ]]; then
    echo "[ERROR] No se encontro pom.xml en $CARPETA_PROYECTO"
    echo "        Ejecuta este script desde la raiz del repositorio clonado."
    exit 1
fi
echo "[OK] Proyecto localizado en: $CARPETA_PROYECTO"

# ----------------------------------------------------------------------------
# 2. Verificar/instalar Java JDK 21 (Temurin / Adoptium)
# ----------------------------------------------------------------------------
echo
echo "[PASO 1/5] Verificando Java JDK ${JAVA_VERSION}..."

if ! command -v java &>/dev/null; then
    echo "[INFO] Java no encontrado. Instalando JDK 21 Temurin..."
    instalar_java
else
    JAVA_VER_OUTPUT=$(java -version 2>&1 | head -n1)
    echo "$JAVA_VER_OUTPUT"
    if echo "$JAVA_VER_OUTPUT" | grep -q "${JAVA_VERSION}."; then
        echo "[OK] Java JDK ${JAVA_VERSION} disponible."
    else
        echo "[INFO] Java encontrado pero no es version ${JAVA_VERSION}. Instalando JDK 21..."
        instalar_java
    fi
fi

# ----------------------------------------------------------------------------
# 3. Verificar/instalar Maven
# ----------------------------------------------------------------------------
echo
echo "[PASO 2/5] Verificando Apache Maven ${MAVEN_VERSION}..."

if ! command -v mvn &>/dev/null; then
    echo "[INFO] Maven no encontrado. Instalando Apache Maven ${MAVEN_VERSION}..."
    instalar_maven
else
    MAVEN_VER_OUTPUT=$(mvn -version 2>&1 | head -n1)
    echo "$MAVEN_VER_OUTPUT"
    if echo "$MAVEN_VER_OUTPUT" | grep -q "${MAVEN_VERSION}"; then
        echo "[OK] Apache Maven ${MAVEN_VERSION} disponible."
    else
        echo "[INFO] Maven encontrado pero no es version ${MAVEN_VERSION}. Instalando..."
        instalar_maven
    fi
fi

# ----------------------------------------------------------------------------
# 4. Compilar el proyecto
# ----------------------------------------------------------------------------
echo
echo "[PASO 3/5] Compilando el proyecto con Maven..."
cd "$CARPETA_PROYECTO"
mvn clean compile -q
echo "[OK] Compilacion exitosa."

# ----------------------------------------------------------------------------
# 5. Ejecutar servidor y abrir navegador
# ----------------------------------------------------------------------------
echo
echo "[PASO 4/5] Iniciando el servidor en http://localhost:${PUERTO} ..."
echo "[INFO] El servidor se ejecutara en segundo plano."
echo

cd "$CARPETA_PROYECTO/servidor"
mvn spring-boot:run > /tmp/mercado-umss-server.log 2>&1 &
SERVER_PID=$!
echo "[INFO] Servidor iniciado (PID: $SERVER_PID). Logs en /tmp/mercado-umss-server.log"

# Esperar a que el servidor levante
echo "[ESPERA] Esperando a que el servidor inicie (15 segundos)..."
sleep 15

# Abrir navegador
if command -v xdg-open &>/dev/null; then
    xdg-open "http://localhost:${PUERTO}"
elif command -v open &>/dev/null; then
    open "http://localhost:${PUERto}"
else
    echo "[INFO] No se detecto xdg-open ni open. Abre manualmente: http://localhost:${PUERTO}"
fi

echo
echo "============================================================================="
echo " ¡LISTO!"
echo "============================================================================="
echo " Servidor:   http://localhost:${PUERTO}"
echo " Registro:   http://localhost:${PUERTO}/registro"
echo " Titulados:  http://localhost:${PUERTO}/titulados"
echo " Empleador:  http://localhost:${PUERTO}/empleadores"
echo " Panel:      http://localhost:${PUERTO}"
echo "============================================================================="
echo

# Mantener el servidor en primer plano (opcional: comentar para salir)
wait $SERVER_PID

###############################################################################
# SUBRUTINA: instalar_java
###############################################################################
instalar_java() {
    local url="https://github.com/adoptium/temurin21-binaries/releases/download/jdk-21.0.5%2B11/OpenJDK21U-jdk_x64_linux_hotspot_21.0.5_11.tar.gz"
    local tarball="/tmp/OpenJDK21U-jdk_x64_linux_hotspot.tar.gz"
    local dest="/opt/java-21-temurin"

    echo "[INFO] Descargando JDK 21 Temurin..."
    curl -fsSL "$url" -o "$tarball"

    echo "[INFO] Instalando JDK 21 en $dest (requiere sudo)..."
    sudo mkdir -p "$dest"
    sudo tar -xzf "$tarball" -C "$dest" --strip-components=1

    echo "[INFO] Agregando Java al PATH..."
    echo "export PATH=\$PATH:$dest/bin" | sudo tee /etc/profile.d/java-21-temurin.sh >/dev/null
    export PATH="$PATH:$dest/bin"

    echo "[OK] Java JDK 21 instalado."
}

###############################################################################
# SUBRUTINA: instalar_maven
###############################################################################
instalar_maven() {
    local url="https://archive.apache.org/dist/maven/maven-3/${MAVEN_VERSION}/binaries/apache-maven-${MAVEN_VERSION}-bin.tar.gz"
    local tarball="/tmp/apache-maven-${MAVEN_VERSION}-bin.tar.gz"
    local dest="/opt/maven-${MAVEN_VERSION}"

    echo "[INFO] Descargando Apache Maven ${MAVEN_VERSION}..."
    curl -fsSL "$url" -o "$tarball"

    echo "[INFO] Instalando Maven en $dest (requiere sudo)..."
    sudo mkdir -p "$dest"
    sudo tar -xzf "$tarball" -C "$dest" --strip-components=1

    echo "[INFO] Agregando Maven al PATH..."
    echo "export PATH=\$PATH:$dest/bin" | sudo tee /etc/profile.d/maven.sh >/dev/null
    export PATH="$PATH:$dest/bin"

    echo "[OK] Apache Maven ${MAVEN_VERSION} instalado."
}