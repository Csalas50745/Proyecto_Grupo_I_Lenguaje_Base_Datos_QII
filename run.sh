#!/usr/bin/env bash
# ===================================================================
#  Arranque automatico del proyecto  -  Grupo 4  (Mac / Linux)
#
#  Uso:   ./run.sh
#  Si da "Permission denied":   chmod +x run.sh
# ===================================================================
set -u

cd "$(dirname "$0")/proyecto_comedor" || exit 1

echo
echo "===================================================================="
echo "   PREPARANDO EL PROYECTO - GRUPO 4"
echo "===================================================================="
echo

# ---------- 1. Buscar Python ----------------------------------------
PY=""
for cmd in python3 python; do
    if command -v "$cmd" >/dev/null 2>&1; then
        if "$cmd" -c 'import sys; sys.exit(0 if sys.version_info >= (3,9) else 1)' 2>/dev/null; then
            PY="$cmd"
            break
        fi
    fi
done

if [ -z "$PY" ]; then
    echo "   FALTA PYTHON 3.9 O SUPERIOR"
    echo
    echo "   En Mac:    brew install python3"
    echo "              o descargalo de https://www.python.org/downloads/"
    echo "   En Ubuntu: sudo apt install python3 python3-venv"
    echo
    read -r -p "   Presiona ENTER para cerrar..."
    exit 1
fi

echo "   [1/3] Python encontrado: $($PY --version)"

# ---------- 2. Entorno virtual --------------------------------------
VENV_PY=".venv/bin/python"

if [ ! -x "$VENV_PY" ]; then
    echo "   [2/3] Creando entorno virtual, solo la primera vez..."
    if ! "$PY" -m venv .venv; then
        echo
        echo "   ERROR: no se pudo crear el entorno virtual."
        echo "   En Ubuntu/Debian puede faltar el paquete:"
        echo "       sudo apt install python3-venv"
        echo
        read -r -p "   Presiona ENTER para cerrar..."
        exit 1
    fi
else
    echo "   [2/3] Entorno virtual listo."
fi

# ---------- 3. Dependencias -----------------------------------------
if ! "$VENV_PY" -c "import flask, oracledb, dotenv" >/dev/null 2>&1; then
    echo "   [3/3] Instalando dependencias, puede tardar 1 o 2 minutos..."
    echo
    "$VENV_PY" -m pip install --upgrade pip --quiet --disable-pip-version-check
    if ! "$VENV_PY" -m pip install -r app/requirements.txt --disable-pip-version-check; then
        echo
        echo "   ERROR: no se pudieron instalar las dependencias."
        echo "   Revisa la conexion a internet y vuelve a ejecutar ./run.sh"
        echo
        read -r -p "   Presiona ENTER para cerrar..."
        exit 1
    fi
    echo
    echo "   Dependencias instaladas correctamente."
fi

exec "$VENV_PY" iniciar.py
