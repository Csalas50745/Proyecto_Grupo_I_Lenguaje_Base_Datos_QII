"""
Controlador del modulo de becas (listar, nueva, asignar).
"""
from flask import Blueprint, render_template, request, redirect, url_for, flash

from ..models import beca, estudiante

becas_bp = Blueprint("becas", __name__)


@becas_bp.route("/becas")
def listar():
    filas = beca.listar()
    return render_template("becas.html", becas=filas)


@becas_bp.route("/becas/nueva", methods=["GET", "POST"])
def nueva():
    if request.method == "POST":
        try:
            beca.insertar(
                tipo_beca=request.form["tipo_beca"],
                descripcion=request.form["descripcion"],
                porcentaje=float(request.form["porcentaje"]),
                fecha_inicio=request.form["fecha_inicio"],
                fecha_fin=request.form["fecha_fin"],
            )
            flash("Beca creada correctamente.", "success")
            return redirect(url_for("becas.listar"))
        except Exception as e:
            flash(f"Error al crear: {e}", "danger")
    return render_template("beca_form.html")


@becas_bp.route("/becas/asignar", methods=["GET", "POST"])
def asignar():
    estudiantes = estudiante.listar()
    becas = beca.listar()
    if request.method == "POST":
        try:
            beca.asignar_a_estudiante(
                id_estudiante=int(request.form["id_estudiante"]),
                id_beca=int(request.form["id_beca"]),
                observaciones=request.form.get("observaciones", ""),
            )
            flash("Beca asignada correctamente.", "success")
            return redirect(url_for("becas.listar"))
        except Exception as e:
            flash(f"Error al asignar: {e}", "danger")
    return render_template("beca_asignar.html", estudiantes=estudiantes, becas=becas)