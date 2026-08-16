"""
Modelo de acceso al comedor: envuelve las llamadas al paquete PKG_ACCESO.
"""
from .. import db


def registrar(id_estudiante, id_usuario, observaciones):
    return db.call_proc_returning_id("PKG_ACCESO.sp_registrar", [
        id_estudiante, id_usuario, observaciones,
    ])


def listar_por_fecha(fecha):
    return db.call_proc_cursor("PKG_ACCESO.sp_listar_por_fecha", [fecha])