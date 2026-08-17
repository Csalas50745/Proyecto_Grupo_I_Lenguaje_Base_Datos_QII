"""
Controlador de la pagina de inicio y del manejo de la sesion.
"""
from flask import (
    Blueprint,
    flash,
    redirect,
    render_template,
    request,
    url_for,
)

from .. import seguridad
from ..models import usuario

general_bp = Blueprint("general", __name__)


@general_bp.route("/")
def index():
    return render_template("index.html")


@general_bp.route("/ingresar", methods=["GET", "POST"])
def login():
    if seguridad.tiene_cuenta():
        return redirect(url_for("general.index"))

    if request.method == "POST":
        nombre_usuario = request.form.get("nombre_usuario", "").strip()
        contrasena = request.form.get("contrasena", "")

        if not nombre_usuario or not contrasena:
            flash("Escriba su usuario y su contraseña.", "warning")
            return render_template("login.html", nombre_usuario=nombre_usuario)

        try:
            cuenta = usuario.autenticar(nombre_usuario, contrasena)
        except Exception as e:
            flash(f"No se pudo verificar la cuenta: {e}", "danger")
            return render_template("login.html", nombre_usuario=nombre_usuario)

        if cuenta:
            seguridad.iniciar_sesion_cuenta(cuenta)
            flash(
                "Bienvenida o bienvenido, {}.".format(cuenta["nombre_usuario"]),
                "success",
            )
            return redirect(url_for("general.index"))

        # Un solo mensaje para usuario inexistente y contrasena errada: no se le
        # confirma a nadie que un nombre de usuario existe.
        flash("El usuario o la contraseña no son correctos.", "danger")
        return render_template("login.html", nombre_usuario=nombre_usuario)

    return render_template("login.html")


@general_bp.route("/visitante", methods=["POST"])
def entrar_visitante():
    seguridad.iniciar_sesion_visitante()
    flash(
        "Está viendo el sistema como visitante: solo consulta, "
        "sin datos personales de los estudiantes.",
        "info",
    )
    return redirect(url_for("general.index"))


@general_bp.route("/salir", methods=["POST"])
def logout():
    seguridad.cerrar_sesion()
    flash("Se cerró la sesión correctamente.", "success")
    return redirect(url_for("general.login"))
