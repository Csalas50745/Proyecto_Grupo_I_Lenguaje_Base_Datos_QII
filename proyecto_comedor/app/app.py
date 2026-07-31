"""
Sistema digital para control de acceso en colegios
Aplicacion web (Flask) - Avance 2

Toda la logica de negocio vive en la base de datos (paquetes PL/SQL).
Este archivo solo arma las rutas web y llama a db.call_proc* / call_function.
No hay ninguna sentencia SQL directa en este archivo.
"""
from dotenv import load_dotenv
load_dotenv()

from flask import Flask, render_template, request, redirect, url_for, flash  
import db

app = Flask(__name__)
app.secret_key = "cambiar-esta-clave-en-produccion"


# ------------------------------------------------------------------
# INICIO
# ------------------------------------------------------------------
@app.route("/")
def index():
    return render_template("index.html")


# ------------------------------------------------------------------
# ESTUDIANTES (HU-02, HU-04, HU-07)
# ------------------------------------------------------------------
@app.route("/estudiantes")
def estudiantes_listar():
    buscar = request.args.get("q", "").strip()
    if buscar:
        filas = db.call_proc_cursor("PKG_ESTUDIANTE.sp_buscar", [buscar])
    else:
        filas = db.call_proc_cursor("PKG_ESTUDIANTE.sp_listar", [])
    return render_template("estudiantes.html", estudiantes=filas, buscar=buscar)


@app.route("/estudiantes/nuevo", methods=["GET", "POST"])
def estudiantes_nuevo():
    secciones = db.call_proc_cursor("PKG_SECCION.sp_listar", [])
    if request.method == "POST":
        try:
            db.call_proc_returning_id("PKG_ESTUDIANTE.sp_insertar", [
                request.form["carnet"], request.form["nombre"],
                request.form["apellido1"], request.form["apellido2"] or None,
                request.form["fecha_nac"] or None, request.form["direccion"],
                request.form["telefono"], int(request.form["id_seccion"]), 1,
            ])
            flash("Estudiante registrado correctamente.", "success")
            return redirect(url_for("estudiantes_listar"))
        except Exception as e:
            flash(f"Error al registrar: {e}", "danger")
    return render_template("estudiante_form.html", secciones=secciones, estudiante=None)


@app.route("/estudiantes/<int:id_estudiante>/eliminar", methods=["POST"])
def estudiantes_eliminar(id_estudiante):
    try:
        db.call_proc("PKG_ESTUDIANTE.sp_eliminar", [id_estudiante])
        flash("Estudiante eliminado.", "success")
    except Exception as e:
        flash(f"Error al eliminar: {e}", "danger")
    return redirect(url_for("estudiantes_listar"))


# ------------------------------------------------------------------
# SECCIONES
# ------------------------------------------------------------------
@app.route("/secciones")
def secciones_listar():
    filas = db.call_proc_cursor("PKG_SECCION.sp_listar", [])
    return render_template("secciones.html", secciones=filas)


@app.route("/secciones/nuevo", methods=["GET", "POST"])
def secciones_nuevo():
    if request.method == "POST":
        try:
            db.call_proc_returning_id("PKG_SECCION.sp_insertar", [
                request.form["nivel"], request.form["grupo"], int(request.form["anio"]),
            ])
            flash("Seccion creada correctamente.", "success")
            return redirect(url_for("secciones_listar"))
        except Exception as e:
            flash(f"Error al crear: {e}", "danger")
    return render_template("seccion_form.html")


# ------------------------------------------------------------------
# BECAS (HU control de becas)
# ------------------------------------------------------------------
@app.route("/becas")
def becas_listar():
    filas = db.call_proc_cursor("PKG_BECA.sp_listar", [])
    return render_template("becas.html", becas=filas)


@app.route("/becas/nueva", methods=["GET", "POST"])
def becas_nueva():
    if request.method == "POST":
        try:
            db.call_proc_returning_id("PKG_BECA.sp_insertar", [
                request.form["tipo_beca"], request.form["descripcion"],
                float(request.form["porcentaje"]), request.form["fecha_inicio"],
                request.form["fecha_fin"] or None, 1,
            ])
            flash("Beca creada correctamente.", "success")
            return redirect(url_for("becas_listar"))
        except Exception as e:
            flash(f"Error al crear: {e}", "danger")
    return render_template("beca_form.html")


@app.route("/becas/asignar", methods=["GET", "POST"])
def becas_asignar():
    estudiantes = db.call_proc_cursor("PKG_ESTUDIANTE.sp_listar", [])
    becas = db.call_proc_cursor("PKG_BECA.sp_listar", [])
    if request.method == "POST":
        try:
            db.call_proc_returning_id("PKG_BECA.sp_asignar_a_estudiante", [
                int(request.form["id_estudiante"]), int(request.form["id_beca"]),
                request.form.get("observaciones", ""), 1,
            ])
            flash("Beca asignada correctamente.", "success")
            return redirect(url_for("becas_listar"))
        except Exception as e:
            flash(f"Error al asignar: {e}", "danger")
    return render_template("beca_asignar.html", estudiantes=estudiantes, becas=becas)


# ------------------------------------------------------------------
# ACCESO AL COMEDOR (HU-04, HU-05, HU-06) - modulo principal
# ------------------------------------------------------------------
@app.route("/acceso", methods=["GET", "POST"])
def acceso_control():
    resultado = None
    if request.method == "POST":
        texto = request.form.get("busqueda", "").strip()
        if texto:
            resultado = db.call_proc_cursor("PKG_ESTUDIANTE.sp_buscar", [texto])
    return render_template("acceso.html", resultado=resultado)


@app.route("/acceso/registrar/<int:id_estudiante>", methods=["POST"])
def acceso_registrar(id_estudiante):
    id_usuario_sesion = 1  # TODO: reemplazar por el usuario autenticado en sesion
    try:
        db.call_proc_returning_id("PKG_ACCESO.sp_registrar", [
            id_estudiante, id_usuario_sesion, "Ingreso registrado desde interfaz web",
        ])
        flash("Acceso registrado correctamente.", "success")
    except Exception as e:
        flash(f"No se pudo registrar el acceso: {e}", "danger")
    return redirect(url_for("acceso_control"))


@app.route("/acceso/dia")
def acceso_por_dia():
    from datetime import date
    fecha = request.args.get("fecha", date.today().isoformat())
    filas = db.call_proc_cursor("PKG_ACCESO.sp_listar_por_fecha", [fecha])
    return render_template("acceso_dia.html", accesos=filas, fecha=fecha)


# ------------------------------------------------------------------
# USUARIOS Y ROLES (HU-01) - modulo de administracion
# ------------------------------------------------------------------
@app.route("/usuarios")
def usuarios_listar():
    filas = db.call_proc_cursor("PKG_USUARIO_ROL.sp_listar_usuarios", [])
    return render_template("usuarios.html", usuarios=filas)


@app.route("/usuarios/nuevo", methods=["GET", "POST"])
def usuarios_nuevo():
    roles = db.call_proc_cursor("PKG_USUARIO_ROL.sp_listar_roles", [])
    if request.method == "POST":
        try:
            db.call_proc_returning_id("PKG_USUARIO_ROL.sp_usuario_insertar", [
                request.form["nombre_usuario"], request.form["correo"],
                request.form["contrasena"], int(request.form["id_rol"]), 1,
            ])
            flash("Usuario creado correctamente.", "success")
            return redirect(url_for("usuarios_listar"))
        except Exception as e:
            flash(f"Error al crear: {e}", "danger")
    return render_template("usuario_form.html", roles=roles)


@app.route("/usuarios/<int:id_usuario>/eliminar", methods=["POST"])
def usuarios_eliminar(id_usuario):
    try:
        db.call_proc("PKG_USUARIO_ROL.sp_usuario_eliminar", [id_usuario])
        flash("Usuario eliminado.", "success")
    except Exception as e:
        flash(f"Error al eliminar: {e}", "danger")
    return redirect(url_for("usuarios_listar"))


if __name__ == "__main__":
    app.run(debug=True, host="0.0.0.0", port=5000)
