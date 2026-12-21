@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

:: ============================================================================
::  INSTALADOR Y EJECUTOR - MERCADO UMSS (TallerSS - Ingeniería en Sistemas)
:: ============================================================================
:: Requisitos: JDK 21 (Temurin), Maven 3.9.9, conexión a Internet.
:: Este script verifica/instala Java y Maven, compila el proyecto, ejecuta
:: el servidor Spring Boot y abre el navegador en http://localhost:8080.
:: ============================================================================

set "CARPETA_PROYECTO=%~dp0web"
set "JAVA_VERSION=21"
set "MAVEN_VERSION=3.9.9"
set "PUERTO=8080"

echo ============================================================================
echo  INSTALADOR Y EJECUTOR - MERCADO UMSS
echo ============================================================================
echo.

:: ----------------------------------------------------------------------------
:: 1. Detectar carpeta del proyecto
:: ----------------------------------------------------------------------------
if not exist "%CARPETA_PROYECTO%\pom.xml" (
    echo [ERROR] No se encontro el archivo pom.xml en %CARPETA_PROYECTO%
    echo         Ejecuta este script desde la raiz del repositorio clonado.
    pause
    exit /b 1
)
echo [OK] Proyecto localizado en: %CARPETA_PROYECTO%

:: ----------------------------------------------------------------------------
:: 2. Verificar/instalar Java JDK 21 (Temurin / Adoptium)
:: ----------------------------------------------------------------------------
echo.
echo [PASO 1/5] Verificando Java JDK %JAVA_VERSION%...

where java >nul 2>&1
if errorlevel 1 (
    echo [INFO] Java no encontrado en PATH.
    call :instalar_java
) else (
    for /f "tokens=*" %%a in ('java -version 2^>^&1 ^| findstr /i "version"') do set "LINEA_JAVA=%%a"
    echo !LINEA_JAVA!
    echo !LINEA_JAVA! | findstr /c:"%JAVA_VERSION%." >nul 2>&1
    if errorlevel 1 (
        echo [INFO] Java encontrado pero no es version %JAVA_VERSION%.
        call :instalar_java
    ) else (
        echo [OK] Java JDK %JAVA_VERSION% disponible.
    )
)

:: ----------------------------------------------------------------------------
:: 3. Verificar/instalar Maven
:: ----------------------------------------------------------------------------
echo.
echo [PASO 2/5] Verificando Apache Maven %MAVEN_VERSION%...

where mvn >nul 2>&1
if errorlevel 1 (
    echo [INFO] Maven no encontrado en PATH.
    call :instalar_maven
) else (
    for /f "tokens=*" %%a in ('mvn -version 2^>^&1 ^| findstr /i "Apache Maven"') do set "LINEA_MAVEN=%%a"
    echo !LINEA_MAVEN!
    echo !LINEA_MAVEN! | findstr /c:"%MAVEN_VERSION%" >nul 2>&1
    if errorlevel 1 (
        echo [INFO] Maven encontrado pero no es version %MAVEN_VERSION%.
        call :instalar_maven
    ) else (
        echo [OK] Apache Maven %MAVEN_VERSION% disponible.
    )
)

:: ----------------------------------------------------------------------------
:: 4. Compilar el proyecto
:: ----------------------------------------------------------------------------
echo.
echo [PASO 3/5] Compilando el proyecto con Maven...
cd /d "%CARPETA_PROYECTO%"
call mvn clean compile -q
if errorlevel 1 (
    echo [ERROR] Fallo la compilacion. Revisa los mensajes arriba.
    pause
    exit /b 1
)
echo [OK] Compilacion exitosa.

:: ----------------------------------------------------------------------------
:: 5. Ejecutar servidor y abrir navegador
:: ----------------------------------------------------------------------------
echo.
echo [PASO 4/5] Iniciando el servidor en http://localhost:%PUERTO% ...
echo [INFO] El servidor se ejecutara en una ventana separada.
echo [INFO] Se abrira el navegador automaticamente.
echo.

:: Ejecutar Spring Boot en una consola separada para no bloquear este script
start "Servidor Mercado UMSS" cmd /k "cd /d ""%CARPETA_PROYECTO%\servidor"" && call mvn spring-boot:run"

:: Esperar a que el servidor levante (pugnarse unos segundos)
echo [ESPERA] Esperando a que el servidor inicie (15 segundos)...
timeout /t 15 /nobreak >nul

:: Abrir navegador
start "" "http://localhost:%PUERTO%"

echo.
echo ============================================================================
echo  ¡LISTO!
echo ============================================================================
echo  Servidor:   http://localhost:%PUERTO%
echo  Registro:   http://localhost:%PUERTO%/registro
echo  Titulados:  http://localhost:%PUERTO%/titulados
echo  Empleador:  http://localhost:%PUERTO%/empleadores
echo  Panel:      http://localhost:%PUERTO%
echo ============================================================================
echo.
pause
goto :eof

:: ============================================================================
::  SUBRUTINA: instalar_java
:: ============================================================================
:instalar_java
set "URL_JAWINST=https://github.com/adoptium/temurin21-binaries/releases/download/jdk-21.0.5%2B11/OpenJDK21U-jdk_x64_windows_hotspot_21.0.5_11.msi"
set "INST_JAVA=%TEMP%\OpenJDK21U-jdk_x64_windows_hotspot.msi"

echo [INFO] Descargando JDK 21 Temurin (esto puede tardar unos minutos)...
powershell -Command "Invoke-WebRequest -Uri '%URL_JAWINST%' -OutFile '%INST_JAVA%'"
if errorlevel 1 (
    echo [ERROR] No se pudo descargar Java. Verifica tu conexion a Internet.
    exit /b 1
)

echo [INFO] Instalando Java JDK 21 (requiere permisos de administrador)...
msiexec /i "%INST_JAVA%" /quiet /norestart
if errorlevel 1 (
    echo [ERROR] Fallo la instalacion de Java.
    exit /b 1
)

echo [INFO] Java instalado. Agregando al PATH del sesion actual...
setx PATH "%PATH%;C:\Program Files\Eclipse Temurin\JDK-21.0.5.11-Hotspot\bin" /m >nul 2>&1
set PATH=%PATH%;C:\Program Files\Eclipse Temurin\JDK-21.0.5.11-Hotspot\bin
echo [OK] Java JDK 21 instalado.
goto :eof

:: ============================================================================
::  SUBRUTINA: instalar_maven
:: ============================================================================
:instalar_maven
set "URL_MAVEN=https://archive.apache.org/dist/maven/maven-3/%MAVEN_VERSION%/binaries/apache-maven-%MAVEN_VERSION%-bin.zip"
set "ZIP_MAVEN=%TEMP%\apache-maven-%MAVEN_VERSION%-bin.zip"
set "DIR_MAVEN=C:\apache-maven-%MAVEN_VERSION%"

echo [INFO] Descargando Apache Maven %MAVEN_VERSION%...
powershell -Command "Invoke-WebRequest -Uri '%URL_MAVEN%' -OutFile '%ZIP_MAVEN%'"
if errorlevel 1 (
    echo [ERROR] No se pudo descargar Maven. Verifica tu conexion a Internet.
    exit /b 1
)

echo [INFO] Extrayendo Maven a %DIR_MAVEN%...
powershell -Command "Expand-Archive -Path '%ZIP_MAVEN%' -DestinationPath 'C:\' -Force"
if errorlevel 1 (
    echo [ERROR] Fallo la extraccion de Maven.
    exit /b 1
)

echo [INFO] Agregando Maven al PATH del sesion actual...
setx PATH "%PATH%;%DIR_MAVEN%\bin" /m >nul 2>&1
set PATH=%PATH%;%DIR_MAVEN%\bin
echo [OK] Apache Maven %MAVEN_VERSION% instalado.
goto :eof