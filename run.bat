@echo off
title Sistema de Control de Acceso al Comedor - Grupo 4

REM ===================================================================
REM  Arranque automatico del proyecto  -  Grupo 4
REM
REM  Hace todo solo:
REM    1. Busca Python en la computadora
REM    2. Crea un entorno virtual aislado
REM    3. Instala las dependencias
REM    4. Conecta con Oracle Cloud y abre el navegador
REM
REM  No hay que instalar ni configurar nada a mano.
REM ===================================================================

cd /d "%~dp0proyecto_comedor"

echo.
echo ====================================================================
echo    PREPARANDO EL PROYECTO - GRUPO 4
echo ====================================================================
echo.

REM ---------- 1. Buscar Python ----------------------------------------
set "PY="
py -3 --version >nul 2>&1
if not errorlevel 1 set "PY=py -3"

if not defined PY (
    python --version >nul 2>&1
    if not errorlevel 1 set "PY=python"
)

if not defined PY goto NO_PYTHON

%PY% -c "import sys; sys.exit(0 if sys.version_info >= (3,9) else 1)" >nul 2>&1
if errorlevel 1 goto VERSION_VIEJA

echo   [1/3] Python encontrado.

REM ---------- 2. Entorno virtual --------------------------------------
set "VENV_PY=.venv\Scripts\python.exe"

if not exist "%VENV_PY%" (
    echo   [2/3] Creando entorno virtual, solo la primera vez...
    %PY% -m venv .venv
    if errorlevel 1 goto ERROR_VENV
) else (
    echo   [2/3] Entorno virtual listo.
)

REM ---------- 3. Dependencias -----------------------------------------
"%VENV_PY%" -c "import flask, oracledb, dotenv" >nul 2>&1
if not errorlevel 1 goto EJECUTAR

echo   [3/3] Instalando dependencias, puede tardar 1 o 2 minutos...
echo.
"%VENV_PY%" -m pip install --upgrade pip --quiet --disable-pip-version-check
"%VENV_PY%" -m pip install -r app\requirements.txt --disable-pip-version-check
if errorlevel 1 goto ERROR_PIP

echo.
echo   Dependencias instaladas correctamente.

:EJECUTAR
"%VENV_PY%" iniciar.py
goto FIN


REM ===================================================================
REM  Mensajes de error
REM ===================================================================
:NO_PYTHON
echo.
echo ====================================================================
echo    FALTA INSTALAR PYTHON
echo ====================================================================
echo.
echo   Este proyecto necesita Python y no se encontro en esta computadora.
echo.
echo   COMO INSTALARLO:
echo     1. Entra a:  https://www.python.org/downloads/
echo     2. Descarga la version mas reciente para Windows
echo     3. IMPORTANTE: en la primera pantalla del instalador,
echo        marca la casilla  "Add python.exe to PATH"
echo     4. Termina la instalacion y vuelve a abrir este run.bat
echo.
goto PAUSA

:VERSION_VIEJA
echo.
echo ====================================================================
echo    LA VERSION DE PYTHON ES MUY ANTIGUA
echo ====================================================================
echo.
echo   Se necesita Python 3.9 o superior. La version instalada es:
%PY% --version
echo.
echo   Descarga una version nueva desde https://www.python.org/downloads/
echo   y recuerda marcar "Add python.exe to PATH" al instalarla.
echo.
goto PAUSA

:ERROR_VENV
echo.
echo   ERROR: no se pudo crear el entorno virtual.
echo.
echo   Posibles causas:
echo     - El antivirus bloqueo la creacion de la carpeta .venv
echo     - La carpeta del proyecto esta en OneDrive y no ha sincronizado
echo.
echo   Prueba mover el proyecto a una carpeta simple como C:\proyecto
echo   y volver a ejecutar run.bat
echo.
goto PAUSA

:ERROR_PIP
echo.
echo   ERROR: no se pudieron instalar las dependencias.
echo.
echo   Revisa el detalle del error que aparece arriba. Las causas comunes son:
echo     - Sin internet, o la red de la universidad bloquea la descarga
echo     - El antivirus bloqueo la escritura en la carpeta .venv
echo.
echo   Si el error menciona el archivo requirements.txt, avisale al grupo:
echo   el archivo debe estar guardado en codificacion UTF-8.
echo.
echo   Solucion rapida que funciona casi siempre:
echo     borra la carpeta  proyecto_comedor\.venv  y ejecuta run.bat de nuevo
echo.
goto PAUSA

:PAUSA
pause

:FIN
