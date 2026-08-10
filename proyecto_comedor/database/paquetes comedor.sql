

DECLARE
    v_id NUMBER;
BEGIN
   
    PKG_ESTADO.sp_insertar('ACTIVO', 'Registro activo', v_id);
    PKG_ESTADO.sp_insertar('INACTIVO', 'Registro inactivo', v_id);

   
    PKG_SECCION.sp_insertar('Setimo', 'A', 2026, v_id);
    PKG_SECCION.sp_insertar('Octavo', 'B', 2026, v_id);

   
    PKG_USUARIO_ROL.sp_rol_insertar('Administrador', 'Acceso total al sistema', v_id);
    PKG_USUARIO_ROL.sp_rol_insertar('Operador', 'Registra accesos al comedor', v_id);

   
END;
/


DECLARE
    v_id NUMBER;
BEGIN
    PKG_USUARIO_ROL.sp_usuario_insertar('admin', 'admin@colegio.ed.cr', 'Admin#2026', 1, 1, v_id);
    PKG_USUARIO_ROL.sp_usuario_insertar('operador1', 'operador1@colegio.ed.cr', 'Oper#2026', 2, 1, v_id);
END;
/

DECLARE
    v_id NUMBER;
BEGIN
    PKG_ESTUDIANTE.sp_insertar('20260001', 'Maria', 'Rojas', 'Vindas', DATE '2012-03-15',
        'San Jose', '8888-1111', 1, 1, v_id);
    PKG_ESTUDIANTE.sp_insertar('20260002', 'Jose', 'Fernandez', 'Mora', DATE '2011-07-22',
        'San Jose', '8888-2222', 2, 1, v_id);
END;
/


DECLARE
    v_id_beca NUMBER;
    v_id_eb NUMBER;
BEGIN
    PKG_BECA.sp_insertar('Beca Alimentaria Total', 'Cobertura completa de comedor', 100,
        DATE '2026-02-01', DATE '2026-12-15', 1, v_id_beca);

    PKG_BECA.sp_asignar_a_estudiante(1, v_id_beca, 'Asignacion inicial de prueba', 1, v_id_eb);
END;
/

COMMIT;
