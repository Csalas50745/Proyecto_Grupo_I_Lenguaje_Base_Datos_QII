"""
Paquete de la aplicacion web (Flask).

create_app() arma la app y registra los controladores (blueprints).
La logica de negocio vive en la base de datos (paquetes PL/SQL);
este paquete solo organiza modelos, controladores y vistas.
"""
from flask import Flask


def create_app():
    app = Flask(__name__)
    app.secret_key = "cambiar-esta-clave-en-produccion"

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

    return app