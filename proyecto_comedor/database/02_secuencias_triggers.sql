

CREATE SEQUENCE seq_estado          START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_seccion         START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_estudiante      START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_rol             START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_usuario         START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_permiso         START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_rol_permiso     START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_beca            START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_estudiante_beca START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_acceso          START WITH 1 INCREMENT BY 1;


CREATE OR REPLACE TRIGGER trg_estado_id
BEFORE INSERT ON ESTADO
FOR EACH ROW
BEGIN
    IF :NEW.id_estado IS NULL THEN
        :NEW.id_estado := seq_estado.NEXTVAL;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_seccion_id
BEFORE INSERT ON SECCION
FOR EACH ROW
BEGIN
    IF :NEW.id_seccion IS NULL THEN
        :NEW.id_seccion := seq_seccion.NEXTVAL;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_estudiante_id
BEFORE INSERT ON ESTUDIANTE
FOR EACH ROW
BEGIN
    IF :NEW.id_estudiante IS NULL THEN
        :NEW.id_estudiante := seq_estudiante.NEXTVAL;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_rol_id
BEFORE INSERT ON ROL
FOR EACH ROW
BEGIN
    IF :NEW.id_rol IS NULL THEN
        :NEW.id_rol := seq_rol.NEXTVAL;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_usuario_id
BEFORE INSERT ON USUARIO
FOR EACH ROW
BEGIN
    IF :NEW.id_usuario IS NULL THEN
        :NEW.id_usuario := seq_usuario.NEXTVAL;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_permiso_id
BEFORE INSERT ON PERMISO
FOR EACH ROW
BEGIN
    IF :NEW.id_permiso IS NULL THEN
        :NEW.id_permiso := seq_permiso.NEXTVAL;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_rol_permiso_id
BEFORE INSERT ON ROL_PERMISO
FOR EACH ROW
BEGIN
    IF :NEW.id_rol_permiso IS NULL THEN
        :NEW.id_rol_permiso := seq_rol_permiso.NEXTVAL;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_beca_id
BEFORE INSERT ON BECA
FOR EACH ROW
BEGIN
    IF :NEW.id_beca IS NULL THEN
        :NEW.id_beca := seq_beca.NEXTVAL;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_estudiante_beca_id
BEFORE INSERT ON ESTUDIANTE_BECA
FOR EACH ROW
BEGIN
    IF :NEW.id_est_beca IS NULL THEN
        :NEW.id_est_beca := seq_estudiante_beca.NEXTVAL;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_acceso_id
BEFORE INSERT ON ACCESO_COMEDOR
FOR EACH ROW
DECLARE
    v_existe NUMBER;
BEGIN
    IF :NEW.id_acceso IS NULL THEN
        :NEW.id_acceso := seq_acceso.NEXTVAL;
    END IF;

    SELECT COUNT(*) INTO v_existe
    FROM ACCESO_COMEDOR
    WHERE id_estudiante = :NEW.id_estudiante
      AND fecha_acceso = TRUNC(:NEW.fecha_acceso);

    IF v_existe > 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'El estudiante ya registro su acceso al comedor en la fecha indicada.');
    END IF;
END;
/
