
CREATE OR REPLACE VIEW V_ESTUDIANTES_BECA_ACTIVA AS
SELECT e.id_estudiante, e.carnet, e.nombre, e.primer_apellido, e.segundo_apellido,
       b.tipo_beca, b.porcentaje_beneficio, eb.fecha_asignacion
FROM ESTUDIANTE e
JOIN ESTUDIANTE_BECA eb ON eb.id_estudiante = e.id_estudiante
JOIN BECA b ON b.id_beca = eb.id_beca
JOIN ESTADO es ON es.id_estado = eb.id_estado
WHERE UPPER(es.nombre_estado) = 'ACTIVO';


CREATE OR REPLACE VIEW V_ACCESOS_HOY AS
SELECT a.id_acceso, e.carnet, e.nombre || ' ' || e.primer_apellido AS estudiante,
       a.hora_acceso, a.estado_acceso, u.nombre_usuario AS registrado_por
FROM ACCESO_COMEDOR a
JOIN ESTUDIANTE e ON e.id_estudiante = a.id_estudiante
JOIN USUARIO u ON u.id_usuario = a.id_usuario
WHERE a.fecha_acceso = TRUNC(SYSDATE);


CREATE OR REPLACE VIEW V_USUARIOS_DETALLE AS
SELECT u.id_usuario, u.nombre_usuario, u.correo, r.nombre_rol, es.nombre_estado
FROM USUARIO u
JOIN ROL r ON r.id_rol = u.id_rol
JOIN ESTADO es ON es.id_estado = u.id_estado;


CREATE OR REPLACE VIEW V_ESTUDIANTES_SIN_BECA AS
SELECT e.id_estudiante, e.carnet, e.nombre, e.primer_apellido
FROM ESTUDIANTE e
WHERE NOT EXISTS (
    SELECT 1 FROM ESTUDIANTE_BECA eb WHERE eb.id_estudiante = e.id_estudiante
);


CREATE OR REPLACE VIEW V_BECAS_VIGENTES AS
SELECT b.id_beca, b.tipo_beca, b.porcentaje_beneficio, b.fecha_inicio, b.fecha_fin
FROM BECA b
WHERE b.fecha_fin IS NULL OR b.fecha_fin >= TRUNC(SYSDATE);


CREATE OR REPLACE VIEW V_HISTORIAL_COMPLETO_ACCESOS AS
SELECT a.id_acceso, e.carnet, e.nombre, e.primer_apellido, s.nivel, s.grupo,
       a.fecha_acceso, a.hora_acceso, a.estado_acceso
FROM ACCESO_COMEDOR a
JOIN ESTUDIANTE e ON e.id_estudiante = a.id_estudiante
JOIN SECCION s ON s.id_seccion = e.id_seccion
ORDER BY a.fecha_acceso DESC;
