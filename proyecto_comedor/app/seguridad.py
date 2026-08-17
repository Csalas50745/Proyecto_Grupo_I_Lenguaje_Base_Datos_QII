"""
Politica de acceso de la aplicacion.

Aca vive, en un solo lugar, la respuesta a "quien puede ver que". El guardian
del servidor (app/__init__.py) y las plantillas consultan estas mismas
funciones, de modo que no puedan contradecirse: si una plantilla esconde un
boton, es porque el guardian tambien bloquea esa ruta, y al reves.

Hay dos modos de entrada:

  "cuenta"    -> la persona inicio sesion con su usuario y contrasena de la
                 tabla USUARIO. Acceso total (Administrador y Operador son
                 equivalentes por ahora).
  "visitante" -> entro sin credenciales, solo para mostrar el sistema. Solo
                 lectura y sin datos personales de los estudiantes.
"""
from flask import session

# Rutas que se pueden abrir sin ninguna sesion: la propia pantalla de ingreso,
# la entrada de visitante, la salida y los archivos estaticos (CSS, imagenes).
ENDPOINTS_PUBLICOS = frozenset({
    "general.login",
    "general.entrar_visitante",
    "general.logout",
    "static",
})

# Lo unico que puede ver quien entra como visitante.
#
# Deliberadamente NO incluye estudiantes.listar (expone direccion, telefono y
# fecha de nacimiento de menores de edad) ni usuarios.listar (expone las
# cuentas del sistema). "acceso.por_dia" si entra: muestra carne y nombre, que
# es lo que se necesita para explicar como funciona el comedor.
ENDPOINTS_VISITANTE = frozenset({
    "general.index",
    "secciones.listar",
    "becas.listar",
    "acceso.por_dia",
})


def modo_actual():
    """"cuenta", "visitante", o None si no hay sesion."""
    return session.get("modo")


def hay_sesion():
    return modo_actual() in ("cuenta", "visitante")


def es_visitante():
    return modo_actual() == "visitante"


def tiene_cuenta():
    return modo_actual() == "cuenta"


def puede_editar():
    """Solo quien entro con cuenta puede crear, asignar, registrar o eliminar."""
    return tiene_cuenta()


def usuario_actual():
    """Datos de la cuenta en sesion, o None si es visitante o no hay sesion."""
    if not tiene_cuenta():
        return None
    return {
        "id_usuario": session.get("id_usuario"),
        "nombre_usuario": session.get("nombre_usuario"),
        "id_rol": session.get("id_rol"),
        "nombre_rol": session.get("nombre_rol"),
    }


def id_usuario_actual():
    """Id de la cuenta en sesion. Es lo que se guarda como autor de un ingreso."""
    return session.get("id_usuario") if tiene_cuenta() else None


def visitante_puede(endpoint, metodo):
    """Un visitante solo puede LEER, y solo las pantallas de la lista blanca.

    Se exige el metodo GET ademas del endpoint permitido: asi un POST a una ruta
    permitida (por ejemplo el buscador) tampoco pasa, y no hay que confiar en
    que la plantilla haya escondido el formulario.
    """
    return endpoint in ENDPOINTS_VISITANTE and metodo in ("GET", "HEAD")


def iniciar_sesion_cuenta(fila_usuario):
    """Guarda en la sesion la identidad que devolvio PKG_USUARIO_ROL.sp_autenticar."""
    session.clear()
    session["modo"] = "cuenta"
    session["id_usuario"] = fila_usuario["id_usuario"]
    session["nombre_usuario"] = fila_usuario["nombre_usuario"]
    session["id_rol"] = fila_usuario["id_rol"]
    session["nombre_rol"] = fila_usuario["nombre_rol"]


def iniciar_sesion_visitante():
    session.clear()
    session["modo"] = "visitante"


def cerrar_sesion():
    session.clear()
