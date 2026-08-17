"""
Paquete de la aplicacion web (Flask).

create_app() arma la app y registra los controladores (blueprints).
La logica de negocio vive en la base de datos (paquetes PL/SQL);
este paquete solo organiza modelos, controladores y vistas.
"""
import os

from flask import Flask, flash, redirect, request, url_for

from . import seguridad


def create_app():
    app = Flask(__name__)
    # La cookie de sesion ahora carga identidad (quien es y con que rol entro),
    # no solo un booleano: si alguien pudiera falsificarla, entraria como
    # cualquier cuenta. Por eso la clave se toma del entorno.
    app.secret_key = os.environ.get("SECRET_KEY", "clave-solo-para-desarrollo")

    from .controllers.rutas_generales import general_bp
    from .controllers.rutas_estudiantes import estudiantes_bp
    from .controllers.rutas_secciones import secciones_bp
    from .controllers.rutas_becas import becas_bp
    from .controllers.rutas_acceso import acceso_bp
    from .controllers.rutas_usuarios import usuarios_bp

    app.register_blueprint(general_bp)
    app.register_blueprint(estudiantes_bp)
    app.register_blueprint(secciones_bp)
    app.register_blueprint(becas_bp)
    app.register_blueprint(acceso_bp)
    app.register_blueprint(usuarios_bp)

    @app.before_request
    def proteger():
        """Decide, antes de cada peticion, si quien la hace tiene derecho a ella.

        Este es el control que de verdad manda. Las plantillas esconden botones
        por prolijidad, pero lo que impide entrar a una ruta es esta funcion.
        """
        endpoint = request.endpoint

        # endpoint es None cuando la URL no existe: que siga y responda 404.
        if endpoint is None or endpoint in seguridad.ENDPOINTS_PUBLICOS:
            return None

        if seguridad.tiene_cuenta():
            return None

        if seguridad.es_visitante():
            if seguridad.visitante_puede(endpoint, request.method):
                return None
            flash(
                "Esa sección requiere iniciar sesión con una cuenta. "
                "El modo visitante es solo de consulta.",
                "warning",
            )
            return redirect(url_for("general.login"))

        return redirect(url_for("general.login"))

    @app.context_processor
    def inyectar_contexto():
        """Datos que toda plantilla necesita: version del CSS y modo de acceso."""
        ruta = os.path.join(app.static_folder, "css", "tema.css")
        try:
            marca = int(os.path.getmtime(ruta))
        except OSError:
            marca = 0
        return {
            "version_css": marca,
            "hay_sesion": seguridad.hay_sesion(),
            "es_visitante": seguridad.es_visitante(),
            "puede_editar": seguridad.puede_editar(),
            "usuario_actual": seguridad.usuario_actual(),
        }

    return app