"""
Modelo de usuario y rol: envuelve las llamadas al paquete PKG_USUARIO_ROL.
"""
from .. import db


def listar_usuarios():
    return db.call_proc_cursor("PKG_USUARIO_ROL.sp_listar_usuarios", [])


def listar_roles():
    return db.call_proc_cursor("PKG_USUARIO_ROL.sp_listar_roles", [])


def insertar(nombre_usuario, correo, contrasena, id_rol, id_estado=1):
    return db.call_proc_returning_id("PKG_USUARIO_ROL.sp_usuario_insertar", [
        nombre_usuario, correo, contrasena, id_rol, id_estado,
    ])


def eliminar(id_usuario):
    db.call_proc("PKG_USUARIO_ROL.sp_usuario_eliminar", [id_usuario])