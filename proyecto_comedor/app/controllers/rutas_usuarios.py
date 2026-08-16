"""
Controlador del modulo de usuarios y roles (listar, nuevo, eliminar).
"""
from flask import Blueprint, render_template, request, redirect, url_for, flash

from ..models import usuario

usuarios_bp = Blueprint("usuarios", __name__)


@usuarios_bp.route("/usuarios")
def listar():
    filas = usuario.listar_usuarios()
    return render_template("usuarios.html", usuarios=filas)


@usuarios_bp.route("/usuarios/nuevo", methods=["GET", "POST"])
def nuevo():
    roles = usuario.listar_roles()
    if request.method == "POST":
        try:
            usuario.insertar(
                nombre_usuario=request.form["nombre_usuario"],
                correo=request.form["correo"],
                contrasena=request.form["contrasena"],
                id_rol=int(request.form["id_rol"]),
            )
            flash("Usuario creado correctamente.", "success")
            return redirect(url_for("usuarios.listar"))
        except Exception as e:
            flash(f"Error al crear: {e}", "danger")
    return render_template("usuario_form.html", roles=roles)


@usuarios_bp.route("/usuarios/<int:id_usuario>/eliminar", methods=["POST"])
def eliminar(id_usuario):
    try:
        usuario.eliminar(id_usuario)
        flash("Usuario eliminado.", "success")
    except Exception as e:
        flash(f"Error al eliminar: {e}", "danger")
    return redirect(url_for("usuarios.listar"))