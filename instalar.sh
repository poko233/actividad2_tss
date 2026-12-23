#!/usr/bin/env bash
set -euo pipefail

error() { echo "[ERROR] $*" >&2; exit 1; }

RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WEB="$RAIZ/web"
TOOLS="$RAIZ/tools/linux"
JAR="target/mercado-servidor-1.0.0.jar"
PUERTO=8080
URL="http://localhost:$PUERTO"

[ -f "$WEB/pom.xml" ] || error "No se encontro $WEB/pom.xml"
command -v curl >/dev/null || error "Falta curl (Ubuntu: sudo apt install curl)"
command -v tar >/dev/null || error "Falta tar"
if (exec 3<>/dev/tcp/127.0.0.1/$PUERTO) 2>/dev/null; then
  error "El puerto $PUERTO esta ocupado"
fi

case "$(uname -m)" in
  x86_64) ARCH=x64 ;;
  aarch64) ARCH=aarch64 ;;
  *) error "Arquitectura no soportada: $(uname -m)" ;;
esac

descargar() {  # url destino
  mkdir -p "$2"
  curl -fL "$1" -o "$2.tar.gz" || error "Fallo la descarga"
  tar -xzf "$2.tar.gz" -C "$2" --strip-components=1
  rm "$2.tar.gz"
}

echo "[PASO 1/4] Verificando JDK 21..."
if [ -x "$TOOLS/jdk21/bin/javac" ]; then
  JAVA_HOME="$TOOLS/jdk21"
elif command -v javac >/dev/null && javac -version 2>&1 | grep -Eq '^javac 21([.]|$)'; then
  JAVA_HOME="$(dirname "$(dirname "$(readlink -f "$(command -v javac)")")")"
else
  descargar "https://api.adoptium.net/v3/binary/latest/21/ga/linux/$ARCH/jdk/hotspot/normal/eclipse" "$TOOLS/jdk21"
  JAVA_HOME="$TOOLS/jdk21"
fi
export JAVA_HOME
export PATH="$JAVA_HOME/bin:$PATH"

echo "[PASO 2/4] Verificando Maven 3.9.9..."
MVN="$TOOLS/maven/bin/mvn"
[ -x "$MVN" ] || descargar "https://archive.apache.org/dist/maven/maven-3/3.9.9/binaries/apache-maven-3.9.9-bin.tar.gz" "$TOOLS/maven"

echo "[PASO 3/4] Compilando..."
cd "$WEB"
"$MVN" clean install -DskipTests

echo "[PASO 4/4] Iniciando servidor..."
cd "$WEB/servidor"
java -jar "$JAR" &
PID=$!
trap 'kill $PID 2>/dev/null || true' EXIT
trap 'exit 130' INT TERM

for _ in $(seq 60); do
  kill -0 $PID 2>/dev/null || error "El servidor se detuvo"
  if curl -fs -o /dev/null --max-time 3 "$URL"; then
    echo "[OK] Servidor listo en $URL (Ctrl+C para detenerlo)"
    command -v xdg-open >/dev/null && xdg-open "$URL" >/dev/null 2>&1 || true
    wait $PID
    exit 0
  fi
  sleep 2
done
error "El servidor no respondio"