"""
Modelo de estudiante: envuelve las llamadas al paquete PKG_ESTUDIANTE.
"""
from .. import db


def listar():
    return db.call_proc_cursor("PKG_ESTUDIANTE.sp_listar", [])


def buscar(texto):
    return db.call_proc_cursor("PKG_ESTUDIANTE.sp_buscar", [texto])


def insertar(carnet, nombre, apellido1, apellido2, fecha_nac, direccion, telefono, id_seccion, id_estado=1):
    return db.call_proc_returning_id("PKG_ESTUDIANTE.sp_insertar", [
        carnet, nombre, apellido1, apellido2 or None,
        fecha_nac or None, direccion, telefono, id_seccion, id_estado,
    ])


def eliminar(id_estudiante):
    db.call_proc("PKG_ESTUDIANTE.sp_eliminar", [id_estudiante])