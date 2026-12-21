@echo off
setlocal

set "CARPETA_WEB=%~dp0web"
set "CARPETA_SERVIDOR=%CARPETA_WEB%\servidor"
set "JAR=target\mercado-servidor-1.0.0.jar"
set "PUERTO=8080"
set "URL=http://localhost:%PUERTO%"

if not exist "%CARPETA_WEB%\pom.xml" goto :sin_pom

netstat -ano | findstr /r /c:":%PUERTO% .*LISTENING" >nul && goto :puerto_ocupado

echo [PASO 1/4] Verificando Java JDK 21...
java -version || goto :sin_java

echo [PASO 2/4] Verificando Maven...
call mvn -version || goto :sin_maven

echo [PASO 3/4] Compilando (puede tardar varios minutos)...
cd /d "%CARPETA_WEB%"
call mvn clean install -DskipTests || goto :error_compilar

if not exist "%CARPETA_SERVIDOR%\%JAR%" goto :sin_jar

echo [PASO 4/4] Iniciando servidor en %URL% ...
start "Servidor Mercado UMSS" /d "%CARPETA_SERVIDOR%" cmd /k java -jar %JAR%

set INTENTOS=0
:espera
set /a INTENTOS+=1
if %INTENTOS% GTR 60 goto :no_responde
timeout /t 2 /nobreak >nul
powershell -NoProfile -Command "try { $r = Invoke-WebRequest -UseBasicParsing -Uri '%URL%' -TimeoutSec 3; if ($r.StatusCode -eq 200) { exit 0 } } catch {}; exit 1" >nul 2>&1
if errorlevel 1 goto :espera

echo [OK] Servidor listo.
start "" "%URL%"
echo Panel:      %URL%
echo Registro:   %URL%/registro
echo Titulados:  %URL%/titulados
echo Empleador:  %URL%/empleadores
pause
exit /b 0

:sin_pom
echo [ERROR] No se encontro pom.xml en %CARPETA_WEB%
goto :fin_error
:puerto_ocupado
echo [ERROR] El puerto %PUERTO% esta ocupado. Cierre el servidor anterior.
goto :fin_error
:sin_java
echo [ERROR] Java no encontrado. Instale JDK 21 de Temurin.
goto :fin_error
:sin_maven
echo [ERROR] Maven no encontrado. Instale Apache Maven 3.9.9.
goto :fin_error
:error_compilar
echo [ERROR] Fallo la compilacion.
goto :fin_error
:sin_jar
echo [ERROR] No se genero %JAR%
goto :fin_error
:no_responde
echo [ERROR] El servidor no respondio. Revise la ventana del servidor.
:fin_error
pause
exit /b 1