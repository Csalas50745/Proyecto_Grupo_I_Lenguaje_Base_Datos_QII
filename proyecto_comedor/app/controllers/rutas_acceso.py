"""
Controlador del modulo de acceso al comedor (buscar, registrar, por dia).
"""
from datetime import date, datetime

from flask import Blueprint, render_template, request, redirect, url_for, flash

from ..models import acceso, estudiante

acceso_bp = Blueprint("acceso", __name__)


@acceso_bp.route("/acceso", methods=["GET", "POST"])
def control():
    resultado = None
    if request.method == "POST":
        texto = request.form.get("busqueda", "").strip()
        if texto:
            resultado = estudiante.buscar(texto)
    return render_template("acceso.html", resultado=resultado)


@acceso_bp.route("/acceso/registrar/<int:id_estudiante>", methods=["POST"])
def registrar(id_estudiante):
    id_usuario_sesion = 1  # TODO: reemplazar por el usuario autenticado en sesion
    try:
        acceso.registrar(
            id_estudiante, id_usuario_sesion, "Ingreso registrado desde interfaz web",
        )
        flash("Acceso registrado correctamente.", "success")
    except Exception as e:
        flash(f"No se pudo registrar el acceso: {e}", "danger")
    return redirect(url_for("acceso.control"))


@acceso_bp.route("/acceso/dia")
def por_dia():
    # El procedimiento espera un DATE, no texto. Se envia un objeto date,
    # que python-oracledb enlaza como DATE (evita el error ORA-01861).
    fecha_txt = request.args.get("fecha", "").strip() or date.today().isoformat()
    try:
        fecha_obj = datetime.strptime(fecha_txt, "%Y-%m-%d").date()
    except ValueError:
        fecha_obj = date.today()
        fecha_txt = fecha_obj.isoformat()
        flash("La fecha indicada no es valida; se muestran los ingresos de hoy.", "warning")

    filas = acceso.listar_por_fecha(fecha_obj)
    return render_template("acceso_dia.html", accesos=filas, fecha=fecha_txt)