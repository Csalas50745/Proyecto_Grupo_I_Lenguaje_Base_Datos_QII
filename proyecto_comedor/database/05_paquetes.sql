
CREATE OR REPLACE PACKAGE PKG_TIPOS AS
    TYPE t_cursor IS REF CURSOR;
END PKG_TIPOS;
/


CREATE OR REPLACE PACKAGE PKG_ESTADO AS
    PROCEDURE sp_insertar(p_nombre IN VARCHAR2, p_descripcion IN VARCHAR2, p_id OUT NUMBER);
    PROCEDURE sp_actualizar(p_id IN NUMBER, p_nombre IN VARCHAR2, p_descripcion IN VARCHAR2);
    PROCEDURE sp_eliminar(p_id IN NUMBER);
    PROCEDURE sp_listar(p_cursor OUT PKG_TIPOS.t_cursor);
END PKG_ESTADO;
/

CREATE OR REPLACE PACKAGE BODY PKG_ESTADO AS

    PROCEDURE sp_insertar(p_nombre IN VARCHAR2, p_descripcion IN VARCHAR2, p_id OUT NUMBER) IS
    BEGIN
        INSERT INTO ESTADO(nombre_estado, descripcion)
        VALUES (p_nombre, p_descripcion)
        RETURNING id_estado INTO p_id;
        COMMIT;
    END sp_insertar;

    PROCEDURE sp_actualizar(p_id IN NUMBER, p_nombre IN VARCHAR2, p_descripcion IN VARCHAR2) IS
    BEGIN
        UPDATE ESTADO
           SET nombre_estado = p_nombre,
               descripcion = p_descripcion
         WHERE id_estado = p_id;
        COMMIT;
    END sp_actualizar;

    PROCEDURE sp_eliminar(p_id IN NUMBER) IS
    BEGIN
        DELETE FROM ESTADO WHERE id_estado = p_id;
        COMMIT;
    END sp_eliminar;

  
    PROCEDURE sp_listar(p_cursor OUT PKG_TIPOS.t_cursor) IS
        CURSOR c_estados IS SELECT id_estado FROM ESTADO;
        v_id ESTADO.id_estado%TYPE;
        v_total NUMBER := 0;
    BEGIN
        OPEN c_estados;
        LOOP
            FETCH c_estados INTO v_id;
            EXIT WHEN c_estados%NOTFOUND;
            v_total := v_total + 1;
        END LOOP;
        CLOSE c_estados;

        OPEN p_cursor FOR
            SELECT id_estado, nombre_estado, descripcion FROM ESTADO ORDER BY id_estado;
    END sp_listar;

END PKG_ESTADO;
/


CREATE OR REPLACE PACKAGE PKG_SECCION AS
    PROCEDURE sp_insertar(p_nivel IN VARCHAR2, p_grupo IN VARCHAR2, p_anio IN NUMBER, p_id OUT NUMBER);
    PROCEDURE sp_actualizar(p_id IN NUMBER, p_nivel IN VARCHAR2, p_grupo IN VARCHAR2, p_anio IN NUMBER);
    PROCEDURE sp_eliminar(p_id IN NUMBER);
    PROCEDURE sp_listar(p_cursor OUT PKG_TIPOS.t_cursor);
END PKG_SECCION;
/

CREATE OR REPLACE PACKAGE BODY PKG_SECCION AS

    PROCEDURE sp_insertar(p_nivel IN VARCHAR2, p_grupo IN VARCHAR2, p_anio IN NUMBER, p_id OUT NUMBER) IS
    BEGIN
        INSERT INTO SECCION(nivel, grupo, anio_lectivo)
        VALUES (p_nivel, p_grupo, p_anio)
        RETURNING id_seccion INTO p_id;
        COMMIT;
    END sp_insertar;

    PROCEDURE sp_actualizar(p_id IN NUMBER, p_nivel IN VARCHAR2, p_grupo IN VARCHAR2, p_anio IN NUMBER) IS
    BEGIN
        UPDATE SECCION
           SET nivel = p_nivel, grupo = p_grupo, anio_lectivo = p_anio
         WHERE id_seccion = p_id;
        COMMIT;
    END sp_actualizar;

    PROCEDURE sp_eliminar(p_id IN NUMBER) IS
    BEGIN
        DELETE FROM SECCION WHERE id_seccion = p_id;
        COMMIT;
    END sp_eliminar;

    PROCEDURE sp_listar(p_cursor OUT PKG_TIPOS.t_cursor) IS
    BEGIN
        OPEN p_cursor FOR
            SELECT s.id_seccion, s.nivel, s.grupo, s.anio_lectivo,
                   FN_CONTAR_ESTUDIANTES_SECCION(s.id_seccion) AS total_estudiantes
            FROM SECCION s
            ORDER BY s.anio_lectivo DESC, s.nivel, s.grupo;
    END sp_listar;

END PKG_SECCION;
/


CREATE OR REPLACE PACKAGE PKG_ESTUDIANTE AS
    PROCEDURE sp_insertar(
        p_carnet IN VARCHAR2, p_nombre IN VARCHAR2, p_apellido1 IN VARCHAR2,
        p_apellido2 IN VARCHAR2, p_fecha_nac IN DATE, p_direccion IN VARCHAR2,
        p_telefono IN VARCHAR2, p_id_seccion IN NUMBER, p_id_estado IN NUMBER,
        p_id OUT NUMBER);
    PROCEDURE sp_actualizar(
        p_id IN NUMBER, p_nombre IN VARCHAR2, p_apellido1 IN VARCHAR2,
        p_apellido2 IN VARCHAR2, p_fecha_nac IN DATE, p_direccion IN VARCHAR2,
        p_telefono IN VARCHAR2, p_id_seccion IN NUMBER, p_id_estado IN NUMBER);
    PROCEDURE sp_eliminar(p_id IN NUMBER);
    PROCEDURE sp_listar(p_cursor OUT PKG_TIPOS.t_cursor);
    PROCEDURE sp_buscar(p_texto IN VARCHAR2, p_cursor OUT PKG_TIPOS.t_cursor);
END PKG_ESTUDIANTE;
/

CREATE OR REPLACE PACKAGE BODY PKG_ESTUDIANTE AS

    PROCEDURE sp_insertar(
        p_carnet IN VARCHAR2, p_nombre IN VARCHAR2, p_apellido1 IN VARCHAR2,
        p_apellido2 IN VARCHAR2, p_fecha_nac IN DATE, p_direccion IN VARCHAR2,
        p_telefono IN VARCHAR2, p_id_seccion IN NUMBER, p_id_estado IN NUMBER,
        p_id OUT NUMBER) IS
    BEGIN
        IF FN_EXISTE_ESTUDIANTE(p_carnet) > 0 THEN
            RAISE_APPLICATION_ERROR(-20010, 'Ya existe un estudiante con ese carnet.');
        END IF;

        INSERT INTO ESTUDIANTE(carnet, nombre, primer_apellido, segundo_apellido,
                                fecha_nacimiento, direccion, telefono, id_seccion, id_estado)
        VALUES (p_carnet, p_nombre, p_apellido1, p_apellido2, p_fecha_nac,
                p_direccion, p_telefono, p_id_seccion, p_id_estado)
        RETURNING id_estudiante INTO p_id;
        COMMIT;
    END sp_insertar;

    PROCEDURE sp_actualizar(
        p_id IN NUMBER, p_nombre IN VARCHAR2, p_apellido1 IN VARCHAR2,
        p_apellido2 IN VARCHAR2, p_fecha_nac IN DATE, p_direccion IN VARCHAR2,
        p_telefono IN VARCHAR2, p_id_seccion IN NUMBER, p_id_estado IN NUMBER) IS
    BEGIN
        UPDATE ESTUDIANTE
           SET nombre = p_nombre, primer_apellido = p_apellido1, segundo_apellido = p_apellido2,
               fecha_nacimiento = p_fecha_nac, direccion = p_direccion, telefono = p_telefono,
               id_seccion = p_id_seccion, id_estado = p_id_estado
         WHERE id_estudiante = p_id;
        COMMIT;
    END sp_actualizar;

    PROCEDURE sp_eliminar(p_id IN NUMBER) IS
    BEGIN
        DELETE FROM ESTUDIANTE WHERE id_estudiante = p_id;
        COMMIT;
    END sp_eliminar;

    PROCEDURE sp_listar(p_cursor OUT PKG_TIPOS.t_cursor) IS
    BEGIN
        OPEN p_cursor FOR
            SELECT e.id_estudiante, e.carnet, e.nombre, e.primer_apellido, e.segundo_apellido,
                   e.fecha_nacimiento, e.direccion, e.telefono,
                   s.nivel || '-' || s.grupo AS seccion, FN_ESTADO_NOMBRE(e.id_estado) AS estado
            FROM ESTUDIANTE e
            JOIN SECCION s ON s.id_seccion = e.id_seccion
            ORDER BY e.primer_apellido, e.nombre;
    END sp_listar;

   
    PROCEDURE sp_buscar(p_texto IN VARCHAR2, p_cursor OUT PKG_TIPOS.t_cursor) IS
        CURSOR c_busqueda(p_valor VARCHAR2) IS
            SELECT id_estudiante FROM ESTUDIANTE
             WHERE UPPER(carnet) LIKE '%' || UPPER(p_valor) || '%'
                OR UPPER(nombre) LIKE '%' || UPPER(p_valor) || '%'
                OR UPPER(primer_apellido) LIKE '%' || UPPER(p_valor) || '%';
        v_encontrados NUMBER := 0;
        v_id ESTUDIANTE.id_estudiante%TYPE;
    BEGIN
        OPEN c_busqueda(p_texto);
        LOOP
            FETCH c_busqueda INTO v_id;
            EXIT WHEN c_busqueda%NOTFOUND;
            v_encontrados := v_encontrados + 1;
        END LOOP;
        CLOSE c_busqueda;

        OPEN p_cursor FOR
            SELECT e.id_estudiante, e.carnet, e.nombre, e.primer_apellido, e.segundo_apellido,
                   s.nivel || '-' || s.grupo AS seccion,
                   FN_TIENE_BECA_ACTIVA(e.id_estudiante) AS tiene_beca,
                   FN_YA_INGRESO_HOY(e.id_estudiante) AS ingreso_hoy
            FROM ESTUDIANTE e
            JOIN SECCION s ON s.id_seccion = e.id_seccion
            WHERE UPPER(e.carnet) LIKE '%' || UPPER(p_texto) || '%'
               OR UPPER(e.nombre) LIKE '%' || UPPER(p_texto) || '%'
               OR UPPER(e.primer_apellido) LIKE '%' || UPPER(p_texto) || '%';
    END sp_buscar;

END PKG_ESTUDIANTE;
/


CREATE OR REPLACE PACKAGE PKG_BECA AS
    PROCEDURE sp_insertar(p_tipo IN VARCHAR2, p_desc IN VARCHAR2, p_porcentaje IN NUMBER,
                           p_inicio IN DATE, p_fin IN DATE, p_id_estado IN NUMBER, p_id OUT NUMBER);
    PROCEDURE sp_actualizar(p_id IN NUMBER, p_tipo IN VARCHAR2, p_desc IN VARCHAR2,
                             p_porcentaje IN NUMBER, p_inicio IN DATE, p_fin IN DATE, p_id_estado IN NUMBER);
    PROCEDURE sp_eliminar(p_id IN NUMBER);
    PROCEDURE sp_listar(p_cursor OUT PKG_TIPOS.t_cursor);
    PROCEDURE sp_asignar_a_estudiante(p_id_estudiante IN NUMBER, p_id_beca IN NUMBER,
                                       p_observaciones IN VARCHAR2, p_id_estado IN NUMBER, p_id OUT NUMBER);
END PKG_BECA;
/

CREATE OR REPLACE PACKAGE BODY PKG_BECA AS

    PROCEDURE sp_insertar(p_tipo IN VARCHAR2, p_desc IN VARCHAR2, p_porcentaje IN NUMBER,
                           p_inicio IN DATE, p_fin IN DATE, p_id_estado IN NUMBER, p_id OUT NUMBER) IS
    BEGIN
        INSERT INTO BECA(tipo_beca, descripcion, porcentaje_beneficio, fecha_inicio, fecha_fin, id_estado)
        VALUES (p_tipo, p_desc, p_porcentaje, p_inicio, p_fin, p_id_estado)
        RETURNING id_beca INTO p_id;
        COMMIT;
    END sp_insertar;

    PROCEDURE sp_actualizar(p_id IN NUMBER, p_tipo IN VARCHAR2, p_desc IN VARCHAR2,
                             p_porcentaje IN NUMBER, p_inicio IN DATE, p_fin IN DATE, p_id_estado IN NUMBER) IS
    BEGIN
        UPDATE BECA
           SET tipo_beca = p_tipo, descripcion = p_desc, porcentaje_beneficio = p_porcentaje,
               fecha_inicio = p_inicio, fecha_fin = p_fin, id_estado = p_id_estado
         WHERE id_beca = p_id;
        COMMIT;
    END sp_actualizar;

    PROCEDURE sp_eliminar(p_id IN NUMBER) IS
    BEGIN
        DELETE FROM BECA WHERE id_beca = p_id;
        COMMIT;
    END sp_eliminar;

    PROCEDURE sp_listar(p_cursor OUT PKG_TIPOS.t_cursor) IS
    BEGIN
        OPEN p_cursor FOR
            SELECT b.id_beca, b.tipo_beca, b.descripcion, b.porcentaje_beneficio,
                   b.fecha_inicio, b.fecha_fin, FN_ESTADO_NOMBRE(b.id_estado) AS estado,
                   FN_DIAS_VIGENCIA_BECA(b.id_beca) AS dias_restantes
            FROM BECA b
            ORDER BY b.fecha_inicio DESC;
    END sp_listar;

    PROCEDURE sp_asignar_a_estudiante(p_id_estudiante IN NUMBER, p_id_beca IN NUMBER,
                                       p_observaciones IN VARCHAR2, p_id_estado IN NUMBER, p_id OUT NUMBER) IS
    BEGIN
        IF FN_TIENE_BECA_ACTIVA(p_id_estudiante) = 1 THEN
            RAISE_APPLICATION_ERROR(-20020, 'El estudiante ya cuenta con una beca activa.');
        END IF;

        INSERT INTO ESTUDIANTE_BECA(id_estudiante, id_beca, fecha_asignacion, observaciones, id_estado)
        VALUES (p_id_estudiante, p_id_beca, SYSDATE, p_observaciones, p_id_estado)
        RETURNING id_est_beca INTO p_id;
        COMMIT;
    END sp_asignar_a_estudiante;

END PKG_BECA;
/


CREATE OR REPLACE PACKAGE PKG_ACCESO AS
    PROCEDURE sp_registrar(p_id_estudiante IN NUMBER, p_id_usuario IN NUMBER,
                            p_observaciones IN VARCHAR2, p_id OUT NUMBER);
    PROCEDURE sp_listar_por_fecha(p_fecha IN DATE, p_cursor OUT PKG_TIPOS.t_cursor);
    PROCEDURE sp_listar_por_estudiante(p_id_estudiante IN NUMBER, p_cursor OUT PKG_TIPOS.t_cursor);
END PKG_ACCESO;
/

CREATE OR REPLACE PACKAGE BODY PKG_ACCESO AS

    PROCEDURE sp_registrar(p_id_estudiante IN NUMBER, p_id_usuario IN NUMBER,
                            p_observaciones IN VARCHAR2, p_id OUT NUMBER) IS
    BEGIN
        IF FN_TIENE_BECA_ACTIVA(p_id_estudiante) = 0 THEN
            RAISE_APPLICATION_ERROR(-20030, 'El estudiante no cuenta con una beca activa.');
        END IF;

        INSERT INTO ACCESO_COMEDOR(id_estudiante, fecha_acceso, hora_acceso, estado_acceso, observaciones, id_usuario)
        VALUES (p_id_estudiante, TRUNC(SYSDATE), SYSDATE, 'INGRESADO', p_observaciones, p_id_usuario)
        RETURNING id_acceso INTO p_id;
        COMMIT;
    END sp_registrar;

    PROCEDURE sp_listar_por_fecha(p_fecha IN DATE, p_cursor OUT PKG_TIPOS.t_cursor) IS
        CURSOR c_accesos(p_dia DATE) IS
            SELECT id_acceso FROM ACCESO_COMEDOR WHERE fecha_acceso = TRUNC(p_dia);
        v_id ACCESO_COMEDOR.id_acceso%TYPE;
        v_total NUMBER := 0;
    BEGIN
        OPEN c_accesos(p_fecha);
        LOOP
            FETCH c_accesos INTO v_id;
            EXIT WHEN c_accesos%NOTFOUND;
            v_total := v_total + 1;
        END LOOP;
        CLOSE c_accesos;

        OPEN p_cursor FOR
            SELECT a.id_acceso, e.carnet, FN_NOMBRE_COMPLETO_ESTUDIANTE(e.id_estudiante) AS estudiante,
                   a.hora_acceso, a.estado_acceso, u.nombre_usuario AS registrado_por
            FROM ACCESO_COMEDOR a
            JOIN ESTUDIANTE e ON e.id_estudiante = a.id_estudiante
            JOIN USUARIO u ON u.id_usuario = a.id_usuario
            WHERE a.fecha_acceso = TRUNC(p_fecha)
            ORDER BY a.hora_acceso;
    END sp_listar_por_fecha;

    PROCEDURE sp_listar_por_estudiante(p_id_estudiante IN NUMBER, p_cursor OUT PKG_TIPOS.t_cursor) IS
    BEGIN
        OPEN p_cursor FOR
            SELECT id_acceso, fecha_acceso, hora_acceso, estado_acceso, observaciones
            FROM ACCESO_COMEDOR
            WHERE id_estudiante = p_id_estudiante
            ORDER BY fecha_acceso DESC;
    END sp_listar_por_estudiante;

END PKG_ACCESO;
/


CREATE OR REPLACE PACKAGE PKG_USUARIO_ROL AS
    PROCEDURE sp_usuario_insertar(p_nombre_usuario IN VARCHAR2, p_correo IN VARCHAR2,
                                   p_contrasena IN VARCHAR2, p_id_rol IN NUMBER,
                                   p_id_estado IN NUMBER, p_id OUT NUMBER);
    PROCEDURE sp_usuario_actualizar(p_id IN NUMBER, p_correo IN VARCHAR2, p_id_rol IN NUMBER,
                                     p_id_estado IN NUMBER);
    PROCEDURE sp_usuario_eliminar(p_id IN NUMBER);
    PROCEDURE sp_listar_usuarios(p_cursor OUT PKG_TIPOS.t_cursor);
    PROCEDURE sp_autenticar(p_nombre_usuario IN VARCHAR2, p_contrasena IN VARCHAR2,
                             p_cursor OUT PKG_TIPOS.t_cursor);

    PROCEDURE sp_rol_insertar(p_nombre IN VARCHAR2, p_descripcion IN VARCHAR2, p_id OUT NUMBER);
    PROCEDURE sp_rol_eliminar(p_id IN NUMBER);
    PROCEDURE sp_listar_roles(p_cursor OUT PKG_TIPOS.t_cursor);

    PROCEDURE sp_asignar_permiso(p_id_rol IN NUMBER, p_id_permiso IN NUMBER, p_id OUT NUMBER);
END PKG_USUARIO_ROL;
/

CREATE OR REPLACE PACKAGE BODY PKG_USUARIO_ROL AS

    PROCEDURE sp_usuario_insertar(p_nombre_usuario IN VARCHAR2, p_correo IN VARCHAR2,
                                   p_contrasena IN VARCHAR2, p_id_rol IN NUMBER,
                                   p_id_estado IN NUMBER, p_id OUT NUMBER) IS
    BEGIN
        -- La contrasena entra en claro y se guarda siempre resumida (SHA-256).
        INSERT INTO USUARIO(nombre_usuario, correo, contrasena, id_rol, id_estado)
        VALUES (p_nombre_usuario, p_correo,
                FN_HASH_CONTRASENA(p_nombre_usuario, p_contrasena),
                p_id_rol, p_id_estado)
        RETURNING id_usuario INTO p_id;
        COMMIT;
    END sp_usuario_insertar;

    PROCEDURE sp_usuario_actualizar(p_id IN NUMBER, p_correo IN VARCHAR2, p_id_rol IN NUMBER,
                                     p_id_estado IN NUMBER) IS
    BEGIN
        UPDATE USUARIO
           SET correo = p_correo, id_rol = p_id_rol, id_estado = p_id_estado
         WHERE id_usuario = p_id;
        COMMIT;
    END sp_usuario_actualizar;

    PROCEDURE sp_usuario_eliminar(p_id IN NUMBER) IS
    BEGIN
        DELETE FROM USUARIO WHERE id_usuario = p_id;
        COMMIT;
    END sp_usuario_eliminar;


    PROCEDURE sp_listar_usuarios(p_cursor OUT PKG_TIPOS.t_cursor) IS
        CURSOR c_usuarios IS SELECT id_usuario, id_estado FROM USUARIO;
        v_id USUARIO.id_usuario%TYPE;
        v_estado USUARIO.id_estado%TYPE;
        v_inactivos NUMBER := 0;
    BEGIN
        OPEN c_usuarios;
        LOOP
            FETCH c_usuarios INTO v_id, v_estado;
            EXIT WHEN c_usuarios%NOTFOUND;
            IF UPPER(FN_ESTADO_NOMBRE(v_estado)) != 'ACTIVO' THEN
                v_inactivos := v_inactivos + 1;
            END IF;
        END LOOP;
        CLOSE c_usuarios;

        OPEN p_cursor FOR
            SELECT u.id_usuario, u.nombre_usuario, u.correo, r.nombre_rol,
                   FN_ESTADO_NOMBRE(u.id_estado) AS estado
            FROM USUARIO u
            JOIN ROL r ON r.id_rol = u.id_rol
            ORDER BY u.nombre_usuario;
    END sp_listar_usuarios;


    -- Valida las credenciales de una cuenta para el inicio de sesion.
    -- Si son correctas, el cursor trae una sola fila con los datos de la cuenta.
    -- Si no lo son, el cursor sale VACIO: la aplicacion no puede distinguir si
    -- fallo el nombre de usuario o la contrasena, y asi no le da pistas a nadie.
    PROCEDURE sp_autenticar(p_nombre_usuario IN VARCHAR2, p_contrasena IN VARCHAR2,
                             p_cursor OUT PKG_TIPOS.t_cursor) IS
        v_id_usuario NUMBER;
    BEGIN
        v_id_usuario := FN_VALIDAR_LOGIN(p_nombre_usuario, p_contrasena);

        OPEN p_cursor FOR
            SELECT u.id_usuario, u.nombre_usuario, u.correo,
                   u.id_rol, r.nombre_rol
            FROM USUARIO u
            JOIN ROL r ON r.id_rol = u.id_rol
            WHERE v_id_usuario > 0
              AND u.id_usuario = v_id_usuario;
    END sp_autenticar;

    PROCEDURE sp_rol_insertar(p_nombre IN VARCHAR2, p_descripcion IN VARCHAR2, p_id OUT NUMBER) IS
    BEGIN
        INSERT INTO ROL(nombre_rol, descripcion)
        VALUES (p_nombre, p_descripcion)
        RETURNING id_rol INTO p_id;
        COMMIT;
    END sp_rol_insertar;

    PROCEDURE sp_rol_eliminar(p_id IN NUMBER) IS
    BEGIN
        DELETE FROM ROL WHERE id_rol = p_id;
        COMMIT;
    END sp_rol_eliminar;

    PROCEDURE sp_listar_roles(p_cursor OUT PKG_TIPOS.t_cursor) IS
    BEGIN
        OPEN p_cursor FOR
            SELECT id_rol, nombre_rol, descripcion FROM ROL ORDER BY nombre_rol;
    END sp_listar_roles;

    PROCEDURE sp_asignar_permiso(p_id_rol IN NUMBER, p_id_permiso IN NUMBER, p_id OUT NUMBER) IS
    BEGIN
        IF FN_ROL_TIENE_PERMISO(p_id_rol, p_id_permiso) = 1 THEN
            RAISE_APPLICATION_ERROR(-20040, 'El rol ya tiene asignado ese permiso.');
        END IF;

        INSERT INTO ROL_PERMISO(id_rol, id_permiso)
        VALUES (p_id_rol, p_id_permiso)
        RETURNING id_rol_permiso INTO p_id;
        COMMIT;
    END sp_asignar_permiso;

END PKG_USUARIO_ROL;
/
