"""
Modelo de seccion: envuelve las llamadas al paquete PKG_SECCION.
"""
from .. import db


def listar():
    return db.call_proc_cursor("PKG_SECCION.sp_listar", [])


def insertar(nivel, grupo, anio):
    return db.call_proc_returning_id("PKG_SECCION.sp_insertar", [nivel, grupo, anio])