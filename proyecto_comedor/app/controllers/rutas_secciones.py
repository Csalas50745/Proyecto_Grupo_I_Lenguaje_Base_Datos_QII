"""
Controlador del modulo de secciones (listar, nuevo).
"""
from flask import Blueprint, render_template, request, redirect, url_for, flash

from ..models import seccion

secciones_bp = Blueprint("secciones", __name__)


@secciones_bp.route("/secciones")
def listar():
    filas = seccion.listar()
    return render_template("secciones.html", secciones=filas)


@secciones_bp.route("/secciones/nuevo", methods=["GET", "POST"])
def nuevo():
    if request.method == "POST":
        try:
            seccion.insertar(
                request.form["nivel"], request.form["grupo"], int(request.form["anio"]),
            )
            flash("Seccion creada correctamente.", "success")
            return redirect(url_for("secciones.listar"))
        except Exception as e:
            flash(f"Error al crear: {e}", "danger")
    return render_template("seccion_form.html")