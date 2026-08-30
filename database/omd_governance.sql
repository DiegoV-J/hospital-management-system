-- 1. Crear Base de Datos
CREATE DATABASE [gobernanza_v2];
GO

USE [gobernanza_v2];
GO

-- ==============================================================================
-- ESQUEMA GOB: MOTOR DE SINCRONIZACIÓN (PYTHON)
-- ==============================================================================
CREATE SCHEMA [gob];
GO

CREATE TABLE gob.dominios (
    id_dominio INT IDENTITY(1,1) PRIMARY KEY,
    nombre NVARCHAR(150) NOT NULL,
    domain_code NVARCHAR(100) UNIQUE
);
GO

CREATE TABLE gob.responsables (
    id_responsable INT IDENTITY(1,1) PRIMARY KEY,
    nombre_usuario NVARCHAR(150) NOT NULL,
    tipo_responsable NVARCHAR(50)
);
GO

CREATE TABLE gob.tablas_gobernadas (
    id_tabla INT IDENTITY(1,1) PRIMARY KEY,
    tabla_fqn NVARCHAR(700) UNIQUE NOT NULL,
    nombre_tabla NVARCHAR(150),
    estado_sync NVARCHAR(20) DEFAULT 'PENDIENTE',
    ometa_table_id NVARCHAR(36),
    id_dominio INT FOREIGN KEY REFERENCES gob.dominios(id_dominio),
    id_responsable INT FOREIGN KEY REFERENCES gob.responsables(id_responsable),
    fechamod DATETIME2 DEFAULT CURRENT_TIMESTAMP,
    fechaultimosync DATETIME2
);
GO

CREATE TABLE gob.log_sincronizacion (
    id_log INT IDENTITY(1,1) PRIMARY KEY,
    objeto_fqn NVARCHAR(700),
    tipo_evento NVARCHAR(50),
    estado_accion NVARCHAR(20),
    mensaje NVARCHAR(2000),
    fecha_creacion DATETIME2 DEFAULT CURRENT_TIMESTAMP
);
GO

-- ==============================================================================
-- ESQUEMA DBO: DICCIONARIO MAESTRO (LO QUE SE MANDA A OPENMETADATA)
-- ==============================================================================
CREATE TABLE gob_entity (
    entity_id INT IDENTITY(1,1) PRIMARY KEY,
    entity_fqn NVARCHAR(600) UNIQUE NOT NULL,
    display_name NVARCHAR(200),
    business_description NVARCHAR(2000),
    data_classification NVARCHAR(20) DEFAULT N'INTERNAL',
    created_at DATETIME2(0) DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2(0) DEFAULT SYSUTCDATETIME()
);
GO

CREATE TABLE gob_attribute (
    attribute_id INT IDENTITY(1,1) PRIMARY KEY,
    entity_id INT NOT NULL,
    attribute_name NVARCHAR(150) NOT NULL,
    data_type NVARCHAR(50) NOT NULL,
    business_definition NVARCHAR(2000),
    CONSTRAINT fk_attribute_entity FOREIGN KEY (entity_id) REFERENCES gob_entity(entity_id)
);
GO

CREATE TABLE gob_tag_category (
    tag_category_id INT IDENTITY(1,1) PRIMARY KEY,
    category_code NVARCHAR(100) NOT NULL UNIQUE,
    category_name NVARCHAR(150) NOT NULL
);
GO

CREATE TABLE gob_tag (
    tag_id INT IDENTITY(1,1) PRIMARY KEY,
    tag_category_id INT NOT NULL,
    tag_code NVARCHAR(100) NOT NULL,
    tag_name NVARCHAR(150) NOT NULL,
    CONSTRAINT fk_tag_category FOREIGN KEY (tag_category_id) REFERENCES gob_tag_category(tag_category_id),
    CONSTRAINT uq_tag UNIQUE (tag_category_id, tag_code)
);
GO

CREATE TABLE gob_entity_tag (
    entity_tag_id INT IDENTITY(1,1) PRIMARY KEY,
    entity_id INT NOT NULL,
    tag_id INT NOT NULL,
    CONSTRAINT fk_entity_tag_entity FOREIGN KEY (entity_id) REFERENCES gob_entity(entity_id),
    CONSTRAINT fk_entity_tag_tag FOREIGN KEY (tag_id) REFERENCES gob_tag(tag_id),
    CONSTRAINT uq_entity_tag UNIQUE (entity_id, tag_id)
);
GO


USE [gobernanza_v2];
GO

-- ============================================================
-- 1. POBLAR DOMINIOS Y RESPONSABLES (ESQUEMA GOB)
-- ============================================================

SET IDENTITY_INSERT gob.dominios ON;
INSERT INTO gob.dominios (id_dominio, domain_code, nombre) VALUES
(1, N'SALUD', N'Salud'),
(2, N'FINANZAS', N'Finanzas'),
(3, N'RECURSOS_HUMANOS', N'Recursos Humanos'),
(4, N'OPERACIONES', N'Operaciones'),
(5, N'TECNOLOGIA', N'Tecnología'),
(6, N'CIBERSEGURIDAD', N'Ciberseguridad'),
(7, N'ANALITICA', N'Analítica'),
(8, N'LEGAL', N'Legal'),
(9, N'COMERCIAL', N'Comercial'),
(10, N'CALIDAD_DATO', N'Calidad del Dato');
SET IDENTITY_INSERT gob.dominios OFF;
GO

SET IDENTITY_INSERT gob.responsables ON;
INSERT INTO gob.responsables (id_responsable, nombre_usuario, tipo_responsable) VALUES
(1, N'italy-arvizu', N'USER'),
(2, N'azucena-villa', N'USER'),
(3, N'javier-cortes', N'USER'),
(4, N'jose-perez', N'USER'),
(5, N'team-salud', N'TEAM'),
(6, N'team-finanzas', N'TEAM'),
(7, N'team-rh', N'TEAM'),
(8, N'team-ti', N'TEAM'),
(9, N'data-office', N'TEAM'),
(10, N'soc', N'TEAM');
SET IDENTITY_INSERT gob.responsables OFF;
GO

-- ============================================================
-- 2. POBLAR DICCIONARIO MAESTRO (ESQUEMA DBO)
-- ============================================================

SET IDENTITY_INSERT gob_entity ON;
INSERT INTO gob_entity (entity_id, entity_fqn, display_name, business_description, data_classification) VALUES
(1, N'EHR_ORACLE.TEPHEDS.EXPEDIENTE_PACIENTE', N'Expediente Paciente', N'Registro clínico maestro del paciente', N'RESTRICTED'),
(2, N'EHR_ORACLE.TEPHEDS.CATALOGO_DIAGNOSTICOS', N'Catálogo Diagnósticos', N'Catálogo CIE-10 de diagnósticos', N'INTERNAL'),
(3, N'EHR_ORACLE.TEPHEDS.VW_PACIENTES_ACTIVOS', N'Vista Pacientes Activos', N'Vista operativa de pacientes vigentes', N'CONFIDENTIAL'),
(4, N'EHR_ORACLE.CATALOGO.CATALOGO_PROCEDIMIENTOS', N'Catálogo Procedimientos', N'Catálogo de procedimientos médicos', N'INTERNAL'),
(5, N'SAP_FIN.FIN_PAGOS.FACTURA', N'Factura', N'Documento financiero de cobro', N'CONFIDENTIAL'),
(6, N'SAP_FIN.FIN_PAGOS.PAGO_FACTURA', N'Pago Factura', N'Pagos aplicados a facturas', N'CONFIDENTIAL'),
(7, N'HR_CORE.RRHH_CORE.EMPLEADO', N'Empleado', N'Registro de personal', N'CONFIDENTIAL'),
(8, N'HR_CORE.RRHH_CORE.NOMINA', N'Nómina', N'Cálculo de nómina', N'RESTRICTED'),
(9, N'DATA_LAKE.STAGING.STG_MOVIMIENTOS', N'Staging Movimientos', N'Movimientos en staging', N'INTERNAL'),
(10, N'OPENMETADATA.OMD_RAW.VW_CONTROL_SEGURIDAD', N'Control Seguridad', N'Vista de auditoría de accesos', N'INTERNAL'),
(11, N'CRM_SALES.CRM_CORE.CLIENTE', N'Cliente', N'Maestro de clientes', N'CONFIDENTIAL'),
(12, N'DWH_CORE.DWH_MARTS.DASHBOARD_VENTAS', N'Dashboard Ventas', N'Indicadores comerciales', N'INTERNAL');
SET IDENTITY_INSERT gob_entity OFF;
GO

SET IDENTITY_INSERT gob_attribute ON;
INSERT INTO gob_attribute (attribute_id, entity_id, attribute_name, data_type, business_definition) VALUES
(1, 1, N'ID_PACIENTE', N'NUMBER', N'Identificador único del paciente'),
(2, 1, N'NOMBRE_COMPLETO', N'VARCHAR2', N'Nombre legal del paciente'),
(3, 1, N'FECHA_NACIMIENTO', N'DATE', N'Fecha de nacimiento'),
(4, 1, N'CURP', N'VARCHAR2', N'Clave CURP'),
(5, 1, N'FECHA_INGRESO', N'DATE', N'Fecha de ingreso'),
(6, 1, N'ESTATUS', N'VARCHAR2', N'Estado del paciente'),
(7, 5, N'ID_FACTURA', N'NUMBER', N'Identificador de factura'),
(8, 5, N'MONTO_TOTAL', N'NUMBER', N'Monto total a pagar'),
(9, 5, N'FECHA_FACTURA', N'DATE', N'Fecha de factura'),
(10, 7, N'ID_EMPLEADO', N'NUMBER', N'Identificador de empleado'),
(11, 7, N'NOMBRE', N'VARCHAR2', N'Nombre del empleado'),
(12, 7, N'APELLIDO_PATERNO', N'VARCHAR2', N'Apellido paterno'),
(13, 8, N'ID_EMPLEADO_NOMINA', N'NUMBER', N'Empleado nómina'),
(14, 8, N'SALARIO_BRUTO', N'NUMBER', N'Salario bruto'),
(15, 8, N'SALARIO_NETO', N'NUMBER', N'Salario neto'),
(16, 11, N'ID_CLIENTE', N'NUMBER', N'Identificador de cliente'),
(17, 11, N'EMAIL', N'VARCHAR2', N'Correo electrónico'),
(18, 12, N'MOTOR_VENTAS', N'VARCHAR2', N'Segmento comercial');
SET IDENTITY_INSERT gob_attribute OFF;
GO

SET IDENTITY_INSERT gob_tag_category ON;
INSERT INTO gob_tag_category (tag_category_id, category_code, category_name) VALUES
(1, N'SENSIBILIDAD', N'Sensibilidad'),
(2, N'CALIDAD', N'Calidad'),
(3, N'CUMPLIMIENTO', N'Cumplimiento'),
(4, N'CICLOVIDA', N'Ciclo de vida'),
(5, N'NEGOCIO', N'Negocio'),
(6, N'TECNICO', N'Técnico');
SET IDENTITY_INSERT gob_tag_category OFF;
GO

SET IDENTITY_INSERT gob_tag ON;
INSERT INTO gob_tag (tag_id, tag_category_id, tag_code, tag_name) VALUES
(1, 1, N'PII', N'Datos personales'),
(2, 1, N'PHI', N'Datos de salud'),
(3, 1, N'PCI', N'Datos de pago'),
(4, 2, N'COMPLETO', N'Completo'),
(5, 2, N'DUPLICADO', N'Duplicado'),
(6, 2, N'VALOR_NULO', N'Nulos'),
(7, 3, N'LGPD', N'Cumplimiento LGPD'),
(8, 3, N'AUDITABLE', N'Auditable'),
(9, 4, N'ACTIVO', N'Activo'),
(10, 4, N'OBSOLETO', N'Obsoleto'),
(11, 5, N'CORE', N'Core'),
(12, 5, N'ANALITICO', N'Analítico'),
(13, 6, N'ETL', N'ETL'),
(14, 6, N'API', N'API');
SET IDENTITY_INSERT gob_tag OFF;
GO

SET IDENTITY_INSERT gob_entity_tag ON;
INSERT INTO gob_entity_tag (entity_tag_id, entity_id, tag_id) VALUES
(1, 1, 1),  -- PII en Expediente Paciente
(2, 1, 2),  -- PHI en Expediente Paciente
(3, 5, 3),  -- PCI en Factura 
(4, 7, 1),  -- PII en Empleado
(5, 8, 3),  -- PCI en Nomina
(6, 11, 1), -- PII en Cliente
(7, 12, 12),-- ANALITICO en Dashboard Ventas
(8, 12, 14);-- ETL en Dashboard Ventas
SET IDENTITY_INSERT gob_entity_tag OFF;
GO

USE [gobernanza_v2];
GO

-- ==============================================================================
-- 1. INSERTAR CATÁLOGOS (DOMINIO, OWNER Y TIER)
-- ==============================================================================

-- A) Insertar el Dominio de la imagen
INSERT INTO gob.dominios (nombre, domain_code) 
VALUES (N'Analítica de Datos', N'ANALITICA_DATOS');

-- B) Insertar el Propietario 
-- (El ícono de grupo en tu imagen indica que es un equipo, por eso va 'TEAM')
INSERT INTO gob.responsables (nombre_usuario, tipo_responsable) 
VALUES (N'Oficina de Datos', N'TEAM');

-- C) Insertar la Categoría y el Tag para el Nivel (Tier1)
-- Primero creamos la categoría 'Tier' si no existe
IF NOT EXISTS (SELECT 1 FROM gob_tag_category WHERE category_code = N'Tier')
BEGIN
    INSERT INTO gob_tag_category (category_code, category_name) 
    VALUES (N'Tier', N'Nivel de Importancia del Dato');
END

-- Luego insertamos el Tier1 anclado a esa categoría
INSERT INTO gob_tag (tag_category_id, tag_code, tag_name) 
VALUES (
    (SELECT tag_category_id FROM gob_tag_category WHERE category_code = N'Tier'), 
    N'Tier1', 
    N'Tier 1'
);
GO

-- ==============================================================================
-- 2. DDL: EXTENDER LA TABLA ENTIDAD PARA LOS CAMPOS RESTANTES
-- ==============================================================================

-- Agregamos las columnas faltantes a tu tabla del diccionario maestro
ALTER TABLE gob_entity ADD 
    tipo_entidad NVARCHAR(50) DEFAULT N'Table',  -- Ej: 'View' (como en tu imagen) o 'Table'
    periodo_retencion NVARCHAR(100),             -- Ej: '5 años', 'Indefinido'
    certificacion NVARCHAR(100),                 -- Ej: 'Bronze', 'Silver', 'Gold'
    uso_percentil NVARCHAR(50);                  -- Ej: '0th percentil'
GO

-- ==============================================================================
-- 3. EJEMPLO DE CÓMO VINCULAR TODO A UNA TABLA EXISTENTE
-- ==============================================================================


-- Paso 1: Asignarle el dueño y el dominio en el motor de sync
UPDATE gob.tablas_gobernadas
SET 
    id_dominio = (SELECT id_dominio FROM gob.dominios WHERE domain_code = N'ANALITICA_DATOS'),
    id_responsable = (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = N'Oficina de Datos')
WHERE tabla_fqn = 'tu_base.tu_esquema.tu_vista';

-- Paso 2: Actualizar las nuevas columnas en el diccionario
UPDATE gob_entity
SET 
    tipo_entidad = N'View',
    periodo_retencion = N'- -',
    certificacion = N'- -',
    uso_percentil = N'0th percentil'
WHERE entity_fqn = 'tu_base.tu_esquema.tu_vista';

-- Paso 3: Ponerle la etiqueta de Nivel (Tier1)
INSERT INTO gob_entity_tag (entity_id, tag_id)
VALUES (
    (SELECT entity_id FROM gob_entity WHERE entity_fqn = 'tu_base.tu_esquema.tu_vista'),
    (SELECT tag_id FROM gob_tag WHERE tag_code = N'Tier1')
);



--------------------------------------------consultassss----------------------------
USE [gobernanza_v2];
GO

SELECT 
    estado_sync AS Estatus, 
    COUNT(*) AS Total_Tablas
FROM gob.tablas_gobernadas
GROUP BY estado_sync;

SELECT 
    tabla_fqn,
    nombre_tabla,
    estado_sync,
    fechaultimosync,
    ometa_table_id
FROM gob.tablas_gobernadas
ORDER BY fechaultimosync DESC, estado_sync;

SELECT TOP 50
    fecha_creacion,
    tipo_evento AS Evento_PULL_PUSH,
    estado_accion AS Estatus,
    objeto_fqn AS Tabla_Afectada,
    mensaje AS Detalle_del_Script
FROM gob.log_sincronizacion
ORDER BY fecha_creacion DESC;

-- Forza la resincronización de todas las tablas
UPDATE gob.tablas_gobernadas SET estado_sync = 'PENDIENTE';



USE [gobernanza_v2];
GO

-- ==============================================================================
-- 1. TABLAS PARA EL MOTOR DE SYNC Y EL DICCIONARIO DEL GLOSARIO
-- ==============================================================================

-- Tabla de estado (Esquema GOB)
CREATE TABLE gob.terminos_gobernados (
    id_termino INT IDENTITY(1,1) PRIMARY KEY,
    termino_fqn NVARCHAR(700) UNIQUE NOT NULL, -- Ej: 'GlosarioPrincipal.NombreCompleto'
    estado_sync NVARCHAR(20) DEFAULT 'PENDIENTE',
    ometa_term_id NVARCHAR(36),
    id_dominio INT FOREIGN KEY REFERENCES gob.dominios(id_dominio),
    id_owner INT FOREIGN KEY REFERENCES gob.responsables(id_responsable),
    id_reviewer INT FOREIGN KEY REFERENCES gob.responsables(id_responsable), -- Nuevo: Revisor
    fechamod DATETIME2 DEFAULT CURRENT_TIMESTAMP,
    fechaultimosync DATETIME2
);
GO

-- Tabla de Metadata Cruda (Esquema DBO)
CREATE TABLE gob_glossary_term (
    term_id INT IDENTITY(1,1) PRIMARY KEY,
    term_fqn NVARCHAR(600) UNIQUE NOT NULL,
    glossary_name NVARCHAR(150) NOT NULL, -- Nombre del Glosario Padre (Ej: 'GlosarioPrincipal')
    term_name NVARCHAR(150) NOT NULL,     -- Código del término (Ej: 'NombreCompleto')
    display_name NVARCHAR(200),           -- (Ej: 'Nombre Completo')
    definition_text NVARCHAR(2000)        -- Descripción
);
GO

-- Etiquetas para el Glosario
CREATE TABLE gob_glossary_term_tag (
    term_tag_id INT IDENTITY(1,1) PRIMARY KEY,
    term_id INT NOT NULL FOREIGN KEY REFERENCES gob_glossary_term(term_id),
    tag_id INT NOT NULL FOREIGN KEY REFERENCES gob_tag(tag_id),
    CONSTRAINT uq_glossary_tag UNIQUE (term_id, tag_id)
);
GO

-- ==============================================================================
-- 2. INYECCIÓN DEL SET DE DATOS (EL CASO DE PRUEBA DE TU IMAGEN)
-- ==============================================================================

-- A) Insertamos la definición en el diccionario maestro
INSERT INTO gob_glossary_term (term_fqn, glossary_name, term_name, display_name, definition_text)
VALUES (
    N'GlosarioPrincipal.NombreCompleto', 
    N'GlosarioPrincipal', 
    N'NombreCompleto', 
    N'Nombre Completo', 
    N'Nombre y apellidos de una persona física.'
);

-- B) Simulamos que le agregamos el tag "PII" (Datos Personales)
INSERT INTO gob_glossary_term_tag (term_id, tag_id)
VALUES (
    (SELECT term_id FROM gob_glossary_term WHERE term_fqn = N'GlosarioPrincipal.NombreCompleto'),
    (SELECT tag_id FROM gob_tag WHERE tag_code = N'PII')
);

-- C) Lo encolamos en el motor GOB con PENDIENTE y mapeamos Owners/Reviewers/Dominios
INSERT INTO gob.terminos_gobernados (termino_fqn, estado_sync, id_dominio, id_owner, id_reviewer)
VALUES (
    N'GlosarioPrincipal.NombreCompleto',
    N'PENDIENTE',
    (SELECT id_dominio FROM gob.dominios WHERE domain_code = N'ANALITICA_DATOS'), -- Asegúrate de que exista
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = N'italy-arvizu'), -- Owner
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = N'javier-cortes') -- Reviewer
);
GO


DELETE FROM gob_glossary_term_tag 
WHERE term_id = (SELECT term_id FROM gob_glossary_term WHERE term_name = 'NombreCompleto');

UPDATE gob.terminos_gobernados 
SET estado_sync = 'PENDIENTE' 
WHERE termino_fqn = 'GlosarioPrincipal.NombreCompleto';


USE [gobernanza_v2];
GO

SELECT 
    tg.termino_fqn,
    gt.display_name AS nombre_del_termino,
    tg.estado_sync,
    ISNULL(tag.tag_code, 'SIN ETIQUETAS') AS etiqueta_asignada
FROM gob.terminos_gobernados tg
INNER JOIN gob_glossary_term gt 
    ON tg.termino_fqn = gt.term_fqn
LEFT JOIN gob_glossary_term_tag gtt 
    ON gt.term_id = gtt.term_id
LEFT JOIN gob_tag tag 
    ON gtt.tag_id = tag.tag_id
WHERE tg.termino_fqn = 'GlosarioPrincipal.NombreCompleto';


USE [gobernanza_v2];
GO

-- ==============================================================================
-- 1. INSERTAR EN EL DICCIONARIO MAESTRO (METADATOS CRUDOS)
-- ==============================================================================
INSERT INTO gob_glossary_term (term_fqn, glossary_name, term_name, display_name, definition_text)
VALUES 
(N'GlosarioSalud.Paciente', N'GlosarioSalud', N'Paciente', N'Paciente Clínico', N'Persona física que recibe atención médica en las instalaciones.'),
(N'GlosarioFinanzas.IngresoNeto', N'GlosarioFinanzas', N'IngresoNeto', N'Ingreso Neto', N'Monto total facturado menos impuestos y descuentos aplicables.'),
(N'GlosarioRH.SalarioBase', N'GlosarioRH', N'SalarioBase', N'Salario Base', N'Remuneración fija mensual asignada a un empleado antes de deducciones.');
GO

-- ==============================================================================
-- 2. ENCOLAR EN EL MOTOR DE ESTADO (MARCAR COMO PENDIENTES)
-- ==============================================================================
INSERT INTO gob.terminos_gobernados (termino_fqn, estado_sync, id_dominio, id_owner, id_reviewer)
VALUES 
(
    N'GlosarioSalud.Paciente', 
    N'PENDIENTE',
    (SELECT id_dominio FROM gob.dominios WHERE domain_code = N'SALUD'),
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = N'team-salud'), 
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = N'italy-arvizu')
),
(
    N'GlosarioFinanzas.IngresoNeto', 
    N'PENDIENTE',
    (SELECT id_dominio FROM gob.dominios WHERE domain_code = N'FINANZAS'),
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = N'team-finanzas'),
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = N'jose-perez')
),
(
    N'GlosarioRH.SalarioBase', 
    N'PENDIENTE',
    (SELECT id_dominio FROM gob.dominios WHERE domain_code = N'RECURSOS_HUMANOS'),
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = N'team-rh'),
    NULL -- Dejamos el reviewer nulo para probar robustez del script Python
);
GO


------------

SELECT 
    termino_fqn,
    estado_sync,
    ometa_term_id,
    fechaultimosync
FROM gob.terminos_gobernados
WHERE termino_fqn IN (
    'GlosarioSalud.Paciente', 
    'GlosarioFinanzas.IngresoNeto', 
    'GlosarioRH.SalarioBase'
);


USE [gobernanza_v2];
GO

-- ==============================================================================
-- 0. LIMPIEZA PREVIA (Para pruebas repetitivas)
-- ==============================================================================
DELETE FROM gob.terminos_gobernados WHERE termino_fqn LIKE 'Glosario%';
DELETE FROM gob_glossary_term WHERE term_fqn LIKE 'Glosario%';
GO

-- ==============================================================================
-- 1. DICCIONARIO MAESTRO (Metadatos reales de negocio)
-- ==============================================================================
INSERT INTO gob_glossary_term (term_fqn, glossary_name, term_name, display_name, definition_text) VALUES
(N'GlosarioClinico.Paciente', N'GlosarioClinico', N'Paciente', N'Paciente (Sujeto de Atención)', N'Toda persona física que recibe atención médica, preventiva o de rehabilitación en las instalaciones.'),
(N'GlosarioClinico.MedicoTratante', N'GlosarioClinico', N'MedicoTratante', N'Médico Tratante', N'Profesional de la salud responsable principal de la toma de decisiones clínicas sobre un paciente durante su estancia.'),
(N'GlosarioFarmacia.RecetaResurtible', N'GlosarioFarmacia', N'RecetaResurtible', N'Receta Resurtible', N'Documento médico que ampara la entrega programada de medicamentos para padecimientos crónicos hasta por 90 días.'),
(N'GlosarioNomina.SalarioDiarioIntegrado', N'GlosarioNomina', N'SalarioDiarioIntegrado', N'Salario Diario Integrado (SDI)', N'Salario diario más todas las prestaciones de ley y superiores que percibe el trabajador por su labor.'),
(N'GlosarioAnalitica.OcupacionCamas', N'GlosarioAnalitica', N'OcupacionCamas', N'Tasa de Ocupación de Camas', N'Porcentaje de camas censables ocupadas por pacientes hospitalizados en un periodo determinado.');
GO

-- ==============================================================================
-- 2. ENCOLAR EN EL MOTOR DE ESTADO (Marcarlos como PENDIENTES)
-- ==============================================================================
INSERT INTO gob.terminos_gobernados (termino_fqn, estado_sync, id_dominio, id_owner, id_reviewer) VALUES
(
    N'GlosarioClinico.Paciente', N'PENDIENTE', 
    (SELECT id_dominio FROM gob.dominios WHERE domain_code = N'SALUD'), 
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = N'team-salud'), 
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = N'italy-arvizu')
),
(
    N'GlosarioClinico.MedicoTratante', N'PENDIENTE', 
    (SELECT id_dominio FROM gob.dominios WHERE domain_code = N'SALUD'), 
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = N'italy-arvizu'), 
    NULL -- Prueba de robustez: Sin reviewer
),
(
    N'GlosarioFarmacia.RecetaResurtible', N'PENDIENTE', 
    (SELECT id_dominio FROM gob.dominios WHERE domain_code = N'OPERACIONES'), 
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = N'azucena-villa'), 
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = N'javier-cortes')
),
(
    N'GlosarioNomina.SalarioDiarioIntegrado', N'PENDIENTE', 
    (SELECT id_dominio FROM gob.dominios WHERE domain_code = N'RECURSOS_HUMANOS'), 
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = N'team-rh'), 
    NULL -- Prueba de robustez: Sin reviewer
),
(
    N'GlosarioAnalitica.OcupacionCamas', N'PENDIENTE', 
    (SELECT id_dominio FROM gob.dominios WHERE domain_code = N'ANALITICA'), 
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = N'data-office'), 
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = N'jose-perez')
);
GO


-----------------------------------------------------------------------------------------
USE [gobernanza_v2];
GO

-- ==============================================================================
-- INYECCIÓN AUTOMATIZADA DE ETIQUETAS PARA UN TÉRMINO DE GLOSARIO
-- ==============================================================================

DECLARE @FQN_Termino NVARCHAR(600) = N'GlosarioClinico.Paciente';
DECLARE @IdTermino INT;

-- 1. Obtenemos el ID interno de tu término en el diccionario
SELECT @IdTermino = term_id FROM gob_glossary_term WHERE term_fqn = @FQN_Termino;

IF @IdTermino IS NOT NULL
BEGIN
    -- 2. Limpiamos etiquetas previas (opcional, por si quieres resetearlas)
    DELETE FROM gob_glossary_term_tag WHERE term_id = @IdTermino;

    -- 3. Inyectamos la Etiqueta 1: SENSIBILIDAD.PII
    INSERT INTO gob_glossary_term_tag (term_id, tag_id)
    VALUES (
        @IdTermino,
        (SELECT t.tag_id 
         FROM gob_tag t 
         INNER JOIN gob_tag_category c ON t.tag_category_id = c.tag_category_id
         WHERE c.category_code = N'SENSIBILIDAD' AND t.tag_code = N'PII')
    );

    -- 4. Inyectamos la Etiqueta 2: NEGOCIO.CORE
    INSERT INTO gob_glossary_term_tag (term_id, tag_id)
    VALUES (
        @IdTermino,
        (SELECT t.tag_id 
         FROM gob_tag t 
         INNER JOIN gob_tag_category c ON t.tag_category_id = c.tag_category_id
         WHERE c.category_code = N'NEGOCIO' AND t.tag_code = N'CORE')
    );

    -- 5. Encolamos el término en el motor de estado para que Python lo vea
    UPDATE gob.terminos_gobernados
    SET estado_sync = 'PENDIENTE'
    WHERE termino_fqn = @FQN_Termino;

    PRINT 'Etiquetas inyectadas y término marcado como PENDIENTE.';
END
ELSE
BEGIN
    PRINT 'ERROR: No se encontró el término en gob_glossary_term.';
END
GO

-------------------------------------------------------------------------
UPDATE gob.terminos_gobernados 
SET estado_sync = 'PENDIENTE' 
WHERE termino_fqn = 'GlosarioFinanzas.IngresoNeto';

USE [gobernanza_v2];
GO

SELECT 
    tg.termino_fqn AS [FQN del Término],
    gt.display_name AS [Nombre del Término],
    gt.glossary_name AS [Glosario Padre],
    ISNULL(d.nombre, '---') AS [Dominio Asignado],
    ISNULL(ow.nombre_usuario, '---') AS [Propietario (Owner)],
    ISNULL(rev.nombre_usuario, '---') AS [Revisor (Reviewer)],
    ISNULL(STRING_AGG(tc.category_code + '.' + t.tag_code, ', '), '---') AS [Etiquetas (Tags)],
    tg.estado_sync AS [Estatus en el Motor],
    tg.fechaultimosync AS [Última Sincronización]
FROM gob.terminos_gobernados tg
INNER JOIN gob_glossary_term gt 
    ON tg.termino_fqn = gt.term_fqn
LEFT JOIN gob.dominios d 
    ON tg.id_dominio = d.id_dominio
LEFT JOIN gob.responsables ow 
    ON tg.id_owner = ow.id_responsable
LEFT JOIN gob.responsables rev 
    ON tg.id_reviewer = rev.id_responsable
LEFT JOIN gob_glossary_term_tag gtt 
    ON gt.term_id = gtt.term_id
LEFT JOIN gob_tag t 
    ON gtt.tag_id = t.tag_id
LEFT JOIN gob_tag_category tc 
    ON t.tag_category_id = tc.tag_category_id
-- Descomenta la siguiente línea si quieres buscar un término en específico
-- WHERE tg.termino_fqn LIKE '%GlosarioFinanzas%' 
GROUP BY 
    tg.termino_fqn,
    gt.display_name,
    gt.glossary_name,
    d.nombre,
    ow.nombre_usuario,
    rev.nombre_usuario,
    tg.estado_sync,
    tg.fechaultimosync
ORDER BY 
    tg.fechaultimosync DESC;

------------------------------------------------------------
USE [gobernanza_v2];
GO

-- 1. Agregamos las columnas de metadatos a la tabla de Dominios
ALTER TABLE gob.dominios ADD 
    estado_sync NVARCHAR(20) DEFAULT 'SINCRONIZADO', -- Por defecto sincronizado para no afectar los viejos
    descripcion NVARCHAR(2000),
    tipo_dominio NVARCHAR(50) DEFAULT 'SourceAligned', -- OpenMetadata usa 'SourceAligned', 'Aggregate', o 'Consumer'
    id_owner INT FOREIGN KEY REFERENCES gob.responsables(id_responsable),
    id_expert INT FOREIGN KEY REFERENCES gob.responsables(id_responsable),
    ometa_domain_id NVARCHAR(36),
    fechaultimosync DATETIME2;
GO

-- 2. Creamos la tabla puente para las Etiquetas de los Dominios
CREATE TABLE gob.dominio_tag (
    id_dominio_tag INT IDENTITY(1,1) PRIMARY KEY,
    id_dominio INT NOT NULL FOREIGN KEY REFERENCES gob.dominios(id_dominio),
    tag_id INT NOT NULL FOREIGN KEY REFERENCES gob_tag(tag_id),
    CONSTRAINT uq_dominio_tag UNIQUE (id_dominio, tag_id)
);
GO

-- 3. Vamos a preparar tu dominio 'Finanzas' para la prueba
UPDATE gob.dominios 
SET 
    estado_sync = 'PENDIENTE',
    descripcion = 'Dominio de información financiera, facturación y pagos.',
    tipo_dominio = 'SourceAligned',
    id_owner = (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'team-finanzas'),
    id_expert = (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'jose-perez')
WHERE domain_code = 'FINANZAS';

-- 4. Le inyectamos la etiqueta NEGOCIO.CORE a Finanzas
INSERT INTO gob.dominio_tag (id_dominio, tag_id)
VALUES (
    (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'FINANZAS'),
    (SELECT t.tag_id FROM gob_tag t INNER JOIN gob_tag_category c ON t.tag_category_id = c.tag_category_id WHERE c.category_code = 'NEGOCIO' AND t.tag_code = 'CORE')
);
GO

--------------------------------------------------------------------------------------------------------------------------------------------
USE [gobernanza_v2];
GO

-- ==============================================================================
-- 1. DEFINICIÓN DE RESPONSABLES (DUEÑOS Y EXPERTOS)
-- Nota: Estos usuarios/equipos DEBEN existir en la vista web de OpenMetadata 
-- (en la sección Ajustes -> Miembros/Equipos) antes de que Python corra.
-- ==============================================================================
IF NOT EXISTS (SELECT 1 FROM gob.responsables WHERE nombre_usuario = 'data-office')
    INSERT INTO gob.responsables (nombre_usuario, tipo_responsable) VALUES ('data-office', 'TEAM');

IF NOT EXISTS (SELECT 1 FROM gob.responsables WHERE nombre_usuario = 'admin') -- Cambia 'admin' por tu usuario real de OMD si gustas
    INSERT INTO gob.responsables (nombre_usuario, tipo_responsable) VALUES ('admin', 'USER');

-- ==============================================================================
-- 2. DICCIONARIO DE ETIQUETAS (Python las creará en OMD si no existen)
-- ==============================================================================
IF NOT EXISTS (SELECT 1 FROM gob_tag_category WHERE category_code = 'CERTIFICACION')
    INSERT INTO gob_tag_category (category_code, category_name) VALUES ('CERTIFICACION', 'Certificación de Calidad');

IF NOT EXISTS (SELECT 1 FROM gob_tag WHERE tag_code = 'Gold')
    INSERT INTO gob_tag (tag_category_id, tag_code, tag_name) 
    VALUES ((SELECT tag_category_id FROM gob_tag_category WHERE category_code = 'CERTIFICACION'), 'Gold', 'Dato Certificado Oro');

-- ==============================================================================
-- 3. CREACIÓN DEL DOMINIO: "Analítica de Datos"
-- ==============================================================================
-- Borramos si existe para recrearlo limpio en la demo
IF EXISTS (SELECT 1 FROM gob.dominios WHERE domain_code = 'ANALITICA')
BEGIN
    DELETE FROM gob.dominio_tag WHERE id_dominio = (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'ANALITICA');
    DELETE FROM gob.dominios WHERE domain_code = 'ANALITICA';
END

INSERT INTO gob.dominios (nombre, domain_code, descripcion, tipo_dominio, id_owner, id_expert, estado_sync)
VALUES (
    N'Analítica de Datos', 
    N'ANALITICA', 
    N'Dominio central para modelos predictivos, KPIs y tableros estratégicos institucionales.',
    N'SourceAligned', -- Python lo traducirá a 'Source-aligned'
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'data-office'), -- Owner (Equipo)
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'admin'),       -- Experto (Usuario)
    N'PENDIENTE'
);

-- Le colgamos la etiqueta 'CERTIFICACION.Gold' al Dominio
INSERT INTO gob.dominio_tag (id_dominio, tag_id)
VALUES (
    (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'ANALITICA'),
    (SELECT tag_id FROM gob_tag t INNER JOIN gob_tag_category c ON t.tag_category_id = c.tag_category_id WHERE c.category_code = 'CERTIFICACION' AND t.tag_code = 'Gold')
);

-- ==============================================================================
-- 4. CREACIÓN DEL GLOSARIO (Conectado al Dominio Analítica)
-- ==============================================================================
IF NOT EXISTS (SELECT 1 FROM gob_glossary_term WHERE term_fqn = 'GlosarioAnalitica.IndiceMortalidad')
BEGIN
    INSERT INTO gob_glossary_term (term_fqn, glossary_name, term_name, display_name, definition_text)
    VALUES (
        N'GlosarioAnalitica.IndiceMortalidad', 
        N'GlosarioAnalitica', 
        N'IndiceMortalidad', 
        N'Índice de Mortalidad Hospitalaria', 
        N'Proporción de defunciones ocurridas en un periodo respecto al total de egresos hospitalarios.'
    );
END

-- Lo encolamos para Python y lo atamos al dominio ANALITICA
IF NOT EXISTS (SELECT 1 FROM gob.terminos_gobernados WHERE termino_fqn = 'GlosarioAnalitica.IndiceMortalidad')
BEGIN
    INSERT INTO gob.terminos_gobernados (termino_fqn, estado_sync, id_dominio, id_owner)
    VALUES (
        N'GlosarioAnalitica.IndiceMortalidad',
        N'PENDIENTE',
        (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'ANALITICA'),
        (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'admin')
    );
END
ELSE
BEGIN
    UPDATE gob.terminos_gobernados 
    SET estado_sync = 'PENDIENTE', id_dominio = (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'ANALITICA')
    WHERE termino_fqn = 'GlosarioAnalitica.IndiceMortalidad';
END

-- ==============================================================================
-- 5. ASIGNAR UNA TABLA FÍSICA A ESTE DOMINIO
-- ==============================================================================
-- Tomamos una de las vistas analíticas que ya tienes en tus scripts anteriores
DECLARE @fqn_tabla NVARCHAR(700) = 'DATOS_HOSPITAL.analytics.vw_ocupacion_camas'; 

-- Si la tabla existe en tu motor, la encolamos y la atamos al dominio
IF EXISTS (SELECT 1 FROM gob.tablas_gobernadas WHERE tabla_fqn = @fqn_tabla)
BEGIN
    UPDATE gob.tablas_gobernadas
    SET 
        estado_sync = 'PENDIENTE',
        id_dominio = (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'ANALITICA')
    WHERE tabla_fqn = @fqn_tabla;
END
GO
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
USE [gobernanza_v2];
GO

-- ==============================================================================
-- 1. DEFINICIÓN DE RESPONSABLES (DUEÑOS Y EXPERTOS)
-- ==============================================================================
IF NOT EXISTS (SELECT 1 FROM gob.responsables WHERE nombre_usuario = 'data-office')
    INSERT INTO gob.responsables (nombre_usuario, tipo_responsable) VALUES ('data-office', 'TEAM');

IF NOT EXISTS (SELECT 1 FROM gob.responsables WHERE nombre_usuario = 'admin') 
    INSERT INTO gob.responsables (nombre_usuario, tipo_responsable) VALUES ('admin', 'USER');

-- ==============================================================================
-- 2. DICCIONARIO DE ETIQUETAS
-- ==============================================================================
IF NOT EXISTS (SELECT 1 FROM gob_tag_category WHERE category_code = 'CERTIFICACION')
    INSERT INTO gob_tag_category (category_code, category_name) VALUES ('CERTIFICACION', 'Certificación de Calidad');

IF NOT EXISTS (SELECT 1 FROM gob_tag WHERE tag_code = 'Gold')
    INSERT INTO gob_tag (tag_category_id, tag_code, tag_name) 
    VALUES ((SELECT tag_category_id FROM gob_tag_category WHERE category_code = 'CERTIFICACION'), 'Gold', 'Dato Certificado Oro');

-- ==============================================================================
-- 3. CREACIÓN / ACTUALIZACIÓN DEL DOMINIO: "Analítica de Datos"
-- (ESTE ES EL FIX: Ya no borramos, solo actualizamos para no romper llaves foráneas)
-- ==============================================================================
IF EXISTS (SELECT 1 FROM gob.dominios WHERE domain_code = 'ANALITICA')
BEGIN
    UPDATE gob.dominios
    SET descripcion = N'Dominio central para modelos predictivos, KPIs y tableros estratégicos institucionales.',
        tipo_dominio = N'SourceAligned', 
        id_owner = (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'data-office'), 
        id_expert = (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'admin'),       
        estado_sync = N'PENDIENTE'
    WHERE domain_code = 'ANALITICA';

    -- Limpiamos sus etiquetas en la tabla puente por si tenía viejas
    DELETE FROM gob.dominio_tag WHERE id_dominio = (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'ANALITICA');
END
ELSE
BEGIN
    INSERT INTO gob.dominios (nombre, domain_code, descripcion, tipo_dominio, id_owner, id_expert, estado_sync)
    VALUES (
        N'Analítica de Datos', 
        N'ANALITICA', 
        N'Dominio central para modelos predictivos, KPIs y tableros estratégicos institucionales.',
        N'SourceAligned',
        (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'data-office'), 
        (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'admin'),       
        N'PENDIENTE'
    );
END

-- Le colgamos la etiqueta 'CERTIFICACION.Gold' al Dominio
INSERT INTO gob.dominio_tag (id_dominio, tag_id)
VALUES (
    (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'ANALITICA'),
    (SELECT tag_id FROM gob_tag t INNER JOIN gob_tag_category c ON t.tag_category_id = c.tag_category_id WHERE c.category_code = 'CERTIFICACION' AND t.tag_code = 'Gold')
);

-- ==============================================================================
-- 4. CREACIÓN DEL GLOSARIO (Conectado al Dominio Analítica)
-- ==============================================================================
IF NOT EXISTS (SELECT 1 FROM gob_glossary_term WHERE term_fqn = 'GlosarioAnalitica.IndiceMortalidad')
BEGIN
    INSERT INTO gob_glossary_term (term_fqn, glossary_name, term_name, display_name, definition_text)
    VALUES (
        N'GlosarioAnalitica.IndiceMortalidad', 
        N'GlosarioAnalitica', 
        N'IndiceMortalidad', 
        N'Índice de Mortalidad Hospitalaria', 
        N'Proporción de defunciones ocurridas en un periodo respecto al total de egresos hospitalarios.'
    );
END

-- Lo encolamos para Python y lo atamos al dominio ANALITICA
IF NOT EXISTS (SELECT 1 FROM gob.terminos_gobernados WHERE termino_fqn = 'GlosarioAnalitica.IndiceMortalidad')
BEGIN
    INSERT INTO gob.terminos_gobernados (termino_fqn, estado_sync, id_dominio, id_owner)
    VALUES (
        N'GlosarioAnalitica.IndiceMortalidad',
        N'PENDIENTE',
        (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'ANALITICA'),
        (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'admin')
    );
END
ELSE
BEGIN
    UPDATE gob.terminos_gobernados 
    SET estado_sync = 'PENDIENTE', id_dominio = (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'ANALITICA')
    WHERE termino_fqn = 'GlosarioAnalitica.IndiceMortalidad';
END

-- ==============================================================================
-- 5. ASIGNAR UNA TABLA FÍSICA A ESTE DOMINIO
-- ==============================================================================
DECLARE @fqn_tabla NVARCHAR(700) = 'DATOS_HOSPITAL.analytics.vw_ocupacion_camas'; 

IF EXISTS (SELECT 1 FROM gob.tablas_gobernadas WHERE tabla_fqn = @fqn_tabla)
BEGIN
    UPDATE gob.tablas_gobernadas
    SET 
        estado_sync = 'PENDIENTE',
        id_dominio = (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'ANALITICA')
    WHERE tabla_fqn = @fqn_tabla;
END
GO

---------------------------------------------------------------------------------------------------------------------------
USE [gobernanza_v2];
GO

-- ==============================================================================
-- 1. CREAR TABLAS PARA SUBDOMINIOS Y PRODUCTOS DE DATOS
-- ==============================================================================
CREATE TABLE gob.subdominios (
    id_subdominio INT IDENTITY(1,1) PRIMARY KEY,
    id_dominio_padre INT FOREIGN KEY REFERENCES gob.dominios(id_dominio),
    subdomain_code NVARCHAR(100) UNIQUE NOT NULL,
    nombre NVARCHAR(150),
    descripcion NVARCHAR(2000),
    estado_sync NVARCHAR(20) DEFAULT 'PENDIENTE',
    ometa_subdomain_id NVARCHAR(36),
    id_owner INT FOREIGN KEY REFERENCES gob.responsables(id_responsable),
    id_expert INT FOREIGN KEY REFERENCES gob.responsables(id_responsable),
    fechaultimosync DATETIME2
);
GO

CREATE TABLE gob.productos_datos (
    id_producto INT IDENTITY(1,1) PRIMARY KEY,
    id_dominio INT FOREIGN KEY REFERENCES gob.dominios(id_dominio),
    product_code NVARCHAR(100) UNIQUE NOT NULL,
    nombre NVARCHAR(150),
    descripcion NVARCHAR(2000),
    estado_sync NVARCHAR(20) DEFAULT 'PENDIENTE',
    ometa_product_id NVARCHAR(36),
    id_owner INT FOREIGN KEY REFERENCES gob.responsables(id_responsable),
    id_expert INT FOREIGN KEY REFERENCES gob.responsables(id_responsable),
    fechaultimosync DATETIME2
);
GO

-- ==============================================================================
-- 2. DML: INSERCIÓN DEL SET DE DATOS PARA LA DEMO
-- ==============================================================================
-- Insertar un Subdominio atado a "ANALITICA"
INSERT INTO gob.subdominios (id_dominio_padre, subdomain_code, nombre, descripcion, id_owner, id_expert)
VALUES (
    (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'ANALITICA'),
    'BI_FINANCIERO', 
    'BI Financiero', 
    'Subdominio especializado en tableros y KPIs financieros del hospital.',
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'data-office'),
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'admin')
);

-- Insertar un Producto de Datos (Data Product) atado a "ANALITICA"
INSERT INTO gob.productos_datos (id_dominio, product_code, nombre, descripcion, id_owner, id_expert)
VALUES (
    (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'ANALITICA'),
    'PRODUCTO_VENTAS_360', 
    'Visión 360 Hospitalaria', 
    'Producto de datos certificado listo para ser consumido por analistas.',
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'data-office'),
    (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'admin')
);
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
USE [gobernanza_v2];
GO

-- ==============================================================================
-- FASE 1: DESPERTAR DOMINIOS (Ponemos todos en PENDIENTE para forzar el PUSH)
-- ==============================================================================
UPDATE gob.dominios 
SET estado_sync = 'PENDIENTE'
WHERE domain_code IN ('SALUD', 'FINANZAS', 'ANALITICA', 'OPERACIONES', 'TECNOLOGIA');
GO

-- ==============================================================================
-- FASE 2: EXPANSIÓN MASIVA DE SUBDOMINIOS
-- ==============================================================================
-- Subdominios Clínicos
IF NOT EXISTS (SELECT 1 FROM gob.subdominios WHERE subdomain_code = 'URGENCIAS')
    INSERT INTO gob.subdominios (id_dominio_padre, subdomain_code, nombre, descripcion, id_owner, estado_sync)
    VALUES ((SELECT id_dominio FROM gob.dominios WHERE domain_code = 'SALUD'), 'URGENCIAS', 'Urgencias Médicas', 'Gestión de pacientes críticos y triage.', (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'team-salud'), 'PENDIENTE');

IF NOT EXISTS (SELECT 1 FROM gob.subdominios WHERE subdomain_code = 'QUIROFANOS')
    INSERT INTO gob.subdominios (id_dominio_padre, subdomain_code, nombre, descripcion, id_owner, estado_sync)
    VALUES ((SELECT id_dominio FROM gob.dominios WHERE domain_code = 'SALUD'), 'QUIROFANOS', 'Gestión de Quirófanos', 'Programación y control quirúrgico.', (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'team-salud'), 'PENDIENTE');

-- Subdominios Financieros
IF NOT EXISTS (SELECT 1 FROM gob.subdominios WHERE subdomain_code = 'FACTURACION_E')
    INSERT INTO gob.subdominios (id_dominio_padre, subdomain_code, nombre, descripcion, id_owner, estado_sync)
    VALUES ((SELECT id_dominio FROM gob.dominios WHERE domain_code = 'FINANZAS'), 'FACTURACION_E', 'Facturación Electrónica', 'Procesamiento de CFDI y pólizas.', (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'team-finanzas'), 'PENDIENTE');

-- Forzar actualización si ya existían
UPDATE gob.subdominios SET estado_sync = 'PENDIENTE';
GO

-- ==============================================================================
-- FASE 3: EXPANSIÓN MASIVA DE PRODUCTOS DE DATOS
-- ==============================================================================
IF NOT EXISTS (SELECT 1 FROM gob.productos_datos WHERE product_code = 'DP_PACIENTE_360')
    INSERT INTO gob.productos_datos (id_dominio, product_code, nombre, descripcion, id_owner, estado_sync)
    VALUES ((SELECT id_dominio FROM gob.dominios WHERE domain_code = 'SALUD'), 'DP_PACIENTE_360', 'Expediente Clínico 360', 'Visión integral del paciente, historia clínica y laboratorios integrados.', (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'team-salud'), 'PENDIENTE');

IF NOT EXISTS (SELECT 1 FROM gob.productos_datos WHERE product_code = 'DP_PREDICTIVO_OCUPACION')
    INSERT INTO gob.productos_datos (id_dominio, product_code, nombre, descripcion, id_owner, estado_sync)
    VALUES ((SELECT id_dominio FROM gob.dominios WHERE domain_code = 'ANALITICA'), 'DP_PREDICTIVO_OCUPACION', 'Modelo Predictivo de Camas', 'Proyecciones de ocupación hospitalaria basadas en ML.', (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'data-office'), 'PENDIENTE');

IF NOT EXISTS (SELECT 1 FROM gob.productos_datos WHERE product_code = 'DP_REVENUE_CYCLE')
    INSERT INTO gob.productos_datos (id_dominio, product_code, nombre, descripcion, id_owner, estado_sync)
    VALUES ((SELECT id_dominio FROM gob.dominios WHERE domain_code = 'FINANZAS'), 'DP_REVENUE_CYCLE', 'Ciclo de Ingresos Financieros', 'Producto de datos certificado para auditorías de facturación.', (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'team-finanzas'), 'PENDIENTE');

-- Forzar actualización si ya existían
UPDATE gob.productos_datos SET estado_sync = 'PENDIENTE';
GO

-- ==============================================================================
-- FASE 4: MAPEO INTELIGENTE Y MASIVO DE LAS 41 TABLAS
-- ==============================================================================
-- 4.1 Inserción automática al diccionario (gob_entity) de todas las tablas descubiertas
INSERT INTO gob_entity (entity_fqn, display_name, business_description, data_classification)
SELECT 
    tabla_fqn,
    nombre_tabla,
    'Tabla extraída automáticamente del motor hospitalario. Contiene registros de ' + nombre_tabla,
    'INTERNAL'
FROM gob.tablas_gobernadas
WHERE tabla_fqn NOT IN (SELECT entity_fqn FROM gob_entity);

-- 4.2 Reglas de ruteo inteligentes: Asignamos Dominio y Owner basados en el nombre del esquema en el FQN
-- Tablas Clínicas -> Dominio SALUD
UPDATE gob.tablas_gobernadas 
SET id_dominio = (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'SALUD'),
    id_responsable = (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'team-salud'),
    estado_sync = 'PENDIENTE'
WHERE tabla_fqn LIKE '%clinica%';

-- Tablas de Facturación -> Dominio FINANZAS
UPDATE gob.tablas_gobernadas 
SET id_dominio = (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'FINANZAS'),
    id_responsable = (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'team-finanzas'),
    estado_sync = 'PENDIENTE'
WHERE tabla_fqn LIKE '%billing%';

-- Tablas de Analítica -> Dominio ANALITICA
UPDATE gob.tablas_gobernadas 
SET id_dominio = (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'ANALITICA'),
    id_responsable = (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'data-office'),
    estado_sync = 'PENDIENTE'
WHERE tabla_fqn LIKE '%analytics%';

-- Tablas de Catálogos -> Dominio OPERACIONES
UPDATE gob.tablas_gobernadas 
SET id_dominio = (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'OPERACIONES'),
    id_responsable = (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'admin'),
    estado_sync = 'PENDIENTE'
WHERE tabla_fqn LIKE '%catalogo%';

-- Tablas Core/Meta -> Dominio TECNOLOGIA
UPDATE gob.tablas_gobernadas 
SET id_dominio = (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'TECNOLOGIA'),
    id_responsable = (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'soc'),
    estado_sync = 'PENDIENTE'
WHERE tabla_fqn LIKE '%core%' OR tabla_fqn LIKE '%meta%';
GO

-- ==============================================================================
-- FASE 5: EXPANSIÓN MASIVA DE GLOSARIOS
-- ==============================================================================
-- Limpiar términos de prueba anteriores si existen
DELETE FROM gob.terminos_gobernados WHERE termino_fqn LIKE 'GlosarioDemo%';
DELETE FROM gob_glossary_term WHERE term_fqn LIKE 'GlosarioDemo%';

-- Insertar Diccionario de Glosarios
INSERT INTO gob_glossary_term (term_fqn, glossary_name, term_name, display_name, definition_text) VALUES
('GlosarioDemoClinica.DiagnosticoPrimario', 'GlosarioDemoClinica', 'DiagnosticoPrimario', 'Diagnóstico Primario', 'Condición principal por la que el paciente fue ingresado.'),
('GlosarioDemoClinica.Triage', 'GlosarioDemoClinica', 'Triage', 'Nivel de Triage', 'Clasificación de la gravedad de la urgencia del paciente.'),
('GlosarioDemoClinica.NotaEvolucion', 'GlosarioDemoClinica', 'NotaEvolucion', 'Nota de Evolución', 'Registro diario de la mejoría o deterioro del paciente.'),
('GlosarioDemoFinanzas.MontoFacturado', 'GlosarioDemoFinanzas', 'MontoFacturado', 'Monto Facturado', 'Total de la factura emitida sin considerar retenciones.'),
('GlosarioDemoFinanzas.AseguradoraPrincipal', 'GlosarioDemoFinanzas', 'AseguradoraPrincipal', 'Aseguradora Principal', 'Entidad responsable de la cobertura de la póliza.'),
('GlosarioDemoOperaciones.CamaCensable', 'GlosarioDemoOperaciones', 'CamaCensable', 'Cama Censable', 'Cama instalada en el área de hospitalización que genera días estancia.');

-- Insertar al Motor de Sincronización
INSERT INTO gob.terminos_gobernados (termino_fqn, estado_sync, id_dominio, id_owner) VALUES
('GlosarioDemoClinica.DiagnosticoPrimario', 'PENDIENTE', (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'SALUD'), (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'team-salud')),
('GlosarioDemoClinica.Triage', 'PENDIENTE', (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'SALUD'), (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'team-salud')),
('GlosarioDemoClinica.NotaEvolucion', 'PENDIENTE', (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'SALUD'), (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'team-salud')),
('GlosarioDemoFinanzas.MontoFacturado', 'PENDIENTE', (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'FINANZAS'), (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'team-finanzas')),
('GlosarioDemoFinanzas.AseguradoraPrincipal', 'PENDIENTE', (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'FINANZAS'), (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'team-finanzas')),
('GlosarioDemoOperaciones.CamaCensable', 'PENDIENTE', (SELECT id_dominio FROM gob.dominios WHERE domain_code = 'OPERACIONES'), (SELECT id_responsable FROM gob.responsables WHERE nombre_usuario = 'admin'));
GO


-- Forza la resincronización de todas las tablas
UPDATE gob.tablas_gobernadas SET estado_sync = 'PENDIENTE';



USE [gobernanza_v2];
GO

-- Detalle de Dominios
SELECT domain_code AS [Código Dominio], nombre AS [Nombre], estado_sync AS [Estatus], fechaultimosync AS [Última Sync]
FROM gob.dominios
ORDER BY CASE WHEN estado_sync = 'ERROR' THEN 1 WHEN estado_sync = 'PENDIENTE' THEN 2 ELSE 3 END, fechaultimosync DESC;

-- Detalle de Subdominios
SELECT subdomain_code AS [Código Subdominio], nombre AS [Nombre], estado_sync AS [Estatus], fechaultimosync AS [Última Sync]
FROM gob.subdominios
ORDER BY CASE WHEN estado_sync = 'ERROR' THEN 1 WHEN estado_sync = 'PENDIENTE' THEN 2 ELSE 3 END, fechaultimosync DESC;

-- Detalle de Data Products
SELECT product_code AS [Código Producto], nombre AS [Nombre], estado_sync AS [Estatus], fechaultimosync AS [Última Sync]
FROM gob.productos_datos
ORDER BY CASE WHEN estado_sync = 'ERROR' THEN 1 WHEN estado_sync = 'PENDIENTE' THEN 2 ELSE 3 END, fechaultimosync DESC;


-- Detalle de Tablas Gobernadas
SELECT tabla_fqn AS [FQN de la Tabla], nombre_tabla AS [Nombre], estado_sync AS [Estatus], fechaultimosync AS [Última Sync]
FROM gob.tablas_gobernadas
ORDER BY CASE WHEN estado_sync = 'ERROR' THEN 1 WHEN estado_sync = 'PENDIENTE' THEN 2 ELSE 3 END, fechaultimosync DESC;

-- Detalle de Términos de Glosario
SELECT termino_fqn AS [FQN del Término], estado_sync AS [Estatus], fechaultimosync AS [Última Sync]
FROM gob.terminos_gobernados
ORDER BY CASE WHEN estado_sync = 'ERROR' THEN 1 WHEN estado_sync = 'PENDIENTE' THEN 2 ELSE 3 END, fechaultimosync DESC;


USE [gobernanza_v2];
GO

SELECT 
    Tipo_Activo,
    estado_sync AS Estatus,
    COUNT(*) AS Total
FROM (
    SELECT '1. Dominios' AS Tipo_Activo, estado_sync FROM gob.dominios
    UNION ALL
    SELECT '2. Subdominios' AS Tipo_Activo, estado_sync FROM gob.subdominios
    UNION ALL
    SELECT '3. Data Products' AS Tipo_Activo, estado_sync FROM gob.productos_datos
    UNION ALL
    SELECT '4. Tablas Físicas' AS Tipo_Activo, estado_sync FROM gob.tablas_gobernadas
    UNION ALL
    SELECT '5. Glosarios' AS Tipo_Activo, estado_sync FROM gob.terminos_gobernados
) AS Consolidado
GROUP BY 
    Tipo_Activo, estado_sync
ORDER BY 
    Tipo_Activo, estado_sync;


    USE [gobernanza_v2];
GO

SELECT 
    'Dominio' AS [Tipo Activo], domain_code AS [Identificador], nombre AS [Nombre/Descripción], estado_sync AS [Estatus]
FROM gob.dominios WHERE estado_sync IN ('PENDIENTE', 'ERROR')
UNION ALL
SELECT 
    'Subdominio', subdomain_code, nombre, estado_sync
FROM gob.subdominios WHERE estado_sync IN ('PENDIENTE', 'ERROR')
UNION ALL
SELECT 
    'Data Product', product_code, nombre, estado_sync
FROM gob.productos_datos WHERE estado_sync IN ('PENDIENTE', 'ERROR')
UNION ALL
SELECT 
    'Tabla', tabla_fqn, nombre_tabla, estado_sync
FROM gob.tablas_gobernadas WHERE estado_sync IN ('PENDIENTE', 'ERROR')
UNION ALL
SELECT 
    'Término Glosario', termino_fqn, 'N/A', estado_sync
FROM gob.terminos_gobernados WHERE estado_sync IN ('PENDIENTE', 'ERROR');