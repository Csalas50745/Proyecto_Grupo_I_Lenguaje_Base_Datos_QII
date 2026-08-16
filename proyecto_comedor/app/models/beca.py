"""
Modelo de beca: envuelve las llamadas al paquete PKG_BECA.
"""
from .. import db


def listar():
    return db.call_proc_cursor("PKG_BECA.sp_listar", [])


def insertar(tipo_beca, descripcion, porcentaje, fecha_inicio, fecha_fin, id_estado=1):
    return db.call_proc_returning_id("PKG_BECA.sp_insertar", [
        tipo_beca, descripcion, porcentaje, fecha_inicio, fecha_fin or None, id_estado,
    ])


def asignar_a_estudiante(id_estudiante, id_beca, observaciones, id_estado=1):
    return db.call_proc_returning_id("PKG_BECA.sp_asignar_a_estudiante", [
        id_estudiante, id_beca, observaciones or "", id_estado,
    ])