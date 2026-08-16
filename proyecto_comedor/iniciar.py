"""
Lanzador del Sistema de Control de Acceso al Comedor.

Se encarga de:
  1. Revisar que el wallet y la configuracion esten completos.
  2. Probar la conexion con Oracle Cloud ANTES de abrir la pagina,
     para poder explicar el problema en espanol si algo falla.
  3. Buscar un puerto libre (por si el 5000 esta ocupado).
  4. Abrir el navegador automaticamente.
  5. Levantar la aplicacion web.

Normalmente no se ejecuta a mano: lo llaman run.bat (Windows) y run.sh (Mac/Linux).

Los mensajes se escriben sin tildes a proposito, para que se vean bien en la
consola de Windows sin importar la configuracion de idioma de cada maquina.
"""
import socket
import sys
import threading
import webbrowser
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent
sys.path.insert(0, str(BASE_DIR / "app"))

LINEA = "=" * 68


def encabezado():
    print()
    print(LINEA)
    print("   SISTEMA DE CONTROL DE ACCESO AL COMEDOR")
    print("   Proyecto Grupo 4 - Lenguaje de Base de Datos II")
    print(LINEA)
    print()


def puerto_libre(preferido=5000, intentos=20):
    """Devuelve el primer puerto disponible a partir del preferido."""
    for puerto in range(preferido, preferido + intentos):
        with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
            s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
            if s.connect_ex(("127.0.0.1", puerto)) != 0:
                return puerto
    return preferido


def salir_con_error(titulo, detalle):
    print()
    print(LINEA)
    print("   NO SE PUDO INICIAR")
    print(LINEA)
    print()
    print(f"  {titulo}")
    print()
    for linea in str(detalle).splitlines():
        print(f"    {linea}")
    print()
    print(LINEA)
    print()
    try:
        input("  Presiona ENTER para cerrar esta ventana...")
    except (EOFError, KeyboardInterrupt):
        pass
    sys.exit(1)


def main():
    encabezado()

    # --- 1. Cargar el modulo de base de datos -------------------------------
    print("  [1/3] Cargando configuracion...")
    try:
        import db
    except ModuleNotFoundError as e:
        salir_con_error(
            "Falta una libreria de Python.",
            f"{e}\n\nEjecuta run.bat (Windows) o ./run.sh (Mac/Linux),\n"
            "que instala las dependencias automaticamente.",
        )
        return

    # --- 2. Probar la conexion con Oracle -----------------------------------
    print("  [2/3] Conectando con Oracle Cloud (puede tardar unos segundos)...")
    ok, mensaje = db.probar_conexion()
    if not ok:
        salir_con_error("No se pudo conectar con la base de datos.", mensaje)
        return
    print(f"        OK - {mensaje}")

    # --- 3. Levantar la aplicacion web --------------------------------------
    print("  [3/3] Iniciando la aplicacion web...")
    try:
        from app import create_app
        aplicacion = create_app()
    except Exception as e:
        salir_con_error("No se pudo cargar la aplicacion web.", e)
        return

    puerto = puerto_libre(5000)
    url = f"http://127.0.0.1:{puerto}"

    print()
    print(LINEA)
    print("   LISTO. La aplicacion esta corriendo en:")
    print(f"       {url}")
    print()
    print("   Si el navegador no se abre solo, copia esa direccion.")
    print("   Para detener el programa: cierra esta ventana o presiona Ctrl+C")
    print(LINEA)
    print()

    threading.Timer(1.5, lambda: webbrowser.open(url)).start()

    try:
        # use_reloader=False evita que el proceso se reinicie y vuelva a
        # abrir el navegador una segunda vez.
        aplicacion.run(host="127.0.0.1", port=puerto, debug=False, use_reloader=False)
    except KeyboardInterrupt:
        print("\n  Programa detenido. Hasta luego.\n")


if __name__ == "__main__":
    main()
