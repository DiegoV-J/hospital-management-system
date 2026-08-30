-- ============================================================
-- BLOQUE DE LIMPIEZA PREVIA (COLOCAR AL INICIO DEL SCRIPT)
-- Elimina vistas, tablas y esquemas si ya existen
-- Respeta el orden inverso de dependencias FK
-- SQL SERVER — BASE DE DATOS: DATOS_HOSPITAL
-- ============================================================

USE master;
GO

-- Desconecta sesiones activas y elimina la BD si existe
IF EXISTS (SELECT 1 FROM sys.databases WHERE name = N'DATOS_HOSPITAL')
BEGIN
    ALTER DATABASE [DATOS_HOSPITAL] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [DATOS_HOSPITAL];
    PRINT '>> BASE DE DATOS DATOS_HOSPITAL eliminada.';
END
ELSE
    PRINT '>> BASE DE DATOS DATOS_HOSPITAL no existia, se continua.';
GO

CREATE DATABASE [DATOS_HOSPITAL];
GO

USE [DATOS_HOSPITAL];
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'meta') EXEC('CREATE SCHEMA meta');
GO
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'catalogo') EXEC('CREATE SCHEMA catalogo');
GO
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'core') EXEC('CREATE SCHEMA core');
GO
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'clinica') EXEC('CREATE SCHEMA clinica');
GO
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'billing') EXEC('CREATE SCHEMA billing');
GO
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'analytics') EXEC('CREATE SCHEMA analytics');
GO

/* =========================================================
   META
   ========================================================= */

CREATE TABLE meta.data_source (
    data_source_id           INT IDENTITY(1,1) PRIMARY KEY,
    source_name              NVARCHAR(100) NOT NULL,
    source_type              NVARCHAR(50)  NOT NULL,
    environment_name         NVARCHAR(50)  NOT NULL DEFAULT N'DEV',
    owner_team               NVARCHAR(100) NULL,
    description              NVARCHAR(300) NULL,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    created_by               SYSNAME NOT NULL DEFAULT SUSER_SNAME(),
    updated_by               SYSNAME NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT UQ_data_source_source_name UNIQUE (source_name)
);
GO

CREATE TABLE meta.ingestion_batch (
    ingestion_batch_id       UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() PRIMARY KEY,
    data_source_id           INT NOT NULL,
    batch_name               NVARCHAR(150) NOT NULL,
    extraction_started_at    DATETIME2(0) NULL,
    extraction_finished_at   DATETIME2(0) NULL,
    load_started_at          DATETIME2(0) NULL,
    load_finished_at         DATETIME2(0) NULL,
    batch_status             NVARCHAR(30) NOT NULL DEFAULT N'PENDING',
    records_received         INT NULL,
    records_loaded           INT NULL,
    records_rejected         INT NULL,
    execution_notes          NVARCHAR(500) NULL,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    created_by               SYSNAME NOT NULL DEFAULT SUSER_SNAME(),
    row_ver                  ROWVERSION,
    CONSTRAINT FK_ingestion_batch_data_source
        FOREIGN KEY (data_source_id) REFERENCES meta.data_source(data_source_id),
    CONSTRAINT CK_ingestion_batch_status
        CHECK (batch_status IN (N'PENDING', N'RUNNING', N'SUCCESS', N'FAILED', N'PARTIAL'))
);
GO

/* =========================================================
   CATALOGOS
   ========================================================= */

CREATE TABLE catalogo.especialidad (
    especialidad_id          INT IDENTITY(1,1) PRIMARY KEY,
    codigo                   NVARCHAR(20) NOT NULL,
    nombre                   NVARCHAR(100) NOT NULL,
    descripcion              NVARCHAR(300) NULL,
    nivel_atencion           NVARCHAR(30) NULL,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    created_by               SYSNAME NOT NULL DEFAULT SUSER_SNAME(),
    updated_by               SYSNAME NULL,
    source_system            NVARCHAR(100) NULL,
    source_record_id         NVARCHAR(100) NULL,
    ingestion_batch_id       UNIQUEIDENTIFIER NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT UQ_especialidad_codigo UNIQUE (codigo),
    CONSTRAINT UQ_especialidad_nombre UNIQUE (nombre),
    CONSTRAINT FK_especialidad_batch
        FOREIGN KEY (ingestion_batch_id) REFERENCES meta.ingestion_batch(ingestion_batch_id)
);
GO

CREATE TABLE catalogo.tipo_sangre (
    tipo_sangre_id           INT IDENTITY(1,1) PRIMARY KEY,
    tipo                     NVARCHAR(5) NOT NULL,
    descripcion              NVARCHAR(100) NULL,
    is_rh_negative           BIT NULL,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    source_system            NVARCHAR(100) NULL,
    source_record_id         NVARCHAR(100) NULL,
    ingestion_batch_id       UNIQUEIDENTIFIER NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT UQ_tipo_sangre_tipo UNIQUE (tipo),
    CONSTRAINT FK_tipo_sangre_batch
        FOREIGN KEY (ingestion_batch_id) REFERENCES meta.ingestion_batch(ingestion_batch_id)
);
GO

CREATE TABLE catalogo.area (
    area_id                  INT IDENTITY(1,1) PRIMARY KEY,
    codigo                   NVARCHAR(20) NOT NULL,
    nombre_area              NVARCHAR(100) NOT NULL,
    edificio                 NVARCHAR(50) NULL,
    piso                     INT NULL,
    capacidad_camas          INT NULL,
    es_critica               BIT NOT NULL DEFAULT 0,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    source_system            NVARCHAR(100) NULL,
    source_record_id         NVARCHAR(100) NULL,
    ingestion_batch_id       UNIQUEIDENTIFIER NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT UQ_area_codigo UNIQUE (codigo),
    CONSTRAINT UQ_area_nombre UNIQUE (nombre_area),
    CONSTRAINT FK_area_batch
        FOREIGN KEY (ingestion_batch_id) REFERENCES meta.ingestion_batch(ingestion_batch_id)
);
GO

CREATE TABLE catalogo.tipo_cama (
    tipo_cama_id             INT IDENTITY(1,1) PRIMARY KEY,
    codigo                   NVARCHAR(20) NOT NULL,
    nombre                   NVARCHAR(50) NOT NULL,
    descripcion              NVARCHAR(200) NULL,
    requiere_monitoreo       BIT NOT NULL DEFAULT 0,
    costo_dia_base           DECIMAL(12,2) NULL,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    source_system            NVARCHAR(100) NULL,
    source_record_id         NVARCHAR(100) NULL,
    ingestion_batch_id       UNIQUEIDENTIFIER NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT UQ_tipo_cama_codigo UNIQUE (codigo),
    CONSTRAINT UQ_tipo_cama_nombre UNIQUE (nombre),
    CONSTRAINT FK_tipo_cama_batch
        FOREIGN KEY (ingestion_batch_id) REFERENCES meta.ingestion_batch(ingestion_batch_id)
);
GO

CREATE TABLE catalogo.estado_cita (
    estado_cita_id           INT IDENTITY(1,1) PRIMARY KEY,
    codigo                   NVARCHAR(20) NOT NULL,
    nombre                   NVARCHAR(50) NOT NULL,
    descripcion              NVARCHAR(200) NULL,
    orden_visual             INT NOT NULL DEFAULT 1,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    row_ver                  ROWVERSION,
    CONSTRAINT UQ_estado_cita_codigo UNIQUE (codigo),
    CONSTRAINT UQ_estado_cita_nombre UNIQUE (nombre)
);
GO

CREATE TABLE catalogo.tipo_consulta (
    tipo_consulta_id         INT IDENTITY(1,1) PRIMARY KEY,
    codigo                   NVARCHAR(20) NOT NULL,
    nombre                   NVARCHAR(50) NOT NULL,
    descripcion              NVARCHAR(200) NULL,
    requiere_cita_previa     BIT NOT NULL DEFAULT 1,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    row_ver                  ROWVERSION,
    CONSTRAINT UQ_tipo_consulta_codigo UNIQUE (codigo),
    CONSTRAINT UQ_tipo_consulta_nombre UNIQUE (nombre)
);
GO

CREATE TABLE catalogo.estado_hospitalizacion (
    estado_hospitalizacion_id INT IDENTITY(1,1) PRIMARY KEY,
    codigo                    NVARCHAR(20) NOT NULL,
    nombre                    NVARCHAR(50) NOT NULL,
    descripcion               NVARCHAR(200) NULL,
    es_estado_final           BIT NOT NULL DEFAULT 0,
    is_active                 BIT NOT NULL DEFAULT 1,
    created_at                DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    row_ver                   ROWVERSION,
    CONSTRAINT UQ_estado_hosp_codigo UNIQUE (codigo),
    CONSTRAINT UQ_estado_hosp_nombre UNIQUE (nombre)
);
GO

CREATE TABLE catalogo.estado_pago (
    estado_pago_id           INT IDENTITY(1,1) PRIMARY KEY,
    codigo                   NVARCHAR(20) NOT NULL,
    nombre                   NVARCHAR(50) NOT NULL,
    descripcion              NVARCHAR(200) NULL,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    row_ver                  ROWVERSION,
    CONSTRAINT UQ_estado_pago_codigo UNIQUE (codigo),
    CONSTRAINT UQ_estado_pago_nombre UNIQUE (nombre)
);
GO

CREATE TABLE catalogo.metodo_pago (
    metodo_pago_id           INT IDENTITY(1,1) PRIMARY KEY,
    codigo                   NVARCHAR(20) NOT NULL,
    nombre                   NVARCHAR(50) NOT NULL,
    descripcion              NVARCHAR(200) NULL,
    requiere_referencia      BIT NOT NULL DEFAULT 0,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    row_ver                  ROWVERSION,
    CONSTRAINT UQ_metodo_pago_codigo UNIQUE (codigo),
    CONSTRAINT UQ_metodo_pago_nombre UNIQUE (nombre)
);
GO

CREATE TABLE catalogo.medicamento (
    medicamento_id           INT IDENTITY(1,1) PRIMARY KEY,
    codigo                   NVARCHAR(30) NOT NULL,
    nombre_comercial         NVARCHAR(150) NOT NULL,
    nombre_generico          NVARCHAR(150) NOT NULL,
    presentacion             NVARCHAR(100) NULL,
    concentracion            NVARCHAR(100) NULL,
    unidad_medida            NVARCHAR(50) NULL,
    via_administracion       NVARCHAR(50) NULL,
    stock_actual             DECIMAL(12,2) NOT NULL DEFAULT 0,
    stock_minimo             DECIMAL(12,2) NOT NULL DEFAULT 0,
    precio_unitario          DECIMAL(12,2) NULL,
    controla_lote            BIT NOT NULL DEFAULT 0,
    requiere_receta          BIT NOT NULL DEFAULT 1,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    source_system            NVARCHAR(100) NULL,
    source_record_id         NVARCHAR(100) NULL,
    ingestion_batch_id       UNIQUEIDENTIFIER NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT UQ_medicamento_codigo UNIQUE (codigo),
    CONSTRAINT FK_medicamento_batch
        FOREIGN KEY (ingestion_batch_id) REFERENCES meta.ingestion_batch(ingestion_batch_id)
);
GO

CREATE TABLE catalogo.diagnostico_cie10 (
    diagnostico_id           INT IDENTITY(1,1) PRIMARY KEY,
    codigo_cie10             NVARCHAR(10) NOT NULL,
    descripcion              NVARCHAR(300) NOT NULL,
    categoria                NVARCHAR(100) NULL,
    subcategoria             NVARCHAR(100) NULL,
    es_cronico               BIT NOT NULL DEFAULT 0,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    source_system            NVARCHAR(100) NULL,
    source_record_id         NVARCHAR(100) NULL,
    ingestion_batch_id       UNIQUEIDENTIFIER NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT UQ_diagnostico_cie10 UNIQUE (codigo_cie10),
    CONSTRAINT FK_diagnostico_batch
        FOREIGN KEY (ingestion_batch_id) REFERENCES meta.ingestion_batch(ingestion_batch_id)
);
GO

CREATE TABLE catalogo.procedimiento (
    procedimiento_id         INT IDENTITY(1,1) PRIMARY KEY,
    codigo                   NVARCHAR(20) NOT NULL,
    nombre                   NVARCHAR(200) NOT NULL,
    categoria                NVARCHAR(100) NULL,
    costo_base               DECIMAL(12,2) NULL,
    duracion_estimada_min    INT NULL,
    requiere_quirofano       BIT NOT NULL DEFAULT 0,
    requiere_anestesia       BIT NOT NULL DEFAULT 0,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    source_system            NVARCHAR(100) NULL,
    source_record_id         NVARCHAR(100) NULL,
    ingestion_batch_id       UNIQUEIDENTIFIER NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT UQ_procedimiento_codigo UNIQUE (codigo),
    CONSTRAINT FK_procedimiento_batch
        FOREIGN KEY (ingestion_batch_id) REFERENCES meta.ingestion_batch(ingestion_batch_id)
);
GO

CREATE TABLE catalogo.tipo_estudio_lab (
    tipo_estudio_lab_id      INT IDENTITY(1,1) PRIMARY KEY,
    codigo                   NVARCHAR(20) NOT NULL,
    nombre                   NVARCHAR(100) NOT NULL,
    categoria                NVARCHAR(100) NULL,
    unidad_default           NVARCHAR(50) NULL,
    valor_ref_default        NVARCHAR(100) NULL,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    row_ver                  ROWVERSION,
    CONSTRAINT UQ_tipo_estudio_lab_codigo UNIQUE (codigo),
    CONSTRAINT UQ_tipo_estudio_lab_nombre UNIQUE (nombre)
);
GO

CREATE TABLE catalogo.aseguradora (
    aseguradora_id           INT IDENTITY(1,1) PRIMARY KEY,
    codigo                   NVARCHAR(20) NOT NULL,
    nombre                   NVARCHAR(150) NOT NULL,
    tipo_plan                NVARCHAR(100) NULL,
    telefono                 NVARCHAR(20) NULL,
    email                    NVARCHAR(150) NULL,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    row_ver                  ROWVERSION,
    CONSTRAINT UQ_aseguradora_codigo UNIQUE (codigo),
    CONSTRAINT UQ_aseguradora_nombre UNIQUE (nombre)
);
GO

/* =========================================================
   CORE
   ========================================================= */

CREATE TABLE core.paciente (
    paciente_id              INT IDENTITY(1,1) PRIMARY KEY,
    mrn                      NVARCHAR(30) NOT NULL,
    nombre                   NVARCHAR(100) NOT NULL,
    apellido_paterno         NVARCHAR(100) NOT NULL,
    apellido_materno         NVARCHAR(100) NULL,
    fecha_nacimiento         DATE NOT NULL,
    sexo                     NCHAR(1) NOT NULL,
    tipo_sangre_id           INT NULL,
    curp                     NVARCHAR(18) NULL,
    rfc                      NVARCHAR(13) NULL,
    telefono                 NVARCHAR(20) NULL,
    email                    NVARCHAR(150) NULL,
    direccion                NVARCHAR(300) NULL,
    ciudad                   NVARCHAR(100) NULL,
    estado                   NVARCHAR(100) NULL,
    codigo_postal            NVARCHAR(10) NULL,
    aseguradora_id           INT NULL,
    numero_poliza            NVARCHAR(50) NULL,
    fecha_registro           DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    alergias                 NVARCHAR(500) NULL,
    observaciones            NVARCHAR(500) NULL,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    created_by               SYSNAME NOT NULL DEFAULT SUSER_SNAME(),
    updated_by               SYSNAME NULL,
    source_system            NVARCHAR(100) NULL,
    source_record_id         NVARCHAR(100) NULL,
    ingestion_batch_id       UNIQUEIDENTIFIER NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT UQ_paciente_mrn UNIQUE (mrn),
    CONSTRAINT CK_paciente_sexo CHECK (sexo IN (N'M', N'F', N'O')),
    CONSTRAINT FK_paciente_tipo_sangre
        FOREIGN KEY (tipo_sangre_id) REFERENCES catalogo.tipo_sangre(tipo_sangre_id),
    CONSTRAINT FK_paciente_aseguradora
        FOREIGN KEY (aseguradora_id) REFERENCES catalogo.aseguradora(aseguradora_id),
    CONSTRAINT FK_paciente_batch
        FOREIGN KEY (ingestion_batch_id) REFERENCES meta.ingestion_batch(ingestion_batch_id)
);
GO

CREATE UNIQUE INDEX IXU_paciente_curp
ON core.paciente(curp)
WHERE curp IS NOT NULL;
GO

CREATE TABLE core.paciente_contacto_emergencia (
    contacto_emergencia_id   INT IDENTITY(1,1) PRIMARY KEY,
    paciente_id              INT NOT NULL,
    nombre_completo          NVARCHAR(200) NOT NULL,
    parentesco               NVARCHAR(50) NOT NULL,
    telefono_principal       NVARCHAR(20) NOT NULL,
    telefono_alterno         NVARCHAR(20) NULL,
    direccion                NVARCHAR(300) NULL,
    es_contacto_principal    BIT NOT NULL DEFAULT 1,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT FK_contacto_paciente
        FOREIGN KEY (paciente_id) REFERENCES core.paciente(paciente_id)
);
GO

CREATE TABLE core.medico (
    medico_id                INT IDENTITY(1,1) PRIMARY KEY,
    codigo_empleado          NVARCHAR(30) NOT NULL,
    nombre                   NVARCHAR(100) NOT NULL,
    apellido_paterno         NVARCHAR(100) NOT NULL,
    apellido_materno         NVARCHAR(100) NULL,
    cedula_prof              NVARCHAR(20) NOT NULL,
    especialidad_id          INT NOT NULL,
    telefono                 NVARCHAR(20) NULL,
    email                    NVARCHAR(150) NULL,
    fecha_ingreso            DATE NOT NULL DEFAULT CAST(SYSUTCDATETIME() AS DATE),
    tipo_contrato            NVARCHAR(50) NULL,
    turno_preferente         NVARCHAR(20) NULL,
    salario_mensual          DECIMAL(12,2) NULL,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    source_system            NVARCHAR(100) NULL,
    source_record_id         NVARCHAR(100) NULL,
    ingestion_batch_id       UNIQUEIDENTIFIER NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT UQ_medico_codigo_empleado UNIQUE (codigo_empleado),
    CONSTRAINT UQ_medico_cedula UNIQUE (cedula_prof),
    CONSTRAINT FK_medico_especialidad
        FOREIGN KEY (especialidad_id) REFERENCES catalogo.especialidad(especialidad_id),
    CONSTRAINT FK_medico_batch
        FOREIGN KEY (ingestion_batch_id) REFERENCES meta.ingestion_batch(ingestion_batch_id)
);
GO

CREATE TABLE core.enfermero (
    enfermero_id             INT IDENTITY(1,1) PRIMARY KEY,
    codigo_empleado          NVARCHAR(30) NOT NULL,
    nombre                   NVARCHAR(100) NOT NULL,
    apellido_paterno         NVARCHAR(100) NOT NULL,
    apellido_materno         NVARCHAR(100) NULL,
    area_id                  INT NOT NULL,
    turno                    NVARCHAR(20) NOT NULL,
    cedula_prof              NVARCHAR(20) NULL,
    telefono                 NVARCHAR(20) NULL,
    email                    NVARCHAR(150) NULL,
    fecha_ingreso            DATE NOT NULL DEFAULT CAST(SYSUTCDATETIME() AS DATE),
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    source_system            NVARCHAR(100) NULL,
    source_record_id         NVARCHAR(100) NULL,
    ingestion_batch_id       UNIQUEIDENTIFIER NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT UQ_enfermero_codigo_empleado UNIQUE (codigo_empleado),
    CONSTRAINT CK_enfermero_turno CHECK (turno IN (N'MATUTINO', N'VESPERTINO', N'NOCTURNO')),
    CONSTRAINT FK_enfermero_area
        FOREIGN KEY (area_id) REFERENCES catalogo.area(area_id),
    CONSTRAINT FK_enfermero_batch
        FOREIGN KEY (ingestion_batch_id) REFERENCES meta.ingestion_batch(ingestion_batch_id)
);
GO

CREATE TABLE core.cama (
    cama_id                  INT IDENTITY(1,1) PRIMARY KEY,
    codigo_cama              NVARCHAR(30) NOT NULL,
    numero_cama              NVARCHAR(20) NOT NULL,
    area_id                  INT NOT NULL,
    tipo_cama_id             INT NOT NULL,
    sexo_permitido           NCHAR(1) NULL,
    es_aislamiento           BIT NOT NULL DEFAULT 0,
    tiene_monitoreo          BIT NOT NULL DEFAULT 0,
    disponible               BIT NOT NULL DEFAULT 1,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    source_system            NVARCHAR(100) NULL,
    source_record_id         NVARCHAR(100) NULL,
    ingestion_batch_id       UNIQUEIDENTIFIER NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT UQ_cama_codigo UNIQUE (codigo_cama),
    CONSTRAINT UQ_cama_numero_area UNIQUE (area_id, numero_cama),
    CONSTRAINT CK_cama_sexo CHECK (sexo_permitido IN (N'M', N'F', N'O') OR sexo_permitido IS NULL),
    CONSTRAINT FK_cama_area
        FOREIGN KEY (area_id) REFERENCES catalogo.area(area_id),
    CONSTRAINT FK_cama_tipo
        FOREIGN KEY (tipo_cama_id) REFERENCES catalogo.tipo_cama(tipo_cama_id),
    CONSTRAINT FK_cama_batch
        FOREIGN KEY (ingestion_batch_id) REFERENCES meta.ingestion_batch(ingestion_batch_id)
);
GO

/* =========================================================
   CLINICA
   ========================================================= */

CREATE TABLE clinica.cita (
    cita_id                  INT IDENTITY(1,1) PRIMARY KEY,
    paciente_id              INT NOT NULL,
    medico_id                INT NOT NULL,
    area_id                  INT NOT NULL,
    tipo_consulta_id         INT NOT NULL,
    estado_cita_id           INT NOT NULL,
    fecha_hora_programada    DATETIME2(0) NOT NULL,
    fecha_hora_llegada       DATETIME2(0) NULL,
    fecha_hora_atencion      DATETIME2(0) NULL,
    motivo                   NVARCHAR(500) NULL,
    canal_agendamiento       NVARCHAR(50) NULL,
    prioridad                NVARCHAR(20) NULL,
    observaciones            NVARCHAR(500) NULL,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    created_by               SYSNAME NOT NULL DEFAULT SUSER_SNAME(),
    updated_by               SYSNAME NULL,
    source_system            NVARCHAR(100) NULL,
    source_record_id         NVARCHAR(100) NULL,
    ingestion_batch_id       UNIQUEIDENTIFIER NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT FK_cita_paciente
        FOREIGN KEY (paciente_id) REFERENCES core.paciente(paciente_id),
    CONSTRAINT FK_cita_medico
        FOREIGN KEY (medico_id) REFERENCES core.medico(medico_id),
    CONSTRAINT FK_cita_area
        FOREIGN KEY (area_id) REFERENCES catalogo.area(area_id),
    CONSTRAINT FK_cita_tipo_consulta
        FOREIGN KEY (tipo_consulta_id) REFERENCES catalogo.tipo_consulta(tipo_consulta_id),
    CONSTRAINT FK_cita_estado
        FOREIGN KEY (estado_cita_id) REFERENCES catalogo.estado_cita(estado_cita_id),
    CONSTRAINT FK_cita_batch
        FOREIGN KEY (ingestion_batch_id) REFERENCES meta.ingestion_batch(ingestion_batch_id)
);
GO

CREATE TABLE clinica.consulta (
    consulta_id              INT IDENTITY(1,1) PRIMARY KEY,
    cita_id                  INT NULL,
    paciente_id              INT NOT NULL,
    medico_id                INT NOT NULL,
    area_id                  INT NOT NULL,
    tipo_consulta_id         INT NOT NULL,
    fecha_consulta           DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    triage_nivel             INT NULL,
    peso_kg                  DECIMAL(6,2) NULL,
    talla_cm                 DECIMAL(6,2) NULL,
    imc                      DECIMAL(6,2) NULL,
    temperatura              DECIMAL(4,1) NULL,
    presion_sistolica        INT NULL,
    presion_diastolica       INT NULL,
    frecuencia_cardiaca      INT NULL,
    saturacion_o2            DECIMAL(5,2) NULL,
    motivo                   NVARCHAR(500) NULL,
    notas_clinicas           NVARCHAR(MAX) NULL,
    plan_tratamiento         NVARCHAR(MAX) NULL,
    requiere_hospitalizacion BIT NOT NULL DEFAULT 0,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    created_by               SYSNAME NOT NULL DEFAULT SUSER_SNAME(),
    updated_by               SYSNAME NULL,
    source_system            NVARCHAR(100) NULL,
    source_record_id         NVARCHAR(100) NULL,
    ingestion_batch_id       UNIQUEIDENTIFIER NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT FK_consulta_cita
        FOREIGN KEY (cita_id) REFERENCES clinica.cita(cita_id),
    CONSTRAINT FK_consulta_paciente
        FOREIGN KEY (paciente_id) REFERENCES core.paciente(paciente_id),
    CONSTRAINT FK_consulta_medico
        FOREIGN KEY (medico_id) REFERENCES core.medico(medico_id),
    CONSTRAINT FK_consulta_area
        FOREIGN KEY (area_id) REFERENCES catalogo.area(area_id),
    CONSTRAINT FK_consulta_tipo
        FOREIGN KEY (tipo_consulta_id) REFERENCES catalogo.tipo_consulta(tipo_consulta_id),
    CONSTRAINT FK_consulta_batch
        FOREIGN KEY (ingestion_batch_id) REFERENCES meta.ingestion_batch(ingestion_batch_id)
);
GO

CREATE TABLE clinica.diagnostico_paciente (
    diagnostico_paciente_id  INT IDENTITY(1,1) PRIMARY KEY,
    consulta_id              INT NOT NULL,
    diagnostico_id           INT NOT NULL,
    tipo_dx                  NVARCHAR(20) NOT NULL DEFAULT N'PRIMARIO',
    es_confirmado            BIT NOT NULL DEFAULT 0,
    fecha_diagnostico        DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    observaciones            NVARCHAR(500) NULL,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT CK_diagnostico_paciente_tipo
        CHECK (tipo_dx IN (N'PRIMARIO', N'SECUNDARIO', N'PRESUNTIVO')),
    CONSTRAINT FK_dx_paciente_consulta
        FOREIGN KEY (consulta_id) REFERENCES clinica.consulta(consulta_id),
    CONSTRAINT FK_dx_paciente_catalogo
        FOREIGN KEY (diagnostico_id) REFERENCES catalogo.diagnostico_cie10(diagnostico_id)
);
GO

CREATE TABLE clinica.receta (
    receta_id                INT IDENTITY(1,1) PRIMARY KEY,
    consulta_id              INT NOT NULL,
    medicamento_id           INT NOT NULL,
    dosis                    NVARCHAR(100) NOT NULL,
    frecuencia               NVARCHAR(100) NOT NULL,
    duracion_dias            INT NULL,
    via_administracion       NVARCHAR(50) NULL,
    indicaciones             NVARCHAR(500) NULL,
    surtida                  BIT NOT NULL DEFAULT 0,
    fecha_prescripcion       DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT FK_receta_consulta
        FOREIGN KEY (consulta_id) REFERENCES clinica.consulta(consulta_id),
    CONSTRAINT FK_receta_medicamento
        FOREIGN KEY (medicamento_id) REFERENCES catalogo.medicamento(medicamento_id)
);
GO

CREATE TABLE clinica.hospitalizacion (
    hospitalizacion_id       INT IDENTITY(1,1) PRIMARY KEY,
    paciente_id              INT NOT NULL,
    cama_id                  INT NOT NULL,
    medico_responsable_id    INT NOT NULL,
    consulta_origen_id       INT NULL,
    area_ingreso_id          INT NOT NULL,
    estado_hospitalizacion_id INT NOT NULL,
    fecha_ingreso            DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    fecha_egreso             DATETIME2(0) NULL,
    motivo_ingreso           NVARCHAR(500) NULL,
    diagnostico_ingreso      NVARCHAR(500) NULL,
    diagnostico_egreso       NVARCHAR(500) NULL,
    dias_estancia_estimados  INT NULL,
    observaciones            NVARCHAR(1000) NULL,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    created_by               SYSNAME NOT NULL DEFAULT SUSER_SNAME(),
    updated_by               SYSNAME NULL,
    source_system            NVARCHAR(100) NULL,
    source_record_id         NVARCHAR(100) NULL,
    ingestion_batch_id       UNIQUEIDENTIFIER NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT FK_hosp_paciente
        FOREIGN KEY (paciente_id) REFERENCES core.paciente(paciente_id),
    CONSTRAINT FK_hosp_cama
        FOREIGN KEY (cama_id) REFERENCES core.cama(cama_id),
    CONSTRAINT FK_hosp_medico
        FOREIGN KEY (medico_responsable_id) REFERENCES core.medico(medico_id),
    CONSTRAINT FK_hosp_consulta
        FOREIGN KEY (consulta_origen_id) REFERENCES clinica.consulta(consulta_id),
    CONSTRAINT FK_hosp_area
        FOREIGN KEY (area_ingreso_id) REFERENCES catalogo.area(area_id),
    CONSTRAINT FK_hosp_estado
        FOREIGN KEY (estado_hospitalizacion_id) REFERENCES catalogo.estado_hospitalizacion(estado_hospitalizacion_id),
    CONSTRAINT FK_hosp_batch
        FOREIGN KEY (ingestion_batch_id) REFERENCES meta.ingestion_batch(ingestion_batch_id)
);
GO

CREATE TABLE clinica.cirugia (
    cirugia_id               INT IDENTITY(1,1) PRIMARY KEY,
    hospitalizacion_id       INT NOT NULL,
    procedimiento_id         INT NOT NULL,
    medico_cirujano_id       INT NOT NULL,
    area_id                  INT NOT NULL,
    fecha_cirugia            DATETIME2(0) NOT NULL,
    duracion_real_min        INT NULL,
    resultado                NVARCHAR(50) NULL,
    tipo_anestesia           NVARCHAR(100) NULL,
    costo_real               DECIMAL(12,2) NULL,
    notas                    NVARCHAR(1000) NULL,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    source_system            NVARCHAR(100) NULL,
    source_record_id         NVARCHAR(100) NULL,
    ingestion_batch_id       UNIQUEIDENTIFIER NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT FK_cirugia_hosp
        FOREIGN KEY (hospitalizacion_id) REFERENCES clinica.hospitalizacion(hospitalizacion_id),
    CONSTRAINT FK_cirugia_proc
        FOREIGN KEY (procedimiento_id) REFERENCES catalogo.procedimiento(procedimiento_id),
    CONSTRAINT FK_cirugia_medico
        FOREIGN KEY (medico_cirujano_id) REFERENCES core.medico(medico_id),
    CONSTRAINT FK_cirugia_area
        FOREIGN KEY (area_id) REFERENCES catalogo.area(area_id),
    CONSTRAINT FK_cirugia_batch
        FOREIGN KEY (ingestion_batch_id) REFERENCES meta.ingestion_batch(ingestion_batch_id)
);
GO

CREATE TABLE clinica.signos_vitales (
    signos_vitales_id        INT IDENTITY(1,1) PRIMARY KEY,
    hospitalizacion_id       INT NOT NULL,
    enfermero_id             INT NOT NULL,
    fecha_registro           DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    temperatura              DECIMAL(4,1) NULL,
    presion_sistolica        INT NULL,
    presion_diastolica       INT NULL,
    frecuencia_cardiaca      INT NULL,
    frecuencia_respiratoria  INT NULL,
    saturacion_o2            DECIMAL(5,2) NULL,
    glucosa                  DECIMAL(8,2) NULL,
    peso_kg                  DECIMAL(6,2) NULL,
    talla_cm                 DECIMAL(6,2) NULL,
    dolor_escala             INT NULL,
    observaciones            NVARCHAR(500) NULL,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT CK_sv_dolor CHECK (dolor_escala BETWEEN 0 AND 10 OR dolor_escala IS NULL),
    CONSTRAINT FK_sv_hosp
        FOREIGN KEY (hospitalizacion_id) REFERENCES clinica.hospitalizacion(hospitalizacion_id),
    CONSTRAINT FK_sv_enfermero
        FOREIGN KEY (enfermero_id) REFERENCES core.enfermero(enfermero_id)
);
GO

CREATE TABLE clinica.orden_laboratorio (
    orden_lab_id             INT IDENTITY(1,1) PRIMARY KEY,
    consulta_id              INT NULL,
    hospitalizacion_id       INT NULL,
    paciente_id              INT NOT NULL,
    medico_solicitante_id    INT NOT NULL,
    tipo_estudio_lab_id      INT NOT NULL,
    fecha_solicitud          DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    prioridad                NVARCHAR(20) NULL,
    estado_orden             NVARCHAR(30) NOT NULL DEFAULT N'SOLICITADA',
    indicaciones             NVARCHAR(500) NULL,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    source_system            NVARCHAR(100) NULL,
    source_record_id         NVARCHAR(100) NULL,
    ingestion_batch_id       UNIQUEIDENTIFIER NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT CK_orden_lab_origen
        CHECK (consulta_id IS NOT NULL OR hospitalizacion_id IS NOT NULL),
    CONSTRAINT FK_orden_lab_consulta
        FOREIGN KEY (consulta_id) REFERENCES clinica.consulta(consulta_id),
    CONSTRAINT FK_orden_lab_hosp
        FOREIGN KEY (hospitalizacion_id) REFERENCES clinica.hospitalizacion(hospitalizacion_id),
    CONSTRAINT FK_orden_lab_paciente
        FOREIGN KEY (paciente_id) REFERENCES core.paciente(paciente_id),
    CONSTRAINT FK_orden_lab_medico
        FOREIGN KEY (medico_solicitante_id) REFERENCES core.medico(medico_id),
    CONSTRAINT FK_orden_lab_tipo
        FOREIGN KEY (tipo_estudio_lab_id) REFERENCES catalogo.tipo_estudio_lab(tipo_estudio_lab_id),
    CONSTRAINT FK_orden_lab_batch
        FOREIGN KEY (ingestion_batch_id) REFERENCES meta.ingestion_batch(ingestion_batch_id)
);
GO

CREATE TABLE clinica.resultado_laboratorio (
    resultado_lab_id         INT IDENTITY(1,1) PRIMARY KEY,
    orden_lab_id             INT NOT NULL,
    fecha_resultado          DATETIME2(0) NULL,
    resultado_texto          NVARCHAR(1000) NULL,
    resultado_num            DECIMAL(14,4) NULL,
    unidad                   NVARCHAR(50) NULL,
    valor_referencia         NVARCHAR(100) NULL,
    anormal                  BIT NOT NULL DEFAULT 0,
    validado_por             NVARCHAR(150) NULL,
    validado_at              DATETIME2(0) NULL,
    estatus_resultado        NVARCHAR(30) NOT NULL DEFAULT N'PRELIMINAR',
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT FK_resultado_lab_orden
        FOREIGN KEY (orden_lab_id) REFERENCES clinica.orden_laboratorio(orden_lab_id)
);
GO

CREATE TABLE clinica.traslado_cama (
    traslado_cama_id         INT IDENTITY(1,1) PRIMARY KEY,
    hospitalizacion_id       INT NOT NULL,
    cama_origen_id           INT NOT NULL,
    cama_destino_id          INT NOT NULL,
    fecha_traslado           DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    motivo                   NVARCHAR(500) NULL,
    autorizado_por_medico_id INT NULL,
    observaciones            NVARCHAR(500) NULL,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    row_ver                  ROWVERSION,
    CONSTRAINT FK_traslado_hosp
        FOREIGN KEY (hospitalizacion_id) REFERENCES clinica.hospitalizacion(hospitalizacion_id),
    CONSTRAINT FK_traslado_cama_origen
        FOREIGN KEY (cama_origen_id) REFERENCES core.cama(cama_id),
    CONSTRAINT FK_traslado_cama_destino
        FOREIGN KEY (cama_destino_id) REFERENCES core.cama(cama_id),
    CONSTRAINT FK_traslado_medico
        FOREIGN KEY (autorizado_por_medico_id) REFERENCES core.medico(medico_id)
);
GO

CREATE TABLE clinica.administracion_medicamento (
    administracion_medicamento_id INT IDENTITY(1,1) PRIMARY KEY,
    hospitalizacion_id            INT NOT NULL,
    receta_id                     INT NULL,
    medicamento_id                INT NOT NULL,
    enfermero_id                  INT NOT NULL,
    fecha_administracion          DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    dosis_administrada            NVARCHAR(100) NOT NULL,
    via_administracion            NVARCHAR(50) NULL,
    observaciones                 NVARCHAR(500) NULL,
    reaccion_adversa              BIT NOT NULL DEFAULT 0,
    is_active                     BIT NOT NULL DEFAULT 1,
    created_at                    DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    row_ver                       ROWVERSION,
    CONSTRAINT FK_admin_med_hosp
        FOREIGN KEY (hospitalizacion_id) REFERENCES clinica.hospitalizacion(hospitalizacion_id),
    CONSTRAINT FK_admin_med_receta
        FOREIGN KEY (receta_id) REFERENCES clinica.receta(receta_id),
    CONSTRAINT FK_admin_med_medicamento
        FOREIGN KEY (medicamento_id) REFERENCES catalogo.medicamento(medicamento_id),
    CONSTRAINT FK_admin_med_enfermero
        FOREIGN KEY (enfermero_id) REFERENCES core.enfermero(enfermero_id)
);
GO

/* =========================================================
   BILLING
   ========================================================= */

CREATE TABLE billing.factura (
    factura_id               INT IDENTITY(1,1) PRIMARY KEY,
    folio_factura            NVARCHAR(30) NOT NULL,
    paciente_id              INT NOT NULL,
    hospitalizacion_id       INT NULL,
    consulta_id              INT NULL,
    fecha_emision            DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    subtotal                 DECIMAL(14,2) NOT NULL DEFAULT 0,
    iva                      DECIMAL(14,2) NOT NULL DEFAULT 0,
    descuento                DECIMAL(14,2) NOT NULL DEFAULT 0,
    total                    DECIMAL(14,2) NOT NULL DEFAULT 0,
    estado_pago_id           INT NOT NULL,
    metodo_pago_id           INT NULL,
    referencia_pago          NVARCHAR(100) NULL,
    observaciones            NVARCHAR(500) NULL,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    source_system            NVARCHAR(100) NULL,
    source_record_id         NVARCHAR(100) NULL,
    ingestion_batch_id       UNIQUEIDENTIFIER NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT UQ_factura_folio UNIQUE (folio_factura),
    CONSTRAINT FK_factura_paciente
        FOREIGN KEY (paciente_id) REFERENCES core.paciente(paciente_id),
    CONSTRAINT FK_factura_hosp
        FOREIGN KEY (hospitalizacion_id) REFERENCES clinica.hospitalizacion(hospitalizacion_id),
    CONSTRAINT FK_factura_consulta
        FOREIGN KEY (consulta_id) REFERENCES clinica.consulta(consulta_id),
    CONSTRAINT FK_factura_estado_pago
        FOREIGN KEY (estado_pago_id) REFERENCES catalogo.estado_pago(estado_pago_id),
    CONSTRAINT FK_factura_metodo_pago
        FOREIGN KEY (metodo_pago_id) REFERENCES catalogo.metodo_pago(metodo_pago_id),
    CONSTRAINT FK_factura_batch
        FOREIGN KEY (ingestion_batch_id) REFERENCES meta.ingestion_batch(ingestion_batch_id)
);
GO

CREATE TABLE billing.detalle_factura (
    detalle_factura_id       INT IDENTITY(1,1) PRIMARY KEY,
    factura_id               INT NOT NULL,
    renglon_numero           INT NOT NULL,
    concepto                 NVARCHAR(200) NOT NULL,
    procedimiento_id         INT NULL,
    medicamento_id           INT NULL,
    cantidad                 DECIMAL(12,2) NOT NULL DEFAULT 1,
    precio_unitario          DECIMAL(14,2) NOT NULL,
    porcentaje_descuento     DECIMAL(5,2) NOT NULL DEFAULT 0,
    importe                  DECIMAL(14,2) NOT NULL,
    origen_tabla             NVARCHAR(100) NULL,
    origen_id                NVARCHAR(100) NULL,
    is_active                BIT NOT NULL DEFAULT 1,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at               DATETIME2(0) NULL,
    row_ver                  ROWVERSION,
    CONSTRAINT UQ_detalle_factura_renglon UNIQUE (factura_id, renglon_numero),
    CONSTRAINT FK_detalle_factura_factura
        FOREIGN KEY (factura_id) REFERENCES billing.factura(factura_id),
    CONSTRAINT FK_detalle_factura_proc
        FOREIGN KEY (procedimiento_id) REFERENCES catalogo.procedimiento(procedimiento_id),
    CONSTRAINT FK_detalle_factura_med
        FOREIGN KEY (medicamento_id) REFERENCES catalogo.medicamento(medicamento_id)
);
GO

CREATE TABLE billing.pago (
    pago_id                  INT IDENTITY(1,1) PRIMARY KEY,
    factura_id               INT NOT NULL,
    metodo_pago_id           INT NOT NULL,
    fecha_pago               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    monto                    DECIMAL(14,2) NOT NULL,
    moneda                   NCHAR(3) NOT NULL DEFAULT N'MXN',
    referencia_operacion     NVARCHAR(100) NULL,
    confirmado               BIT NOT NULL DEFAULT 1,
    recibido_por             NVARCHAR(150) NULL,
    observaciones            NVARCHAR(500) NULL,
    created_at               DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    row_ver                  ROWVERSION,
    CONSTRAINT FK_pago_factura
        FOREIGN KEY (factura_id) REFERENCES billing.factura(factura_id),
    CONSTRAINT FK_pago_metodo
        FOREIGN KEY (metodo_pago_id) REFERENCES catalogo.metodo_pago(metodo_pago_id)
);
GO

/* =========================================================
   INDICES DE APOYO
   ========================================================= */

CREATE INDEX IX_consulta_paciente_fecha
ON clinica.consulta(paciente_id, fecha_consulta DESC);
GO

CREATE INDEX IX_consulta_medico_fecha
ON clinica.consulta(medico_id, fecha_consulta DESC);
GO

CREATE INDEX IX_hospitalizacion_paciente_fecha
ON clinica.hospitalizacion(paciente_id, fecha_ingreso DESC);
GO

CREATE INDEX IX_hospitalizacion_cama
ON clinica.hospitalizacion(cama_id);
GO

CREATE INDEX IX_signos_vitales_hosp_fecha
ON clinica.signos_vitales(hospitalizacion_id, fecha_registro DESC);
GO

CREATE INDEX IX_orden_lab_paciente_fecha
ON clinica.orden_laboratorio(paciente_id, fecha_solicitud DESC);
GO

CREATE INDEX IX_resultado_lab_orden
ON clinica.resultado_laboratorio(orden_lab_id);
GO

CREATE INDEX IX_factura_paciente_fecha
ON billing.factura(paciente_id, fecha_emision DESC);
GO

CREATE INDEX IX_detalle_factura_factura
ON billing.detalle_factura(factura_id);
GO

/* =========================================================
   VISTAS ANALYTICS PARA LINAGE
   ========================================================= */

CREATE OR ALTER VIEW analytics.vw_resumen_paciente
AS
SELECT
    p.paciente_id,
    p.mrn,
    CONCAT(p.nombre, N' ', p.apellido_paterno, N' ', ISNULL(p.apellido_materno, N'')) AS nombre_completo,
    p.fecha_nacimiento,
    DATEDIFF(YEAR, p.fecha_nacimiento, CAST(SYSUTCDATETIME() AS DATE))
      - CASE
            WHEN DATEADD(YEAR, DATEDIFF(YEAR, p.fecha_nacimiento, CAST(SYSUTCDATETIME() AS DATE)), p.fecha_nacimiento)
                 > CAST(SYSUTCDATETIME() AS DATE)
            THEN 1 ELSE 0
        END AS edad,
    p.sexo,
    ts.tipo AS tipo_sangre,
    a.nombre AS aseguradora,
    COUNT(DISTINCT c.consulta_id) AS total_consultas,
    COUNT(DISTINCT h.hospitalizacion_id) AS total_hospitalizaciones,
    COUNT(DISTINCT o.orden_lab_id) AS total_ordenes_lab,
    COUNT(DISTINCT f.factura_id) AS total_facturas,
    MAX(c.fecha_consulta) AS ultima_consulta,
    MAX(h.fecha_ingreso) AS ultima_hospitalizacion
FROM core.paciente p
LEFT JOIN catalogo.tipo_sangre ts
    ON p.tipo_sangre_id = ts.tipo_sangre_id
LEFT JOIN catalogo.aseguradora a
    ON p.aseguradora_id = a.aseguradora_id
LEFT JOIN clinica.consulta c
    ON p.paciente_id = c.paciente_id
LEFT JOIN clinica.hospitalizacion h
    ON p.paciente_id = h.paciente_id
LEFT JOIN clinica.orden_laboratorio o
    ON p.paciente_id = o.paciente_id
LEFT JOIN billing.factura f
    ON p.paciente_id = f.paciente_id
GROUP BY
    p.paciente_id, p.mrn, p.nombre, p.apellido_paterno, p.apellido_materno,
    p.fecha_nacimiento, p.sexo, ts.tipo, a.nombre;
GO

CREATE OR ALTER VIEW analytics.vw_productividad_medico
AS
SELECT
    m.medico_id,
    m.codigo_empleado,
    CONCAT(m.nombre, N' ', m.apellido_paterno, N' ', ISNULL(m.apellido_materno, N'')) AS medico,
    e.nombre AS especialidad,
    COUNT(DISTINCT ci.cita_id) AS citas_programadas,
    COUNT(DISTINCT co.consulta_id) AS consultas_realizadas,
    COUNT(DISTINCT h.hospitalizacion_id) AS hospitalizaciones_responsable,
    COUNT(DISTINCT cg.cirugia_id) AS cirugias_realizadas,
    COUNT(DISTINCT ol.orden_lab_id) AS ordenes_lab_solicitadas,
    AVG(CAST(cg.duracion_real_min AS DECIMAL(10,2))) AS promedio_duracion_cirugia_min
FROM core.medico m
INNER JOIN catalogo.especialidad e
    ON m.especialidad_id = e.especialidad_id
LEFT JOIN clinica.cita ci
    ON m.medico_id = ci.medico_id
LEFT JOIN clinica.consulta co
    ON m.medico_id = co.medico_id
LEFT JOIN clinica.hospitalizacion h
    ON m.medico_id = h.medico_responsable_id
LEFT JOIN clinica.cirugia cg
    ON m.medico_id = cg.medico_cirujano_id
LEFT JOIN clinica.orden_laboratorio ol
    ON m.medico_id = ol.medico_solicitante_id
GROUP BY
    m.medico_id, m.codigo_empleado, m.nombre, m.apellido_paterno, m.apellido_materno, e.nombre;
GO

CREATE OR ALTER VIEW analytics.vw_ocupacion_camas
AS
SELECT
    a.area_id,
    a.nombre_area,
    tc.nombre AS tipo_cama,
    COUNT(c.cama_id) AS total_camas,
    SUM(CASE WHEN c.disponible = 0 THEN 1 ELSE 0 END) AS camas_ocupadas,
    SUM(CASE WHEN c.disponible = 1 THEN 1 ELSE 0 END) AS camas_libres,
    CAST(
        100.0 * SUM(CASE WHEN c.disponible = 0 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(c.cama_id), 0)
        AS DECIMAL(5,2)
    ) AS porcentaje_ocupacion
FROM core.cama c
INNER JOIN catalogo.area a
    ON c.area_id = a.area_id
INNER JOIN catalogo.tipo_cama tc
    ON c.tipo_cama_id = tc.tipo_cama_id
GROUP BY a.area_id, a.nombre_area, tc.nombre;
GO

CREATE OR ALTER VIEW analytics.vw_consumo_medicamentos
AS
SELECT
    m.medicamento_id,
    m.codigo,
    m.nombre_comercial,
    m.nombre_generico,
    m.stock_actual,
    m.stock_minimo,
    m.precio_unitario,
    COUNT(DISTINCT r.receta_id) AS veces_recetado,
    SUM(ISNULL(r.duracion_dias, 0)) AS total_dias_prescripcion,
    COUNT(DISTINCT am.administracion_medicamento_id) AS veces_administrado,
    SUM(ISNULL(df.cantidad, 0)) AS unidades_facturadas,
    SUM(ISNULL(df.importe, 0)) AS ingresos_generados
FROM catalogo.medicamento m
LEFT JOIN clinica.receta r
    ON m.medicamento_id = r.medicamento_id
LEFT JOIN clinica.administracion_medicamento am
    ON m.medicamento_id = am.medicamento_id
LEFT JOIN billing.detalle_factura df
    ON m.medicamento_id = df.medicamento_id
GROUP BY
    m.medicamento_id, m.codigo, m.nombre_comercial, m.nombre_generico,
    m.stock_actual, m.stock_minimo, m.precio_unitario;
GO

CREATE OR ALTER VIEW analytics.vw_ingresos_area
AS
SELECT
    a.area_id,
    a.nombre_area,
    COUNT(DISTINCT h.hospitalizacion_id) AS total_hospitalizaciones,
    COUNT(DISTINCT cg.cirugia_id) AS total_cirugias,
    SUM(ISNULL(f.total, 0)) AS ingresos_totales,
    AVG(CAST(ISNULL(f.total, 0) AS DECIMAL(14,2))) AS ticket_promedio,
    SUM(CASE WHEN ep.codigo = N'PAGADO' THEN ISNULL(f.total, 0) ELSE 0 END) AS cobrado,
    SUM(CASE WHEN ep.codigo <> N'PAGADO' THEN ISNULL(f.total, 0) ELSE 0 END) AS por_cobrar
FROM catalogo.area a
LEFT JOIN clinica.hospitalizacion h
    ON a.area_id = h.area_ingreso_id
LEFT JOIN clinica.cirugia cg
    ON h.hospitalizacion_id = cg.hospitalizacion_id
LEFT JOIN billing.factura f
    ON h.hospitalizacion_id = f.hospitalizacion_id
LEFT JOIN catalogo.estado_pago ep
    ON f.estado_pago_id = ep.estado_pago_id
GROUP BY a.area_id, a.nombre_area;
GO

CREATE OR ALTER VIEW analytics.vw_trazabilidad_atencion
AS
SELECT
    p.paciente_id,
    p.mrn,
    ci.cita_id,
    co.consulta_id,
    dx.diagnostico_paciente_id,
    r.receta_id,
    h.hospitalizacion_id,
    cg.cirugia_id,
    ol.orden_lab_id,
    rl.resultado_lab_id,
    f.factura_id,
    df.detalle_factura_id,
    pg.pago_id,
    ci.fecha_hora_programada,
    co.fecha_consulta,
    h.fecha_ingreso,
    cg.fecha_cirugia,
    ol.fecha_solicitud,
    rl.fecha_resultado,
    f.fecha_emision,
    pg.fecha_pago
FROM core.paciente p
LEFT JOIN clinica.cita ci
    ON p.paciente_id = ci.paciente_id
LEFT JOIN clinica.consulta co
    ON ci.cita_id = co.cita_id OR p.paciente_id = co.paciente_id
LEFT JOIN clinica.diagnostico_paciente dx
    ON co.consulta_id = dx.consulta_id
LEFT JOIN clinica.receta r
    ON co.consulta_id = r.consulta_id
LEFT JOIN clinica.hospitalizacion h
    ON co.consulta_id = h.consulta_origen_id OR p.paciente_id = h.paciente_id
LEFT JOIN clinica.cirugia cg
    ON h.hospitalizacion_id = cg.hospitalizacion_id
LEFT JOIN clinica.orden_laboratorio ol
    ON co.consulta_id = ol.consulta_id OR h.hospitalizacion_id = ol.hospitalizacion_id
LEFT JOIN clinica.resultado_laboratorio rl
    ON ol.orden_lab_id = rl.orden_lab_id
LEFT JOIN billing.factura f
    ON co.consulta_id = f.consulta_id OR h.hospitalizacion_id = f.hospitalizacion_id
LEFT JOIN billing.detalle_factura df
    ON f.factura_id = df.factura_id
LEFT JOIN billing.pago pg
    ON f.factura_id = pg.factura_id;
GO