-- ===========================================================================
-- MIGRACION: contrasenas legibles -> resguardo SHA-256
-- ===========================================================================
-- Antes, la tabla USUARIO guardaba las contrasenas tal como se escribian
-- ('Admin#2026'). Ahora se guarda FN_HASH_CONTRASENA(...), que son 64
-- caracteres hexadecimales.
--
-- Cuando se construye la base desde cero (01 a 06) este script NO hace falta:
-- 06_datos_prueba.sql inserta a traves de PKG_USUARIO_ROL.sp_usuario_insertar,
-- que ya resume la contrasena.
--
-- Este script es para una base que YA existe y todavia tiene las contrasenas
-- legibles. Se puede correr varias veces sin dano: solo toca las filas que
-- todavia no estan resumidas.
--
-- Requisito: 04_funciones.sql y 05_paquetes.sql actualizados.
-- Las credenciales no cambian: 'admin' sigue entrando con 'Admin#2026'.
-- ===========================================================================

SET SERVEROUTPUT ON

DECLARE
    v_convertidas NUMBER := 0;
BEGIN
    UPDATE USUARIO
       SET contrasena = FN_HASH_CONTRASENA(nombre_usuario, contrasena)
     WHERE NOT REGEXP_LIKE(contrasena, '^[0-9A-F]{64}$');

    v_convertidas := SQL%ROWCOUNT;
    COMMIT;

    IF v_convertidas = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Nada que migrar: todas las contrasenas ya estan resumidas.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Contrasenas migradas a SHA-256: ' || v_convertidas);
    END IF;
END;
/

-- Comprobacion: las dos columnas deben decir 64 y 'RESUMIDA'.
SELECT nombre_usuario,
       LENGTH(contrasena) AS largo,
       CASE WHEN REGEXP_LIKE(contrasena, '^[0-9A-F]{64}$')
            THEN 'RESUMIDA' ELSE 'LEGIBLE (revisar)' END AS estado_contrasena
FROM USUARIO
ORDER BY nombre_usuario;
