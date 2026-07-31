

CREATE TABLE ESTADO (
    id_estado     NUMBER PRIMARY KEY,
    nombre_estado VARCHAR2(50) NOT NULL,
    descripcion   VARCHAR2(200)
);

CREATE TABLE SECCION (
    id_seccion  NUMBER PRIMARY KEY,
    nivel       VARCHAR2(30) NOT NULL,
    grupo       VARCHAR2(10) NOT NULL,
    anio_lectivo NUMBER(4) NOT NULL
);

CREATE TABLE ESTUDIANTE (
    id_estudiante   NUMBER PRIMARY KEY,
    carnet          VARCHAR2(20) NOT NULL UNIQUE,
    nombre          VARCHAR2(60) NOT NULL,
    primer_apellido VARCHAR2(60) NOT NULL,
    segundo_apellido VARCHAR2(60),
    fecha_nacimiento DATE,
    direccion       VARCHAR2(200),
    telefono        VARCHAR2(20),
    id_seccion      NUMBER NOT NULL,
    id_estado       NUMBER NOT NULL,
    CONSTRAINT fk_estudiante_seccion FOREIGN KEY (id_seccion) REFERENCES SECCION(id_seccion),
    CONSTRAINT fk_estudiante_estado  FOREIGN KEY (id_estado)  REFERENCES ESTADO(id_estado)
);

CREATE TABLE ROL (
    id_rol      NUMBER PRIMARY KEY,
    nombre_rol  VARCHAR2(40) NOT NULL,
    descripcion VARCHAR2(200)
);

CREATE TABLE USUARIO (
    id_usuario    NUMBER PRIMARY KEY,
    nombre_usuario VARCHAR2(40) NOT NULL UNIQUE,
    correo        VARCHAR2(100) NOT NULL,
    contrasena    VARCHAR2(200) NOT NULL,
    id_rol        NUMBER NOT NULL,
    id_estado     NUMBER NOT NULL,
    CONSTRAINT fk_usuario_rol    FOREIGN KEY (id_rol)    REFERENCES ROL(id_rol),
    CONSTRAINT fk_usuario_estado FOREIGN KEY (id_estado) REFERENCES ESTADO(id_estado)
);

CREATE TABLE PERMISO (
    id_permiso     NUMBER PRIMARY KEY,
    nombre_permiso VARCHAR2(60) NOT NULL,
    descripcion    VARCHAR2(200)
);

CREATE TABLE ROL_PERMISO (
    id_rol_permiso NUMBER PRIMARY KEY,
    id_rol         NUMBER NOT NULL,
    id_permiso     NUMBER NOT NULL,
    CONSTRAINT fk_rp_rol     FOREIGN KEY (id_rol)     REFERENCES ROL(id_rol),
    CONSTRAINT fk_rp_permiso FOREIGN KEY (id_permiso) REFERENCES PERMISO(id_permiso),
    CONSTRAINT uq_rol_permiso UNIQUE (id_rol, id_permiso)
);

CREATE TABLE BECA (
    id_beca             NUMBER PRIMARY KEY,
    tipo_beca           VARCHAR2(60) NOT NULL,
    descripcion         VARCHAR2(200),
    porcentaje_beneficio NUMBER(5,2) NOT NULL,
    fecha_inicio        DATE NOT NULL,
    fecha_fin           DATE,
    id_estado           NUMBER NOT NULL,
    CONSTRAINT fk_beca_estado FOREIGN KEY (id_estado) REFERENCES ESTADO(id_estado)
);

CREATE TABLE ESTUDIANTE_BECA (
    id_est_beca     NUMBER PRIMARY KEY,
    id_estudiante   NUMBER NOT NULL,
    id_beca         NUMBER NOT NULL,
    fecha_asignacion DATE DEFAULT SYSDATE,
    observaciones   VARCHAR2(200),
    id_estado       NUMBER NOT NULL,
    CONSTRAINT fk_eb_estudiante FOREIGN KEY (id_estudiante) REFERENCES ESTUDIANTE(id_estudiante),
    CONSTRAINT fk_eb_beca       FOREIGN KEY (id_beca)       REFERENCES BECA(id_beca),
    CONSTRAINT fk_eb_estado     FOREIGN KEY (id_estado)     REFERENCES ESTADO(id_estado)
);

CREATE TABLE ACCESO_COMEDOR (
    id_acceso     NUMBER PRIMARY KEY,
    id_estudiante NUMBER NOT NULL,
    fecha_acceso  DATE DEFAULT TRUNC(SYSDATE) NOT NULL,
    hora_acceso   DATE DEFAULT SYSDATE NOT NULL,
    estado_acceso VARCHAR2(20) DEFAULT 'INGRESADO' NOT NULL,
    observaciones VARCHAR2(200),
    id_usuario    NUMBER NOT NULL,
    CONSTRAINT fk_acceso_estudiante FOREIGN KEY (id_estudiante) REFERENCES ESTUDIANTE(id_estudiante),
    CONSTRAINT fk_acceso_usuario    FOREIGN KEY (id_usuario)    REFERENCES USUARIO(id_usuario)
);
