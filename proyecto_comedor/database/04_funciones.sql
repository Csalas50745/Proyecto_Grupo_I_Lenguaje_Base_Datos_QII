
CREATE OR REPLACE FUNCTION FN_EXISTE_ESTUDIANTE(p_carnet IN VARCHAR2)
RETURN NUMBER
IS
    v_cuenta NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_cuenta FROM ESTUDIANTE WHERE carnet = p_carnet;
    RETURN v_cuenta; 
END FN_EXISTE_ESTUDIANTE;
/


CREATE OR REPLACE FUNCTION FN_TIENE_BECA_ACTIVA(p_id_estudiante IN NUMBER)
RETURN NUMBER
IS
    v_cuenta NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_cuenta
    FROM ESTUDIANTE_BECA eb
    JOIN ESTADO es ON es.id_estado = eb.id_estado
    WHERE eb.id_estudiante = p_id_estudiante
      AND UPPER(es.nombre_estado) = 'ACTIVO';

    IF v_cuenta > 0 THEN
        RETURN 1;
    ELSE
        RETURN 0;
    END IF;
END FN_TIENE_BECA_ACTIVA;
/


CREATE OR REPLACE FUNCTION FN_YA_INGRESO_HOY(p_id_estudiante IN NUMBER)
RETURN NUMBER
IS
    v_cuenta NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_cuenta
    FROM ACCESO_COMEDOR
    WHERE id_estudiante = p_id_estudiante
      AND fecha_acceso = TRUNC(SYSDATE);

    IF v_cuenta > 0 THEN
        RETURN 1;
    ELSE
        RETURN 0;
    END IF;
END FN_YA_INGRESO_HOY;
/


CREATE OR REPLACE FUNCTION FN_CONTAR_ESTUDIANTES_SECCION(p_id_seccion IN NUMBER)
RETURN NUMBER
IS
    v_total NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_total FROM ESTUDIANTE WHERE id_seccion = p_id_seccion;
    RETURN v_total;
END FN_CONTAR_ESTUDIANTES_SECCION;
/


CREATE OR REPLACE FUNCTION FN_NOMBRE_COMPLETO_ESTUDIANTE(p_id_estudiante IN NUMBER)
RETURN VARCHAR2
IS
    v_nombre VARCHAR2(200);
BEGIN
    SELECT nombre || ' ' || primer_apellido || ' ' || NVL(segundo_apellido, '')
    INTO v_nombre
    FROM ESTUDIANTE
    WHERE id_estudiante = p_id_estudiante;

    RETURN v_nombre;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END FN_NOMBRE_COMPLETO_ESTUDIANTE;
/


-- Calcula el resguardo (hash) de una contrasena con SHA-256.
-- Las contrasenas NUNCA se guardan legibles en la tabla USUARIO: se guarda
-- este resultado, que son 64 caracteres hexadecimales.
-- El nombre de usuario se mezcla con la contrasena antes de resumirla, de modo
-- que dos personas con la misma contrasena no terminen con el mismo resguardo.
CREATE OR REPLACE FUNCTION FN_HASH_CONTRASENA(p_nombre_usuario IN VARCHAR2,
                                              p_contrasena IN VARCHAR2)
RETURN VARCHAR2
IS
    v_resguardo VARCHAR2(64);
BEGIN
    -- STANDARD_HASH solo existe en SQL, no se puede llamar directo desde
    -- PL/SQL; por eso se invoca con un SELECT sobre DUAL.
    SELECT RAWTOHEX(
               STANDARD_HASH(LOWER(TRIM(p_nombre_usuario)) || ':' || p_contrasena, 'SHA256')
           )
      INTO v_resguardo
      FROM DUAL;

    RETURN v_resguardo;
END FN_HASH_CONTRASENA;
/


-- Valida las credenciales de una cuenta.
-- Devuelve el id_usuario si la contrasena coincide y la cuenta esta ACTIVA;
-- devuelve 0 en cualquier otro caso (usuario inexistente, contrasena errada
-- o cuenta inactiva).
CREATE OR REPLACE FUNCTION FN_VALIDAR_LOGIN(p_usuario IN VARCHAR2, p_contrasena IN VARCHAR2)
RETURN NUMBER
IS
    v_id_usuario NUMBER;
BEGIN
    SELECT u.id_usuario INTO v_id_usuario
    FROM USUARIO u
    JOIN ESTADO es ON es.id_estado = u.id_estado
    WHERE UPPER(u.nombre_usuario) = UPPER(TRIM(p_usuario))
      AND u.contrasena = FN_HASH_CONTRASENA(u.nombre_usuario, p_contrasena)
      AND UPPER(es.nombre_estado) = 'ACTIVO';

    RETURN v_id_usuario;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
END FN_VALIDAR_LOGIN;
/


CREATE OR REPLACE FUNCTION FN_DIAS_VIGENCIA_BECA(p_id_beca IN NUMBER)
RETURN NUMBER
IS
    v_fecha_fin DATE;
BEGIN
    SELECT fecha_fin INTO v_fecha_fin FROM BECA WHERE id_beca = p_id_beca;

    IF v_fecha_fin IS NULL THEN
        RETURN -1; 
    END IF;

    RETURN v_fecha_fin - TRUNC(SYSDATE);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END FN_DIAS_VIGENCIA_BECA;
/


CREATE OR REPLACE FUNCTION FN_CONTAR_ACCESOS_ESTUDIANTE(p_id_estudiante IN NUMBER)
RETURN NUMBER
IS
    v_total NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_total FROM ACCESO_COMEDOR WHERE id_estudiante = p_id_estudiante;
    RETURN v_total;
END FN_CONTAR_ACCESOS_ESTUDIANTE;
/


CREATE OR REPLACE FUNCTION FN_ESTADO_NOMBRE(p_id_estado IN NUMBER)
RETURN VARCHAR2
IS
    v_nombre VARCHAR2(50);
BEGIN
    SELECT nombre_estado INTO v_nombre FROM ESTADO WHERE id_estado = p_id_estado;
    RETURN v_nombre;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END FN_ESTADO_NOMBRE;
/


CREATE OR REPLACE FUNCTION FN_ROL_TIENE_PERMISO(p_id_rol IN NUMBER, p_id_permiso IN NUMBER)
RETURN NUMBER
IS
    v_cuenta NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_cuenta
    FROM ROL_PERMISO
    WHERE id_rol = p_id_rol AND id_permiso = p_id_permiso;

    IF v_cuenta > 0 THEN
        RETURN 1;
    ELSE
        RETURN 0;
    END IF;
END FN_ROL_TIENE_PERMISO;
/
