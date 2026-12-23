@echo off
setlocal

set "RAIZ=%~dp0"
set "CARPETA_WEB=%RAIZ%web"
set "CARPETA_SERVIDOR=%CARPETA_WEB%\servidor"
set "TOOLS=%RAIZ%tools"
set "JAR=target\mercado-servidor-1.0.0.jar"
set "PUERTO=8080"
set "URL=http://localhost:%PUERTO%"
set "URL_JDK=https://api.adoptium.net/v3/binary/latest/21/ga/windows/x64/jdk/hotspot/normal/eclipse"
set "URL_MVN=https://archive.apache.org/dist/maven/maven-3/3.9.9/binaries/apache-maven-3.9.9-bin.zip"

if not exist "%CARPETA_WEB%\pom.xml" goto :sin_pom
netstat -ano | findstr /r /c:":%PUERTO% .*LISTENING" >nul && goto :puerto_ocupado

echo [PASO 1/4] Verificando Java JDK 21...
if exist "%TOOLS%\jdk21\bin\javac.exe" goto :java_local
set "JAVA_HOME="
for /f "tokens=1,* delims== " %%a in ('java -XshowSettings:properties -version 2^>^&1 ^| findstr /c:"java.home"') do set "JAVA_HOME=%%b"
if not defined JAVA_HOME goto :instalar_java
"%JAVA_HOME%\bin\javac.exe" -version 2>&1 | findstr /b /c:"javac 21" >nul && goto :java_listo

:instalar_java
echo Descargando JDK 21...
if not exist "%TOOLS%\jdk21" mkdir "%TOOLS%\jdk21"
curl.exe -fL -o "%TOOLS%\jdk.zip" "%URL_JDK%" || goto :error_descarga
tar.exe -xf "%TOOLS%\jdk.zip" -C "%TOOLS%\jdk21" --strip-components=1 || goto :error_descarga
del "%TOOLS%\jdk.zip"

:java_local
set "JAVA_HOME=%TOOLS%\jdk21"

:java_listo
set "PATH=%JAVA_HOME%\bin;%PATH%"
echo [OK] Java en %JAVA_HOME%

echo [PASO 2/4] Verificando Maven...
set "MVN=%TOOLS%\maven\bin\mvn.cmd"
if exist "%MVN%" goto :maven_listo

echo Descargando Maven 3.9.9...
if not exist "%TOOLS%\maven" mkdir "%TOOLS%\maven"
curl.exe -fL -o "%TOOLS%\maven.zip" "%URL_MVN%" || goto :error_descarga
tar.exe -xf "%TOOLS%\maven.zip" -C "%TOOLS%\maven" --strip-components=1 || goto :error_descarga
del "%TOOLS%\maven.zip"
set "MVN=%TOOLS%\maven\bin\mvn.cmd"

:maven_listo
echo [OK] Maven listo.

echo [PASO 3/4] Compilando (puede tardar varios minutos)...
cd /d "%CARPETA_WEB%"
call "%MVN%" clean install -DskipTests || goto :error_compilar
if not exist "%CARPETA_SERVIDOR%\%JAR%" goto :error_compilar

echo [PASO 4/4] Iniciando servidor en %URL% ...
start "Servidor Mercado UMSS" /d "%CARPETA_SERVIDOR%" cmd /k ""%JAVA_HOME%\bin\java.exe" -jar %JAR%"

set INTENTOS=0
:espera
set /a INTENTOS+=1
if %INTENTOS% GTR 60 goto :no_responde
timeout /t 2 /nobreak >nul
powershell -NoProfile -Command "try { $r = Invoke-WebRequest -UseBasicParsing -Uri '%URL%' -TimeoutSec 3; if ($r.StatusCode -eq 200) { exit 0 } } catch {}; exit 1" >nul 2>&1
if errorlevel 1 goto :espera

echo [OK] Servidor listo en %URL%
start "" "%URL%"
pause
exit /b 0

:sin_pom
echo [ERROR] No se encontro pom.xml en %CARPETA_WEB%
goto :fin_error
:puerto_ocupado
echo [ERROR] El puerto %PUERTO% esta ocupado. Cierre el servidor anterior.
goto :fin_error
:error_descarga
echo [ERROR] Fallo la descarga o extraccion. Revise su conexion a Internet.
goto :fin_error
:error_compilar
echo [ERROR] Fallo la compilacion.
goto :fin_error
:no_responde
echo [ERROR] El servidor no respondio. Revise la ventana del servidor.
:fin_error
pause
exit /b 1