"""
Modulo de conexion a Oracle.
Usa python-oracledb (modo thin, no requiere Oracle Instant Client).
Toda la aplicacion llama UNICAMENTE procedimientos almacenados
(cursor.callproc / cursor.var), nunca ejecuta SELECT/INSERT/UPDATE/DELETE
directo sobre las tablas.
"""
import os
import oracledb  
from contextlib import contextmanager


DB_USER = os.environ.get("DB_USER", "usuario_comedor")
DB_PASSWORD = os.environ.get("DB_PASSWORD", "clave_segura")
DB_DSN = os.environ.get("DB_DSN", "localhost:1521/XEPDB1")
WALLET_DIR = os.environ.get("WALLET_DIR")
WALLET_PASSWORD = os.environ.get("WALLET_PASSWORD")


@contextmanager
def get_connection():
    """Entrega una conexion Oracle y la cierra automaticamente."""
    conn = oracledb.connect(
        user=DB_USER,
        password=DB_PASSWORD,
        dsn=DB_DSN,
        config_dir=WALLET_DIR,
        wallet_location=WALLET_DIR,
        wallet_password=WALLET_PASSWORD,
    )
    try:
        yield conn
    finally:
        conn.close()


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
