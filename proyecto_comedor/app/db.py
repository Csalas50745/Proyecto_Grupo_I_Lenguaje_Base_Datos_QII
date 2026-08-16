"""
Modulo de conexion a Oracle.

Usa python-oracledb en modo thin (no requiere instalar Oracle Instant Client).

Toda la aplicacion llama UNICAMENTE procedimientos almacenados
(cursor.callproc / cursor.var), nunca ejecuta SELECT/INSERT/UPDATE/DELETE
directo sobre las tablas.

Portabilidad entre computadoras
-------------------------------
Ni la ruta del wallet ni el archivo .env dependen de la carpeta desde la que
se ejecute el programa ni del usuario de Windows: todo se resuelve a partir
de la ubicacion de este archivo. Asi el proyecto corre igual en cualquier
maquina despues de clonar el repositorio.
"""
import os
from contextlib import contextmanager
from pathlib import Path

import oracledb
from dotenv import load_dotenv

# ---------------------------------------------------------------------------
# Rutas base: siempre relativas a este archivo, nunca a la carpeta actual
# ---------------------------------------------------------------------------
APP_DIR = Path(__file__).resolve().parent          # .../proyecto_comedor/app
BASE_DIR = APP_DIR.parent                          # .../proyecto_comedor

# Carga el .env del proyecto con ruta explicita.
load_dotenv(BASE_DIR / ".env")

DB_USER = os.environ.get("DB_USER", "comedor_app")
DB_PASSWORD = os.environ.get("DB_PASSWORD", "")
DB_DSN = os.environ.get("DB_DSN", "iiq2026_low")

# El wallet vive dentro del repositorio. La variable WALLET_DIR del .env es
# opcional y solo sirve para apuntar a otra ubicacion si alguien lo necesita.
_wallet_env = os.environ.get("WALLET_DIR", "").strip().strip('"')
WALLET_DIR = str(Path(_wallet_env).expanduser()) if _wallet_env else str(BASE_DIR / "wallet")

# Si el wallet no tiene contrasena, debe enviarse None (no cadena vacia).
WALLET_PASSWORD = os.environ.get("WALLET_PASSWORD", "").strip() or None


class ErrorDeConfiguracion(Exception):
    """Problema de configuracion local, con un mensaje entendible."""


def revisar_configuracion():
    """
    Verifica que este todo lo necesario antes de intentar conectar.
    Devuelve una lista de problemas encontrados (vacia si todo esta bien).
    """
    problemas = []

    carpeta = Path(WALLET_DIR)
    if not carpeta.is_dir():
        problemas.append(
            f"No se encontro la carpeta del wallet en:\n    {carpeta}\n"
            "    Deberia venir incluida al clonar el repositorio."
        )
    else:
        faltantes = [f for f in ("tnsnames.ora", "ewallet.pem") if not (carpeta / f).is_file()]
        if faltantes:
            problemas.append(
                f"Al wallet le faltan archivos: {', '.join(faltantes)}\n"
                f"    Carpeta revisada: {carpeta}"
            )

    if not DB_PASSWORD:
        problemas.append(
            "No hay contrasena de base de datos configurada (DB_PASSWORD).\n"
            f"    Revisa el archivo: {BASE_DIR / '.env'}"
        )

    return problemas


# ---------------------------------------------------------------------------
# Conexiones
# ---------------------------------------------------------------------------
# Se usa un pool para no abrir una conexion nueva en cada consulta: contra
# Oracle Cloud cada conexion TLS tarda cerca de un segundo, y varias paginas
# hacen mas de una llamada. Con el pool la aplicacion responde mucho mas rapido.
_pool = None
_pool_fallido = False


def _parametros_conexion():
    return dict(
        user=DB_USER,
        password=DB_PASSWORD,
        dsn=DB_DSN,
        config_dir=WALLET_DIR,
        wallet_location=WALLET_DIR,
        wallet_password=WALLET_PASSWORD,
    )


def _obtener_pool():
    """Crea el pool la primera vez que se necesita."""
    global _pool, _pool_fallido
    if _pool is None and not _pool_fallido:
        try:
            _pool = oracledb.create_pool(min=1, max=4, increment=1, **_parametros_conexion())
        except Exception:
            # Si el pool no se puede crear, se sigue con conexiones sueltas.
            _pool_fallido = True
    return _pool


@contextmanager
def get_connection():
    """Entrega una conexion Oracle y la devuelve/cierra automaticamente."""
    problemas = revisar_configuracion()
    if problemas:
        raise ErrorDeConfiguracion("\n".join(problemas))

    pool = _obtener_pool()
    conn = pool.acquire() if pool is not None else oracledb.connect(**_parametros_conexion())
    try:
        yield conn
    finally:
        try:
            conn.close()  # con pool, close() lo devuelve al pool
        except Exception:
            pass


def probar_conexion():
    """
    Prueba la conexion y devuelve (True, mensaje) o (False, mensaje).
    La usa iniciar.py para avisar de los problemas antes de abrir la web.
    """
    problemas = revisar_configuracion()
    if problemas:
        return False, "\n".join(problemas)

    try:
        with get_connection() as conn:
            cur = conn.cursor()
            usuario, fecha = cur.execute(
                "select user, to_char(sysdate,'DD/MM/YYYY HH24:MI') from dual"
            ).fetchone()
        return True, f"Conectado como {usuario} ({DB_DSN}) - hora del servidor: {fecha}"
    except Exception as e:
        return False, _mensaje_amigable(e)


def _mensaje_amigable(e):
    """Traduce los errores tipicos de Oracle a algo accionable."""
    texto = str(e)
    codigo = getattr(getattr(e, "args", [None])[0], "full_code", "") or texto

    if "ORA-01017" in codigo:
        return ("Usuario o contrasena incorrectos.\n"
                f"    Revisa DB_USER y DB_PASSWORD en {BASE_DIR / '.env'}")
    if "DPY-6005" in codigo or "DPY-4011" in codigo:
        return ("No se pudo alcanzar la base de datos.\n"
                "    Suele ser falta de internet, o una red (universidad/oficina) que\n"
                "    bloquea el puerto 1522. Prueba con otra red o con datos del celular.")
    if "DPY-4027" in codigo or "cannot be found" in texto.lower():
        return (f"El servicio '{DB_DSN}' no aparece en el tnsnames.ora del wallet.\n"
                f"    Carpeta del wallet: {WALLET_DIR}")
    if "invalid password" in texto.lower() or "DPY-4028" in codigo:
        return ("La contrasena del wallet no es correcta.\n"
                f"    Revisa WALLET_PASSWORD en {BASE_DIR / '.env'}")
    if "ORA-28000" in codigo:
        return "La cuenta de base de datos esta bloqueada. Hay que desbloquearla desde Oracle Cloud."
    if "ORA-12514" in codigo or "ORA-12541" in codigo:
        return ("La base de datos no esta aceptando conexiones.\n"
                "    Si es Autonomous Database, revisa en Oracle Cloud que no este detenida (Stopped).")
    return texto.strip()


# ---------------------------------------------------------------------------
# Llamadas a procedimientos y funciones almacenadas
# ---------------------------------------------------------------------------
def call_proc_cursor(package_proc: str, params: list):
    """
    Ejecuta un procedimiento almacenado que retorna un REF CURSOR
    como ultimo parametro OUT y devuelve las filas como lista de dict.
    Ejemplo: call_proc_cursor("PKG_ESTUDIANTE.sp_listar", [])
    """
    with get_connection() as conn:
        cursor = conn.cursor()
        out_cursor = cursor.var(oracledb.CURSOR)
        cursor.callproc(package_proc, params + [out_cursor])
        result_cursor = out_cursor.getvalue()
        columns = [col[0].lower() for col in result_cursor.description]
        rows = [dict(zip(columns, row)) for row in result_cursor]
        return rows


def call_proc(package_proc: str, params: list):
    """Ejecuta un procedimiento almacenado sin cursor de salida (insert/update/delete)."""
    with get_connection() as conn:
        cursor = conn.cursor()
        cursor.callproc(package_proc, params)


def call_proc_returning_id(package_proc: str, params: list):
    """Ejecuta un procedimiento que retorna un id (p_id OUT NUMBER) como ultimo parametro."""
    with get_connection() as conn:
        cursor = conn.cursor()
        out_id = cursor.var(int)
        cursor.callproc(package_proc, params + [out_id])
        return out_id.getvalue()


def call_function(function_name: str, params: list, return_type=int):
    """Ejecuta una funcion almacenada (FN_...) y retorna su valor."""
    with get_connection() as conn:
        cursor = conn.cursor()
        result = cursor.callfunc(function_name, return_type, params)
        return result
