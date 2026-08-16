"""
Controlador del modulo de estudiantes (listar, buscar, nuevo, eliminar).
"""
from flask import Blueprint, render_template, request, redirect, url_for, flash

from ..models import estudiante, seccion

estudiantes_bp = Blueprint("estudiantes", __name__)


@estudiantes_bp.route("/estudiantes")
def listar():
    buscar = request.args.get("q", "").strip()
    if buscar:
        filas = estudiante.buscar(buscar)
    else:
        filas = estudiante.listar()
    return render_template("estudiantes.html", estudiantes=filas, buscar=buscar)


@estudiantes_bp.route("/estudiantes/nuevo", methods=["GET", "POST"])
def nuevo():
    secciones = seccion.listar()
    if request.method == "POST":
        try:
            estudiante.insertar(
                carnet=request.form["carnet"],
                nombre=request.form["nombre"],
                apellido1=request.form["apellido1"],
                apellido2=request.form["apellido2"],
                fecha_nac=request.form["fecha_nac"],
                direccion=request.form["direccion"],
                telefono=request.form["telefono"],
                id_seccion=int(request.form["id_seccion"]),
            )
            flash("Estudiante registrado correctamente.", "success")
            return redirect(url_for("estudiantes.listar"))
        except Exception as e:
            flash(f"Error al registrar: {e}", "danger")
    return render_template("estudiante_form.html", secciones=secciones, estudiante=None)


@estudiantes_bp.route("/estudiantes/<int:id_estudiante>/eliminar", methods=["POST"])
def eliminar(id_estudiante):
    try:
        estudiante.eliminar(id_estudiante)
        flash("Estudiante eliminado.", "success")
    except Exception as e:
        flash(f"Error al eliminar: {e}", "danger")
    return redirect(url_for("estudiantes.listar"))