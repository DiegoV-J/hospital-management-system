USE [DATOS_HOSPITAL];
GO
SET NOCOUNT ON;
GO

-- Limpieza previa: solo tablas que sí aparecen en tu script original
DELETE FROM billing.pago;
GO
DELETE FROM billing.detalle_factura;
GO
DELETE FROM billing.factura;
GO
DELETE FROM clinica.administracion_medicamento;
GO
DELETE FROM clinica.signos_vitales;
GO
DELETE FROM clinica.resultado_laboratorio;
GO
DELETE FROM clinica.orden_laboratorio;
GO
DELETE FROM clinica.signos_vitales;
GO
DELETE FROM clinica.cirugia;
GO
DELETE FROM clinica.hospitalizacion;
GO
DELETE FROM clinica.receta;
GO
DELETE FROM clinica.diagnostico_paciente;
GO
DELETE FROM clinica.consulta;
GO
DELETE FROM clinica.cita;
GO
DELETE FROM core.cama;
GO
DELETE FROM core.enfermero;
GO
DELETE FROM core.medico;
GO
DELETE FROM core.paciente_contacto_emergencia;
GO
DELETE FROM core.paciente;
GO
DELETE FROM catalogo.tipo_estudio_lab;
GO
DELETE FROM catalogo.procedimiento;
GO
DELETE FROM catalogo.diagnostico_cie10;
GO
DELETE FROM catalogo.medicamento;
GO
DELETE FROM catalogo.aseguradora;
GO
DELETE FROM catalogo.metodo_pago;
GO
DELETE FROM catalogo.estado_pago;
GO
DELETE FROM catalogo.estado_hospitalizacion;
GO
DELETE FROM catalogo.tipo_consulta;
GO
DELETE FROM catalogo.estado_cita;
GO
DELETE FROM catalogo.tipo_cama;
GO
DELETE FROM catalogo.area;
GO
DELETE FROM catalogo.tipo_sangre;
GO
DELETE FROM catalogo.especialidad;
GO
DELETE FROM meta.ingestion_batch;
GO
DELETE FROM meta.data_source;
GO

-- Reinicio de identidades
DBCC CHECKIDENT ('meta.data_source', RESEED, 0);
GO
DBCC CHECKIDENT ('meta.ingestion_batch', RESEED, 0);
GO
DBCC CHECKIDENT ('catalogo.especialidad', RESEED, 0);
GO
DBCC CHECKIDENT ('catalogo.tipo_sangre', RESEED, 0);
GO
DBCC CHECKIDENT ('catalogo.area', RESEED, 0);
GO
DBCC CHECKIDENT ('catalogo.tipo_cama', RESEED, 0);
GO
DBCC CHECKIDENT ('catalogo.estado_cita', RESEED, 0);
GO
DBCC CHECKIDENT ('catalogo.tipo_consulta', RESEED, 0);
GO
DBCC CHECKIDENT ('catalogo.estado_hospitalizacion', RESEED, 0);
GO
DBCC CHECKIDENT ('catalogo.estado_pago', RESEED, 0);
GO
DBCC CHECKIDENT ('catalogo.metodo_pago', RESEED, 0);
GO
DBCC CHECKIDENT ('catalogo.aseguradora', RESEED, 0);
GO
DBCC CHECKIDENT ('catalogo.medicamento', RESEED, 0);
GO
DBCC CHECKIDENT ('catalogo.diagnostico_cie10', RESEED, 0);
GO
DBCC CHECKIDENT ('catalogo.procedimiento', RESEED, 0);
GO
DBCC CHECKIDENT ('catalogo.tipo_estudio_lab', RESEED, 0);
GO
DBCC CHECKIDENT ('core.paciente', RESEED, 0);
GO
DBCC CHECKIDENT ('core.paciente_contacto_emergencia', RESEED, 0);
GO
DBCC CHECKIDENT ('core.medico', RESEED, 0);
GO
DBCC CHECKIDENT ('core.enfermero', RESEED, 0);
GO
DBCC CHECKIDENT ('core.cama', RESEED, 0);
GO
DBCC CHECKIDENT ('clinica.cita', RESEED, 0);
GO
DBCC CHECKIDENT ('clinica.consulta', RESEED, 0);
GO
DBCC CHECKIDENT ('clinica.diagnostico_paciente', RESEED, 0);
GO
DBCC CHECKIDENT ('clinica.receta', RESEED, 0);
GO
DBCC CHECKIDENT ('clinica.hospitalizacion', RESEED, 0);
GO
DBCC CHECKIDENT ('clinica.cirugia', RESEED, 0);
GO
DBCC CHECKIDENT ('clinica.signos_vitales_hospitalizacion', RESEED, 0);
GO
DBCC CHECKIDENT ('clinica.orden_laboratorio', RESEED, 0);
GO
DBCC CHECKIDENT ('clinica.resultado_laboratorio', RESEED, 0);
GO
DBCC CHECKIDENT ('clinica.traslado', RESEED, 0);
GO
DBCC CHECKIDENT ('clinica.administracion_medicamento', RESEED, 0);
GO
DBCC CHECKIDENT ('billing.factura', RESEED, 0);
GO
DBCC CHECKIDENT ('billing.detalle_factura', RESEED, 0);
GO
DBCC CHECKIDENT ('billing.pago', RESEED, 0);
GO

USE [DATOS_HOSPITAL];
GO

-- ============================================================
-- 1. META.DATA_SOURCE
-- ============================================================
INSERT INTO meta.data_source (source_name, source_type, environment_name, owner_team, description)
VALUES
(N'HIS_PRINCIPAL',       N'EHR',         N'PROD', N'TI-Sistemas',   N'Sistema de información hospitalario principal'),
(N'LAB_EXTERNO',         N'API_REST',     N'PROD', N'TI-Laboratorio',N'Laboratorio clínico externo'),
(N'FARMACIA',            N'DB_ORACLE',    N'PROD', N'TI-Farmacia',   N'Sistema de farmacia interna'),
(N'BILLING_SAP',         N'SAP',          N'PROD', N'TI-Finanzas',   N'SAP módulo de facturación'),
(N'HIS_LEGACY',          N'CSV',          N'DEV',  N'TI-Migracion',  N'Migración histórica de datos'),
(N'WEARABLES_IOT',       N'MQTT',         N'DEV',  N'TI-IoT',        N'Dispositivos de monitoreo IoT'),
(N'APP_CITAS',           N'API_REST',     N'PROD', N'TI-Pacientes',  N'App móvil de agendamiento'),
(N'PORTAL_MEDICO',       N'WEB',          N'PROD', N'TI-Clinica',    N'Portal web para médicos'),
(N'ASEGURADORAS_EDI',    N'EDI',          N'PROD', N'TI-Seguros',    N'Intercambio electrónico con aseguradoras'),
(N'IMAGENOLOGIA',        N'HL7_FHIR',     N'PROD', N'TI-Imagen',     N'Sistema de imagenología'),
(N'QUIROFANO',           N'DB_SQL',       N'PROD', N'TI-Quirofano',  N'Gestión de quirófanos'),
(N'UCI',                 N'DB_SQL',       N'PROD', N'TI-UCI',        N'Unidad de cuidados intensivos'),
(N'URGENCIAS',           N'API_REST',     N'PROD', N'TI-Urgencias',  N'Sistema de urgencias'),
(N'NUTRICION',           N'CSV',          N'DEV',  N'TI-Nutricion',  N'Módulo de nutrición hospitalaria'),
(N'REHABILITACION',      N'WEB',          N'PROD', N'TI-Rehab',      N'Sistema de rehabilitación'),
(N'BANCO_SANGRE',        N'DB_SQL',       N'PROD', N'TI-BancSangre', N'Banco de sangre'),
(N'ENDOSCOPIA',          N'HL7_FHIR',     N'DEV',  N'TI-Endoscopia', N'Unidad de endoscopia'),
(N'CARDIOLOGIA',         N'API_REST',     N'PROD', N'TI-Cardio',     N'Monitoreo cardiológico'),
(N'ONCOLOGIA',           N'DB_SQL',       N'PROD', N'TI-Onco',       N'Sistema oncológico'),
(N'NEONATOLOGIA',        N'DB_SQL',       N'PROD', N'TI-Neo',        N'Sistema de neonatología');
GO

-- ============================================================
-- 2. META.INGESTION_BATCH  (depende de data_source 1..20)
-- ============================================================
INSERT INTO meta.ingestion_batch
    (data_source_id, batch_name, extraction_started_at, extraction_finished_at,
     load_started_at, load_finished_at, batch_status,
     records_received, records_loaded, records_rejected, execution_notes)
VALUES
(1,  N'HIS_BATCH_20260101', '2026-01-01 01:00', '2026-01-01 01:30', '2026-01-01 01:35', '2026-01-01 02:00', N'SUCCESS', 5000, 4990, 10, N'Carga inicial enero'),
(1,  N'HIS_BATCH_20260201', '2026-02-01 01:00', '2026-02-01 01:25', '2026-02-01 01:30', '2026-02-01 01:55', N'SUCCESS', 4800, 4800, 0,  N'Carga febrero sin errores'),
(2,  N'LAB_BATCH_20260101', '2026-01-01 02:00', '2026-01-01 02:10', '2026-01-01 02:15', '2026-01-01 02:20', N'SUCCESS', 300, 295, 5,   N'Resultados lab enero'),
(3,  N'FARM_BATCH_20260101','2026-01-01 03:00', '2026-01-01 03:05', '2026-01-01 03:10', '2026-01-01 03:15', N'SUCCESS', 800, 800, 0,   N'Inventario farmacia'),
(4,  N'BILLING_20260115',   '2026-01-15 04:00', '2026-01-15 04:20', '2026-01-15 04:25', '2026-01-15 04:50', N'SUCCESS', 1200, 1195, 5, N'Facturas quincenal'),
(5,  N'LEGACY_MIGRACION_01','2026-01-05 00:00', '2026-01-05 02:00', NULL,               NULL,               N'FAILED',  9000, 0, 9000, N'Error de encoding'),
(6,  N'IOT_BATCH_20260201', '2026-02-01 06:00', '2026-02-01 06:02', '2026-02-01 06:03', '2026-02-01 06:04', N'SUCCESS', 5500, 5500, 0,  N'Signos vitales IoT'),
(7,  N'CITAS_20260301',     '2026-03-01 00:00', '2026-03-01 00:05', '2026-03-01 00:06', '2026-03-01 00:10', N'SUCCESS', 650, 648, 2,   N'Citas app marzo'),
(8,  N'PORTAL_20260301',    '2026-03-01 01:00', '2026-03-01 01:10', '2026-03-01 01:12', '2026-03-01 01:20', N'SUCCESS', 400, 400, 0,   N'Notas médicas portal'),
(9,  N'ASEG_20260401',      '2026-04-01 00:00', '2026-04-01 00:15', '2026-04-01 00:20', '2026-04-01 00:40', N'PARTIAL', 200, 190, 10,  N'10 registros sin mapeo'),
(10, N'IMG_BATCH_20260401', '2026-04-01 02:00', '2026-04-01 02:30', '2026-04-01 02:35', '2026-04-01 03:00', N'SUCCESS', 300, 300, 0,   N'Estudios imagenología'),
(11, N'QUIRO_20260501',     '2026-05-01 01:00', '2026-05-01 01:10', '2026-05-01 01:15', '2026-05-01 01:25', N'SUCCESS', 120, 120, 0,   N'Registros quirófano mayo'),
(12, N'UCI_20260501',       '2026-05-01 02:00', '2026-05-01 02:05', '2026-05-01 02:06', '2026-05-01 02:10', N'SUCCESS', 80,  80,  0,   N'Monitoreo UCI'),
(13, N'URG_20260501',       '2026-05-01 03:00', '2026-05-01 03:05', '2026-05-01 03:06', '2026-05-01 03:10', N'RUNNING', 400, 350, 0,   N'En proceso'),
(14, N'NUTRI_20260601',     '2026-06-01 01:00', '2026-06-01 01:05', '2026-06-01 01:06', '2026-06-01 01:08', N'SUCCESS', 60,  60,  0,   N'Dietas hospitalizados'),
(15, N'REHAB_20260601',     '2026-06-01 02:00', '2026-06-01 02:10', '2026-06-01 02:12', '2026-06-01 02:20', N'SUCCESS', 150, 148, 2,   N'Sesiones rehabilitación'),
(16, N'BSANGRE_20260601',   '2026-06-01 03:00', '2026-06-01 03:05', '2026-06-01 03:06', '2026-06-01 03:10', N'SUCCESS', 90,  90,  0,   N'Banco de sangre'),
(17, N'ENDO_20260601',      '2026-06-01 04:00', '2026-06-01 04:10', NULL,               NULL,               N'PENDING', 40,  0,   0,   N'En espera de carga'),
(18, N'CARDIO_20260601',    '2026-06-01 05:00', '2026-06-01 05:15', '2026-06-01 05:16', '2026-06-01 05:25', N'SUCCESS', 200, 200, 0,   N'Holter y ecocardiogramas'),
(19, N'ONCO_20260601',      '2026-06-01 06:00', '2026-06-01 06:10', '2026-06-01 06:12', '2026-06-01 06:20', N'SUCCESS', 110, 109, 1,   N'1 registro duplicado'),
(20, N'NEO_20260601',       '2026-06-01 07:00', '2026-06-01 07:05', '2026-06-01 07:06', '2026-06-01 07:10', N'SUCCESS', 55,  55,  0,   N'Registros neonatología');
GO

-- ============================================================
-- 3. CATALOGO.ESPECIALIDAD
-- ============================================================
INSERT INTO catalogo.especialidad (codigo, nombre, descripcion, nivel_atencion)
VALUES
(N'MED_GEN',   N'Medicina General',           N'Atención médica de primer nivel',                      N'PRIMARIO'),
(N'CARDIO',    N'Cardiología',                N'Enfermedades del corazón y sistema vascular',           N'SECUNDARIO'),
(N'ORTOP',     N'Ortopedia',                  N'Trastornos del sistema musculoesquelético',             N'SECUNDARIO'),
(N'PEDIAT',    N'Pediatría',                  N'Atención médica de niños y adolescentes',               N'PRIMARIO'),
(N'GINEC',     N'Ginecología',                N'Salud femenina y sistema reproductor',                  N'SECUNDARIO'),
(N'NEUROL',    N'Neurología',                 N'Enfermedades del sistema nervioso',                     N'TERCIARIO'),
(N'ONCOL',     N'Oncología',                  N'Diagnóstico y tratamiento del cáncer',                  N'TERCIARIO'),
(N'CIRGEN',    N'Cirugía General',            N'Procedimientos quirúrgicos generales',                  N'SECUNDARIO'),
(N'DERMAT',    N'Dermatología',               N'Enfermedades de la piel',                               N'SECUNDARIO'),
(N'PSIQUIAT',  N'Psiquiatría',                N'Trastornos mentales y conductuales',                    N'SECUNDARIO'),
(N'ENDOCR',    N'Endocrinología',             N'Trastornos hormonales y metabólicos',                   N'SECUNDARIO'),
(N'GASTR',     N'Gastroenterología',          N'Enfermedades del sistema digestivo',                    N'SECUNDARIO'),
(N'NEFROL',    N'Nefrología',                 N'Enfermedades renales',                                  N'TERCIARIO'),
(N'PULMON',    N'Neumología',                 N'Enfermedades del sistema respiratorio',                 N'SECUNDARIO'),
(N'OFTALM',    N'Oftalmología',               N'Enfermedades del ojo y la visión',                     N'SECUNDARIO'),
(N'UROL',      N'Urología',                   N'Enfermedades del tracto urinario',                     N'SECUNDARIO'),
(N'HEMATOL',   N'Hematología',                N'Enfermedades de la sangre',                            N'TERCIARIO'),
(N'REUMAT',    N'Reumatología',               N'Enfermedades autoinmunes y del tejido conectivo',      N'SECUNDARIO'),
(N'NEOCIR',    N'Neurocirugía',               N'Cirugía del sistema nervioso',                         N'TERCIARIO'),
(N'ANEST',     N'Anestesiología',             N'Manejo anestésico perioperatorio',                     N'SECUNDARIO');
GO

-- ============================================================
-- 4. CATALOGO.TIPO_SANGRE
-- ============================================================
INSERT INTO catalogo.tipo_sangre (tipo, descripcion, is_rh_negative)
VALUES
(N'A+',  N'Tipo A Rh positivo',   0),
(N'A-',  N'Tipo A Rh negativo',   1),
(N'B+',  N'Tipo B Rh positivo',   0),
(N'B-',  N'Tipo B Rh negativo',   1),
(N'AB+', N'Tipo AB Rh positivo',  0),
(N'AB-', N'Tipo AB Rh negativo',  1),
(N'O+',  N'Tipo O Rh positivo',   0),
(N'O-',  N'Tipo O Rh negativo',   1);
GO

-- ============================================================
-- 5. CATALOGO.AREA
-- ============================================================
INSERT INTO catalogo.area (codigo, nombre_area, edificio, piso, capacidad_camas, es_critica)
VALUES
(N'URG',   N'Urgencias',               N'Torre A', 1, 20, 1),
(N'UCI',   N'Unidad de Cuidados Intensivos', N'Torre A', 2, 10, 1),
(N'CIRUG', N'Cirugía General',         N'Torre B', 3, 15, 0),
(N'GINE',  N'Ginecología y Obstetricia',N'Torre B', 2, 20, 0),
(N'PEDIAT',N'Pediatría',               N'Torre C', 1, 18, 0),
(N'CARDIO',N'Cardiología',             N'Torre A', 3, 12, 1),
(N'NEUROL', N'Neurología',             N'Torre C', 2, 10, 0),
(N'ONCOL', N'Oncología',               N'Torre D', 1, 15, 0),
(N'ORTOP', N'Ortopedia',               N'Torre B', 1, 14, 0),
(N'DERMAT',N'Dermatología',            N'Torre D', 2, 6,  0),
(N'PSIQ',  N'Psiquiatría',             N'Torre E', 1, 12, 0),
(N'ENDOCR',N'Endocrinología',          N'Torre D', 3, 8,  0),
(N'GASTR', N'Gastroenterología',       N'Torre C', 3, 10, 0),
(N'NEFROL',N'Nefrología',              N'Torre A', 4, 8,  1),
(N'PULMON',N'Neumología',              N'Torre C', 4, 10, 0),
(N'LAB',   N'Laboratorio Clínico',     N'Torre A', 0, 0,  0),
(N'IMG',   N'Imagenología',            N'Torre B', 0, 0,  0),
(N'QUIRO', N'Quirófano',               N'Torre B', 4, 0,  1),
(N'NEO',   N'Neonatología',            N'Torre C', 2, 10, 1),
(N'REHAB', N'Rehabilitación',          N'Torre E', 2, 5,  0);
GO

-- ============================================================
-- 6. CATALOGO.TIPO_CAMA
-- ============================================================
INSERT INTO catalogo.tipo_cama (codigo, nombre, descripcion, requiere_monitoreo, costo_dia_base)
VALUES
(N'TCSTD',  N'Estándar',           N'Cama hospitalaria estándar',                          0, 800.00),
(N'TCSEMI', N'Semiprivada',        N'Cama en habitación compartida con baño',               0, 1200.00),
(N'TCPRIV', N'Privada',            N'Cama en habitación individual con baño',               0, 2500.00),
(N'TCUCI',  N'UCI',                N'Cama de unidad de cuidados intensivos',                1, 8000.00),
(N'TCASL',  N'Aislamiento',        N'Cama con cuarto de aislamiento presión negativa',      1, 5000.00),
(N'TCPEDI', N'Pediátrica',         N'Cama para pacientes menores de 14 años',               0, 900.00),
(N'TCNEO',  N'Neonatal',           N'Incubadora o cama neonatal',                           1, 6000.00),
(N'TCOBS',  N'Obstétrica',         N'Cama para labor y parto',                              0, 2000.00),
(N'TCREHA', N'Rehabilitación',     N'Cama en área de rehabilitación',                       0, 700.00),
(N'TCONCO', N'Oncológica',         N'Cama con soporte para quimioterapia',                  0, 3500.00),
(N'TCDIAL', N'Diálisis',           N'Sillón-cama para sesiones de diálisis',                1, 4000.00),
(N'TCQUIRO',N'Quirúrgica',         N'Mesa quirúrgica',                                      1, 12000.00),
(N'TCCARD', N'Cardiológica',       N'Cama con monitoreo cardíaco continuo',                 1, 7000.00),
(N'TCCAMB', N'Camilla de traslado',N'Camilla para traslado interno',                        0, 200.00),
(N'TCLARGA',N'Estancia prolongada',N'Cama para estancias mayores a 30 días',               0, 1000.00),
(N'TCDCIR', N'Day Surgery',        N'Cama para cirugía ambulatoria de día',                 0, 1800.00),
(N'TCPSI',  N'Psiquiátrica',       N'Cama en unidad de salud mental',                       0, 1500.00),
(N'TCURG',  N'Urgencias',          N'Camilla de urgencias con rieles y monitor',            1, 600.00),
(N'TCBARI', N'Bariátrica',         N'Cama reforzada para pacientes con obesidad mórbida',   0, 2200.00),
(N'TCGERIAT',N'Geriátrica',        N'Cama con baranda y colchón anti-escaras',              0, 1100.00);
GO

-- ============================================================
-- 7. CATALOGO.ESTADO_CITA
-- ============================================================
INSERT INTO catalogo.estado_cita (codigo, nombre, descripcion, orden_visual)
VALUES
(N'PROG',     N'Programada',        N'Cita agendada y pendiente de atención',         1),
(N'CONFIRM',  N'Confirmada',        N'Paciente confirmó asistencia',                  2),
(N'LLEGADA',  N'Paciente llegó',    N'Paciente se registró en recepción',             3),
(N'ATENCION', N'En atención',       N'Paciente siendo atendido por el médico',        4),
(N'COMPLETADA',N'Completada',       N'Consulta finalizada correctamente',             5),
(N'CANC_PAC', N'Cancelada por paciente', N'Paciente canceló la cita',                6),
(N'CANC_MED', N'Cancelada por médico',   N'Médico canceló la cita',                  7),
(N'NO_SHOW',  N'No se presentó',   N'Paciente no se presentó sin avisar',            8),
(N'REPROG',   N'Reprogramada',      N'Cita movida a otra fecha/hora',                9),
(N'EN_ESPERA',N'En espera',         N'Paciente esperando ser llamado',               10),
(N'TRIAGE',   N'En triage',         N'Paciente en evaluación de triage',             11),
(N'URGENTE',  N'Urgente',           N'Atención urgente sin cita previa',             12),
(N'SUSPEND',  N'Suspendida',        N'Cita temporalmente suspendida',                13),
(N'TRANSFER', N'Transferida',       N'Paciente transferido a otro servicio',         14),
(N'VIRTUAL',  N'Teleconsulta',      N'Consulta realizada de forma remota',           15);
GO

-- ============================================================
-- 8. CATALOGO.TIPO_CONSULTA
-- ============================================================
INSERT INTO catalogo.tipo_consulta (codigo, nombre, descripcion, requiere_cita_previa)
VALUES
(N'PRIMERA',  N'Primera Vez',         N'Consulta inicial con el especialista',           1),
(N'SUBSEC',   N'Subsecuente',         N'Consulta de seguimiento',                        1),
(N'URGENCIA', N'Urgencia',            N'Atención de urgencia sin cita',                  0),
(N'PREVENTIVA',N'Preventiva',         N'Chequeo médico preventivo',                      1),
(N'TELECONS', N'Teleconsulta',        N'Consulta vía plataforma remota',                 1),
(N'PREANESTETICA',N'Pre-anestésica',  N'Valoración preoperatoria',                      1),
(N'POSQUIR',  N'Post-quirúrgica',     N'Seguimiento post-operatorio',                    1),
(N'NEONATAL', N'Neonatal',            N'Revisión de recién nacido',                      0),
(N'VACUNACION',N'Vacunación',         N'Aplicación de vacunas',                          0),
(N'NUTRICION',N'Nutrición',           N'Valoración y seguimiento nutricional',           1),
(N'PSICOL',   N'Psicología',          N'Evaluación y terapia psicológica',               1),
(N'DENTAL',   N'Estomatología',       N'Consulta odontológica',                          1),
(N'REHAB',    N'Rehabilitación',      N'Sesión de fisioterapia o rehabilitación',        1),
(N'CONTROL_CRON',N'Control crónico',  N'Control periódico de enfermedad crónica',        1),
(N'EMERGENCIA',N'Emergencia',         N'Atención de emergencia inmediata',               0);
GO

-- ============================================================
-- 9. CATALOGO.ESTADO_HOSPITALIZACION
-- ============================================================
INSERT INTO catalogo.estado_hospitalizacion (codigo, nombre, descripcion, es_estado_final)
VALUES
(N'ACTIVA',   N'Activa',              N'Paciente actualmente hospitalizado',               0),
(N'ALTA_VOL', N'Alta voluntaria',     N'Alta por decisión del paciente',                   1),
(N'ALTA_MED', N'Alta médica',         N'Alta autorizada por el médico tratante',           1),
(N'TRASLADO', N'Traslado externo',    N'Paciente trasladado a otra institución',           1),
(N'FALLECIDO',N'Fallecido',           N'Paciente falleció durante la hospitalización',     1),
(N'SUSPENSION',N'Suspendida',         N'Hospitalización suspendida temporalmente',         0),
(N'UCI_INT',  N'Ingreso a UCI',       N'Paciente trasladado a UCI desde hospitalización',  0),
(N'POSTQUIR', N'Post-quirúrgico',     N'Paciente en recuperación post-operatoria',         0),
(N'CRITICO',  N'Estado crítico',      N'Paciente en estado crítico bajo monitoreo',        0),
(N'ESTABLE',  N'Estable',             N'Paciente con signos vitales estables',             0),
(N'MEJORA',   N'En mejoría',          N'Evolución clínica favorable',                     0),
(N'PENDALTA', N'Pendiente de alta',   N'Preparando documentos y trámites de alta',        0),
(N'OBSERV',   N'En observación',      N'Hospitalización en periodo de observación 24h',   0),
(N'REHAB',    N'En rehabilitación',   N'Continúa tratamiento rehabilitatorio',            0),
(N'CRONICA',  N'Estancia crónica',    N'Paciente con estancia prolongada crónica',        0);
GO

-- ============================================================
-- 10. CATALOGO.ESTADO_PAGO
-- ============================================================
INSERT INTO catalogo.estado_pago (codigo, nombre, descripcion)
VALUES
(N'PENDIENTE', N'Pendiente',       N'Factura emitida sin pago'),
(N'PAGADO',    N'Pagado',          N'Monto total liquidado'),
(N'PARCIAL',   N'Pago parcial',    N'Pago incompleto, saldo pendiente'),
(N'VENCIDO',   N'Vencido',         N'Factura no pagada en plazo establecido'),
(N'CANCELADO', N'Cancelado',       N'Factura cancelada sin cobro'),
(N'EN_PROCESO',N'En proceso',      N'Pago en verificación bancaria'),
(N'DEVUELTO',  N'Devuelto',        N'Pago reembolsado al paciente'),
(N'SEGURO',    N'A cargo de seguro',N'Pago gestionado por aseguradora'),
(N'CREDITO',   N'A crédito',       N'Crédito hospitalario otorgado'),
(N'CONCILIADO',N'Conciliado',      N'Pago verificado y conciliado contablemente');
GO

-- ============================================================
-- 11. CATALOGO.METODO_PAGO
-- ============================================================
INSERT INTO catalogo.metodo_pago (codigo, nombre, descripcion, requiere_referencia)
VALUES
(N'EFECT',   N'Efectivo',                N'Pago en efectivo en caja',                   0),
(N'TDEB',    N'Tarjeta de débito',       N'Terminal punto de venta débito',             1),
(N'TCRED',   N'Tarjeta de crédito',      N'Terminal punto de venta crédito',            1),
(N'TRANS',   N'Transferencia bancaria',  N'SPEI o transferencia interbancaria',         1),
(N'CHEQUE',  N'Cheque',                  N'Cheque nominativo certificado',              1),
(N'SEGURO',  N'Seguro médico',           N'Liquidación directa por aseguradora',        1),
(N'VALE',    N'Vale de caja',            N'Vale hospitalario interno',                  1),
(N'CREDHOSP',N'Crédito hospitalario',    N'Financiamiento otorgado por el hospital',    0),
(N'CRYPTO',  N'Criptomoneda',            N'Pago en activos digitales',                  1),
(N'PAYTPV',  N'Pago en línea',           N'Pasarela de pago digital',                   1),
(N'CONVENIO',N'Convenio empresarial',    N'Pago a través de convenio corporativo',      1),
(N'INST',    N'Pago a meses',            N'Financiamiento en parcialidades',            1),
(N'PENSION', N'IMSS/ISSSTE',             N'Liquidación por institución de seguridad',   1),
(N'MIXTO',   N'Mixto',                   N'Combinación de dos o más métodos',           0),
(N'DONACION',N'Donación',                N'Cobertura por fondo de beneficencia',        0);
GO

-- ============================================================
-- 12. CATALOGO.ASEGURADORA
-- ============================================================
INSERT INTO catalogo.aseguradora (codigo, nombre, tipo_plan, telefono, email)
VALUES
(N'GNPMED',  N'GNP Médica',                N'Gastos Médicos Mayores', N'800-400-9900', N'gmm@gnp.com.mx'),
(N'AXAMED',  N'AXA Salud México',          N'Salud Integral',         N'800-999-9291', N'salud@axa.com.mx'),
(N'METLIFE', N'MetLife Seguros',           N'Plan Hospitalario',      N'800-658-4636', N'vida@metlife.mx'),
(N'BUPA',    N'Bupa México',               N'International Health',   N'800-288-2722', N'clientes@bupa.mx'),
(N'ALLIANZ', N'Allianz Seguros',           N'Gastos Médicos Plus',    N'800-099-3000', N'gm@allianz.com.mx'),
(N'MAPFRE',  N'MAPFRE México',             N'Plan Familiar',          N'800-627-3700', N'salud@mapfre.mx'),
(N'ATLAS',   N'Atlas Seguros',             N'GMM Corporativo',        N'800-800-2785', N'atencionalcliente@atlas.mx'),
(N'QUALITAS',N'Qualitas Cía. Seguros',     N'Plan Básico',            N'800-288-6700', N'contact@qualitas.com.mx'),
(N'IMSS',    N'IMSS',                      N'Seguridad Social',       N'800-623-2323', N'orientacion@imss.gob.mx'),
(N'ISSSTE',  N'ISSSTE',                    N'Seguridad Social Est.',  N'800-111-7378', N'atencionalderechohabiente@issste.gob.mx'),
(N'TOKIO',   N'Tokio Marine Mexico',       N'GMM Premium',            N'800-480-8000', N'gmm@tokiomarine.mx'),
(N'SURA',    N'SURA Seguros',              N'Plan Empresarial',       N'800-222-7872', N'gm@sura.mx'),
(N'HDI',     N'HDI Seguros',               N'Plan Individual',        N'800-900-4000', N'siniestros@hdiseguros.mx'),
(N'SWISSMED',N'Swiss Medical',             N'Plan Internacional',     N'55-1234-5678', N'latam@swissmedical.com'),
(N'SANITAS', N'Sanitas México',            N'Plan Dental y Médico',   N'55-8765-4321', N'mx@sanitas.com');
GO

-- ============================================================
-- 13. CATALOGO.MEDICAMENTO
-- ============================================================
INSERT INTO catalogo.medicamento
    (codigo, nombre_comercial, nombre_generico, presentacion, concentracion,
     unidad_medida, via_administracion, stock_actual, stock_minimo, precio_unitario,
     controla_lote, requiere_receta)
VALUES
(N'MED001', N'Paracetamol 500mg', N'Paracetamol',              N'Tableta',       N'500 mg',    N'Tableta',  N'Oral',          5000, 500, 2.50,   0, 0),
(N'MED002', N'Amoxicilina 500mg', N'Amoxicilina',              N'Cápsula',       N'500 mg',    N'Cápsula',  N'Oral',          2000, 200, 8.00,   1, 1),
(N'MED003', N'Ketorolaco 30mg',   N'Ketorolaco trometamina',   N'Ampolleta',     N'30 mg/ml',  N'ml',       N'Intramuscular', 800,  100, 15.00,  1, 1),
(N'MED004', N'Metformina 850mg',  N'Metformina clorhidrato',   N'Tableta',       N'850 mg',    N'Tableta',  N'Oral',          3000, 300, 4.50,   0, 1),
(N'MED005', N'Omeprazol 20mg',    N'Omeprazol',                N'Cápsula',       N'20 mg',     N'Cápsula',  N'Oral',          2500, 250, 5.00,   0, 1),
(N'MED006', N'Losartan 50mg',     N'Losartan potásico',        N'Tableta',       N'50 mg',     N'Tableta',  N'Oral',          1800, 200, 6.80,   0, 1),
(N'MED007', N'Atorvastatina 20mg',N'Atorvastatina cálcica',    N'Tableta',       N'20 mg',     N'Tableta',  N'Oral',          1500, 150, 9.00,   0, 1),
(N'MED008', N'Insulina NPH 100UI',N'Insulina isofánica',       N'Frasco 10ml',   N'100 UI/ml', N'UI',       N'Subcutánea',    400,  50,  180.00, 1, 1),
(N'MED009', N'Salbutamol Inhaler',N'Salbutamol sulfato',       N'Inhalador',     N'100 mcg',   N'Dosis',    N'Inhalada',      600,  60,  95.00,  0, 1),
(N'MED010', N'Ondansetron 8mg',   N'Ondansetron clorhidrato',  N'Ampolleta',     N'4 mg/2ml',  N'ml',       N'Intravenosa',   500,  50,  22.00,  1, 1),
(N'MED011', N'Ciprofloxacino 500',N'Ciprofloxacino',           N'Tableta',       N'500 mg',    N'Tableta',  N'Oral',          1200, 120, 10.50,  0, 1),
(N'MED012', N'Dexametasona 8mg',  N'Dexametasona fosfato',     N'Ampolleta',     N'8 mg/2ml',  N'ml',       N'Intravenosa',   350,  40,  18.00,  1, 1),
(N'MED013', N'Morfina 10mg',      N'Morfina sulfato',          N'Ampolleta',     N'10 mg/ml',  N'ml',       N'Intravenosa',   200,  20,  45.00,  1, 1),
(N'MED014', N'Enoxaparina 40mg',  N'Enoxaparina sódica',       N'Jeringa prell.',N'40 mg',     N'mg',       N'Subcutánea',    300,  30,  85.00,  1, 1),
(N'MED015', N'Tramadol 100mg',    N'Tramadol clorhidrato',     N'Ampolleta',     N'100 mg/2ml',N'ml',       N'Intravenosa',   400,  40,  20.00,  1, 1),
(N'MED016', N'Ranitidina 50mg',   N'Ranitidina clorhidrato',   N'Ampolleta',     N'50 mg/2ml', N'ml',       N'Intravenosa',   700,  70,  12.00,  0, 1),
(N'MED017', N'Diazepam 10mg',     N'Diazepam',                 N'Ampolleta',     N'10 mg/2ml', N'ml',       N'Intravenosa',   180,  20,  16.00,  1, 1),
(N'MED018', N'Metronidazol 500mg',N'Metronidazol',             N'Frasco IV 100ml',N'5 mg/ml',  N'ml',       N'Intravenosa',   600,  60,  35.00,  1, 1),
(N'MED019', N'Clindamicina 600mg',N'Clindamicina fosfato',     N'Ampolleta',     N'600 mg/4ml',N'ml',       N'Intravenosa',   450,  45,  28.00,  1, 1),
(N'MED020', N'Ibuprofeno 400mg',  N'Ibuprofeno',               N'Tableta',       N'400 mg',    N'Tableta',  N'Oral',          4000, 400, 3.20,   0, 0);
GO

-- ============================================================
-- 14. CATALOGO.DIAGNOSTICO_CIE10
-- ============================================================
INSERT INTO catalogo.diagnostico_cie10 (codigo_cie10, descripcion, categoria, subcategoria, es_cronico)
VALUES
(N'I10',   N'Hipertensión esencial primaria',                  N'Enfermedades cardiovasculares', N'Hipertensión',      1),
(N'E11',   N'Diabetes mellitus tipo 2',                        N'Enfermedades metabólicas',      N'Diabetes',          1),
(N'J06.9', N'Infección respiratoria aguda superior no espec.', N'Enfermedades respiratorias',    N'IRAS',              0),
(N'K29.7', N'Gastritis no especificada',                       N'Enfermedades digestivas',       N'Gastroduodenales',  0),
(N'M54.5', N'Lumbalgia no especificada',                       N'Enfermedades músculo-esqueléticas',N'Dolor lumbar',   0),
(N'J18.9', N'Neumonía no especificada',                        N'Enfermedades respiratorias',    N'Neumonía',          0),
(N'N39.0', N'Infección de vías urinarias no especificada',     N'Enfermedades urológicas',       N'ITU',               0),
(N'I21.9', N'Infarto agudo del miocardio no especificado',     N'Enfermedades cardiovasculares', N'Cardiopatía isquémica',0),
(N'G40.9', N'Epilepsia no especificada',                       N'Enfermedades neurológicas',     N'Epilepsia',         1),
(N'F32.9', N'Episodio depresivo no especificado',              N'Trastornos mentales',           N'Depresión',         1),
(N'C50.9', N'Tumor maligno de la mama no especificado',        N'Neoplasias',                    N'Cáncer de mama',    1),
(N'K80.2', N'Cálculos vesiculares con cólico biliar',          N'Enfermedades digestivas',       N'Colelitiasis',      0),
(N'E66.9', N'Obesidad no especificada',                        N'Enfermedades metabólicas',      N'Obesidad',          1),
(N'J45.9', N'Asma no especificada',                            N'Enfermedades respiratorias',    N'Asma',              1),
(N'I63.9', N'Infarto cerebral no especificado',                N'Enfermedades cerebrovasculares',N'EVC',               0),
(N'N18.3', N'Enfermedad renal crónica estadio 3',              N'Enfermedades renales',          N'ERC',               1),
(N'B34.9', N'Infección viral no especificada',                 N'Enfermedades infecciosas',      N'Infecciones virales',0),
(N'L30.9', N'Dermatitis no especificada',                      N'Enfermedades de la piel',       N'Dermatitis',        0),
(N'M05.9', N'Artritis reumatoide seropositiva no espec.',      N'Enfermedades reumáticas',       N'Artritis reumatoide',1),
(N'Z00.0', N'Examen médico general',                           N'Exámenes de salud',             N'Preventivo',        0);
GO

-- ============================================================
-- 15. CATALOGO.PROCEDIMIENTO
-- ============================================================
INSERT INTO catalogo.procedimiento
    (codigo, nombre, categoria, costo_base, duracion_estimada_min, requiere_quirofano, requiere_anestesia)
VALUES
(N'PROC001', N'Apendicectomía laparoscópica',          N'Cirugía',          35000.00, 90,  1, 1),
(N'PROC002', N'Colecistectomía laparoscópica',         N'Cirugía',          40000.00, 75,  1, 1),
(N'PROC003', N'Cesárea segmentaria',                   N'Cirugía',          30000.00, 60,  1, 1),
(N'PROC004', N'Artroscopia de rodilla',                N'Ortopedia',        28000.00, 60,  1, 1),
(N'PROC005', N'Cateterismo cardíaco diagnóstico',      N'Cardiología',      22000.00, 45,  0, 0),
(N'PROC006', N'Electroencefalograma',                  N'Neurología',       1800.00,  30,  0, 0),
(N'PROC007', N'Endoscopía digestiva alta',             N'Gastroenterología',3500.00,  20,  0, 1),
(N'PROC008', N'Biopsia guiada por ultrasonido',        N'Oncología',        8000.00,  30,  0, 0),
(N'PROC009', N'Hemodiálisis sesión',                   N'Nefrología',       6500.00, 240,  0, 0),
(N'PROC010', N'Quimioterapia ambulatoria',             N'Oncología',       18000.00, 180,  0, 0),
(N'PROC011', N'Parto eutócico',                        N'Obstetricia',      12000.00, 120,  0, 1),
(N'PROC012', N'Craneotomía descompresiva',             N'Neurocirugía',    95000.00, 240,  1, 1),
(N'PROC013', N'Prótesis total de cadera',              N'Ortopedia',       80000.00, 150,  1, 1),
(N'PROC014', N'Espirometría',                          N'Neumología',        800.00,  20,  0, 0),
(N'PROC015', N'Ecocardiograma transtorácico',          N'Cardiología',      2500.00,  30,  0, 0),
(N'PROC016', N'Punción lumbar',                        N'Neurología',       2200.00,  20,  0, 0),
(N'PROC017', N'Dermoabrasión láser',                   N'Dermatología',     4500.00,  40,  0, 0),
(N'PROC018', N'Amputación de miembro inferior',        N'Cirugía',         45000.00, 120,  1, 1),
(N'PROC019', N'Trasplante renal',                      N'Cirugía',        280000.00, 300,  1, 1),
(N'PROC020', N'Plastia inguinal (hernia)',              N'Cirugía',         18000.00, 60,   1, 1);
GO

-- ============================================================
-- 16. CATALOGO.TIPO_ESTUDIO_LAB
-- ============================================================
INSERT INTO catalogo.tipo_estudio_lab (codigo, nombre, categoria, unidad_default, valor_ref_default)
VALUES
(N'BH',    N'Biometría Hemática',              N'Hematología',         N'Células/µL', N'Ver valores individuales'),
(N'QS',    N'Química Sanguínea',               N'Bioquímica',          N'mg/dL',      N'Glucosa 70-100'),
(N'EGO',   N'Examen General de Orina',         N'Uroanálisis',         N'--',         N'Sin bacterias, pH 5-7'),
(N'PCR',   N'Proteína C Reactiva',             N'Marcadores inflamatorios',N'mg/L',   N'< 5.0 mg/L'),
(N'TROPONINA',N'Troponina I cardíaca',          N'Marcadores cardíacos',N'ng/L',      N'< 14 ng/L'),
(N'TSH',   N'Hormona estimulante tiroides',    N'Hormonas',            N'mUI/L',      N'0.27 - 4.20 mUI/L'),
(N'HBA1C', N'Hemoglobina glucosilada A1c',     N'Bioquímica',          N'%',          N'< 5.7 % normal'),
(N'CULTIVO_GEN',N'Cultivo general',            N'Microbiología',       N'UFC/ml',     N'Sin crecimiento'),
(N'GASOMETRIA',N'Gasometría arterial',         N'Química Clínica',     N'mmHg',       N'PO2: 75-100'),
(N'PT',    N'Tiempo de protrombina',           N'Hemostasia',          N'seg',        N'11 - 13 segundos'),
(N'LIPIDICA',N'Panel lipídico completo',       N'Bioquímica',          N'mg/dL',      N'CT < 200 mg/dL'),
(N'CREATININA',N'Creatinina sérica',           N'Función renal',       N'mg/dL',      N'Hombre: 0.74-1.35'),
(N'UROCULT',N'Urocultivo',                     N'Microbiología',       N'UFC/ml',     N'< 1000 UFC/ml'),
(N'COPROPAR',N'Coproparasitoscópico',          N'Parasitología',       N'--',         N'Negativo'),
(N'AMILASA',N'Amilasa sérica',                 N'Bioquímica',          N'U/L',        N'23 - 85 U/L'),
(N'FERRITINA',N'Ferritina sérica',             N'Hematología',         N'ng/mL',      N'Mujer: 13-150'),
(N'VITAMD', N'25-hidroxivitamina D',           N'Vitaminas',           N'ng/mL',      N'20 - 50 ng/mL'),
(N'PSA',    N'Antígeno prostático específico', N'Oncológico',          N'ng/mL',      N'< 4 ng/mL'),
(N'DENGUE', N'Antígeno NS1 Dengue',            N'Infecciosas',         N'--',         N'Negativo'),
(N'COVID19',N'RT-PCR SARS-CoV-2',             N'Infecciosas',         N'--',         N'No detectado');
GO

-- ============================================================
-- 17. CORE.PACIENTE
-- (tipo_sangre_id 1-8 = A+,A-,B+,B-,AB+,AB-,O+,O-;
--  aseguradora_id 1-15)
-- ============================================================
INSERT INTO core.paciente
    (mrn, nombre, apellido_paterno, apellido_materno, fecha_nacimiento, sexo,
     tipo_sangre_id, curp, rfc, telefono, email, direccion, ciudad, estado,
     codigo_postal, aseguradora_id, numero_poliza, alergias)
VALUES
(N'MRN-00001',N'Carlos',     N'Ramírez',   N'Morales',  '1980-03-15','M', 7, N'RAMC800315HDFMRL09', N'RAMC800315',  N'5512345678', N'carlos.rm@email.com',    N'Av. Insurgentes Sur 1234', N'CDMX',       N'CDMX',   N'03100', 1, N'POL-GNP-0001', NULL),
(N'MRN-00002',N'Laura',      N'González',  N'Pérez',    '1992-07-22','F', 1, N'GOPL920722MDFNRL05', N'GOPL920722',  N'5523456789', N'laura.gp@email.com',     N'Calle Madero 456',         N'Guadalajara', N'Jalisco', N'44100', 2, N'POL-AXA-0002', N'Penicilina'),
(N'MRN-00003',N'Miguel',     N'Torres',    N'Jiménez',  '1975-11-08','M', 3, N'TOJM751108HMCRMG06', N'TOJM751108',  N'5534567890', N'miguel.tj@email.com',    N'Blvd. Constitución 789',   N'Monterrey',  N'NL',     N'64000', 3, N'POL-MET-0003', N'Sulfonamidas'),
(N'MRN-00004',N'Ana',        N'Hernández', N'Cruz',     '2000-05-30','F', 5, N'HECA000530MDFRNNA5', N'HECA000530',  N'5545678901', N'ana.hc@email.com',       N'Privada Las Flores 12',    N'Puebla',     N'Puebla',  N'72000', 4, N'POL-BUPA-0004',NULL),
(N'MRN-00005',N'Roberto',    N'Vázquez',   N'León',     '1965-09-14','M', 7, N'VALR650914HMCZNB08', N'VALR650914',  N'5556789012', N'roberto.vl@email.com',   N'Av. Reforma 321',          N'CDMX',       N'CDMX',   N'06600', 5, N'POL-ALZ-0005', NULL),
(N'MRN-00006',N'Sofía',      N'Martínez',  N'Rojas',    '1988-12-01','F', 2, N'MARS881201MDFRJSF0', N'MARS881201',  N'5567890123', N'sofia.mr@email.com',     N'Calle Juárez 55',          N'León',       N'Guanajuato',N'37000',6,N'POL-MAP-0006', N'AINES'),
(N'MRN-00007',N'Fernando',   N'López',     N'Soto',     '1993-02-18','M', 4, N'LOSF930218HDFPTN03', N'LOSF930218',  N'5578901234', N'fernando.ls@email.com',  N'Av. Universidad 1000',     N'CDMX',       N'CDMX',   N'04510', 7, N'POL-ATL-0007', NULL),
(N'MRN-00008',N'Gabriela',   N'Sánchez',   N'Flores',   '1971-06-25','F', 8, N'SAFG710625MDFNLGB4', N'SAFG710625',  N'5589012345', N'gabriela.sf@email.com',  N'Priv. Olivos 78',          N'Querétaro',  N'Querétaro',N'76000',8,N'POL-QUA-0008', N'Látex'),
(N'MRN-00009',N'Héctor',     N'Moreno',    N'Ávila',    '1955-04-10','M', 6, N'MOAH550410HDFRVHC2', N'MOAH550410',  N'5590123456', N'hector.ma@email.com',    N'Calle Hidalgo 200',        N'Toluca',     N'EdoMex',  N'50000', 9, NULL,            NULL),
(N'MRN-00010',N'Patricia',   N'Ruiz',      N'Medina',   '2005-08-19','F', 1, N'RUMP050819MDFZDPT3', N'RUMP050819',  N'5501234567', N'patricia.rm@email.com',  N'Av. Chapultepec 500',      N'CDMX',       N'CDMX',   N'11580',10, NULL,            NULL),
(N'MRN-00011',N'Alejandro',  N'Castillo',  N'Vega',     '1987-01-27','M', 3, N'CAVA870127HMCSLJ09', N'CAVA870127',  N'5512348765', N'alejandro.cv@email.com', N'Calle Cinco de Mayo 88',   N'Mérida',     N'Yucatán', N'97000',11, N'POL-TOK-0011', N'Aspirina'),
(N'MRN-00012',N'Valentina',  N'Jiménez',   N'Reyes',    '1999-10-03','F', 7, N'JIRV991003MDFMYVL7', N'JIRV991003',  N'5523451234', N'valentina.jr@email.com', N'Blvd. Agua Caliente 1500', N'Tijuana',    N'BC',      N'22010',12, N'POL-SUR-0012', NULL),
(N'MRN-00013',N'Eduardo',    N'Flores',    N'García',   '1960-03-31','M', 5, N'FOGE600331HDFRLWD8', N'FOGE600331',  N'5534219876', N'eduardo.fg@email.com',   N'Av. Américas 300',         N'Guadalajara', N'Jalisco', N'44630', 1, N'POL-GNP-0013', N'Morfina'),
(N'MRN-00014',N'Isadora',    N'Cruz',      N'Delgado',  '2010-07-14','F', 2, N'CUDI100714MDFRLSD4', N'CUDI100714',  N'5545123654', N'isadora.cd@email.com',   N'Calle Moctezuma 90',       N'Oaxaca',     N'Oaxaca',  N'68000',13, N'POL-HDI-0014', NULL),
(N'MRN-00015',N'Marcos',     N'Aguilar',   N'Nava',     '1978-09-22','M', 7, N'AGNM780922HMCGLRC5', N'AGNM780922',  N'5556984321', N'marcos.an@email.com',    N'Av. Patria 2000',          N'Guadalajara', N'Jalisco', N'45030', 2, N'POL-AXA-0015', NULL),
(N'MRN-00016',N'Daniela',    N'Peña',      N'Ríos',     '1995-04-05','F', 1, N'PERD950405MDFNRDN0', N'PERD950405',  N'5567894321', N'daniela.pr@email.com',   N'Privada Lomas 14',         N'CDMX',       N'CDMX',   N'11000', 4, N'POL-BUPA-0016',N'Codeine'),
(N'MRN-00017',N'Jorge',      N'Mendoza',   N'Ibarra',   '1982-12-28','M', 8, N'MEIJ821228HDFNBRJ',N'MEIJ821228', N'5578123456', N'jorge.mi@email.com',     N'Av. Sonora 654',           N'Hermosillo',  N'Sonora',  N'83000', 5, N'POL-ALZ-0017', NULL),
(N'MRN-00018',N'Natalia',    N'Vargas',    N'Cortés',   '2001-02-14','F', 3, N'VACN010214MDFRGNT7', N'VACN010214',  N'5589456789', N'natalia.vc@email.com',   N'Calle Rosales 33',         N'Culiacán',   N'Sinaloa', N'80000', 6, N'POL-MAP-0018', NULL),
(N'MRN-00019',N'Ricardo',    N'Gutiérrez', N'Sandoval', '1950-06-11','M', 4, N'GUSR500611HMCTRCR9', N'GUSR500611',  N'5590876543', N'ricardo.gs@email.com',   N'Av. López Mateos 900',     N'León',       N'Guanajuato',N'37150',9,NULL,            N'Mariscos'),
(N'MRN-00020',N'Camila',     N'Ortiz',     N'Paredes',  '2008-11-30','F', 6, N'ORPC081130MDFRTCM',N'ORPC081130', N'5501897654', N'camila.op@email.com',    N'Cerrada Pinos 7',          N'Xalapa',     N'Veracruz', N'91000',10, NULL,            NULL);
GO

-- ============================================================
-- 18. CORE.PACIENTE_CONTACTO_EMERGENCIA (paciente_id 1..20)
-- ============================================================
INSERT INTO core.paciente_contacto_emergencia
    (paciente_id, nombre_completo, parentesco, telefono_principal, telefono_alterno, es_contacto_principal)
VALUES
(1,  N'María Morales de Ramírez',    N'Esposa',   N'5512349876', N'5587654321', 1),
(2,  N'José González Pérez',         N'Padre',    N'5523450987', NULL,          1),
(3,  N'Rosa Jiménez de Torres',      N'Esposa',   N'5534561098', N'5598765432', 1),
(4,  N'Pedro Hernández López',       N'Padre',    N'5545672109', NULL,          1),
(5,  N'Elena León de Vázquez',       N'Esposa',   N'5556783210', N'5565432109', 1),
(6,  N'Luis Rojas Martínez',         N'Hermano',  N'5567894321', NULL,          1),
(7,  N'Carmen Soto de López',        N'Madre',    N'5578905432', N'5554321098', 1),
(8,  N'Antonio Sánchez Torres',      N'Esposo',   N'5589016543', NULL,          1),
(9,  N'Gloria Ávila de Moreno',      N'Esposa',   N'5590127654', N'5543210987', 1),
(10, N'Marco Ruiz Hernández',        N'Padre',    N'5501238765', NULL,          1),
(11, N'Isabel Vega de Castillo',     N'Esposa',   N'5512349876', N'5532109876', 1),
(12, N'Tomás Reyes Jiménez',         N'Padre',    N'5523450987', NULL,          1),
(13, N'Margarita García de Flores',  N'Esposa',   N'5534561098', N'5521098765', 1),
(14, N'Ernesto Cruz Delgado',        N'Padre',    N'5545672109', NULL,          1),
(15, N'Lorena Nava de Aguilar',      N'Esposa',   N'5556783210', N'5510987654', 1),
(16, N'Mario Ríos Peña',             N'Hermano',  N'5567894321', NULL,          1),
(17, N'Lucía Ibarra de Mendoza',     N'Esposa',   N'5578905432', N'5509876543', 1),
(18, N'Alfredo Cortés Vargas',       N'Padre',    N'5589016543', NULL,          1),
(19, N'Teresa Sandoval de Gutiérrez',N'Esposa',   N'5590127654', N'5498765432', 1),
(20, N'Gabriel Paredes Ortiz',       N'Padre',    N'5501238765', NULL,          1);
GO

-- ============================================================
-- 19. CORE.MEDICO (especialidad_id 1..20)
-- ============================================================
INSERT INTO core.medico
    (codigo_empleado, nombre, apellido_paterno, apellido_materno,
     cedula_prof, especialidad_id, telefono, email,
     fecha_ingreso, tipo_contrato, turno_preferente, salario_mensual)
VALUES
(N'MED-001',N'Arturo',    N'Campos',    N'Reyes',    N'CED-1001001', 2,  N'5511112222', N'arturo.campos@hospital.mx',   '2015-03-01', N'BASE',        N'MATUTINO',   95000.00),
(N'MED-002',N'Beatriz',   N'Salinas',   N'Olvera',   N'CED-1001002', 5,  N'5522223333', N'beatriz.salinas@hospital.mx', '2018-06-15', N'BASE',        N'MATUTINO',   88000.00),
(N'MED-003',N'Carlos',    N'Fuentes',   N'Mendez',   N'CED-1001003', 8,  N'5533334444', N'carlos.fuentes@hospital.mx',  '2012-01-10', N'BASE',        N'MATUTINO',  102000.00),
(N'MED-004',N'Diana',     N'Iglesias',  N'Varela',   N'CED-1001004', 1,  N'5544445555', N'diana.iglesias@hospital.mx',  '2020-09-01', N'EVENTUAL',    N'VESPERTINO', 65000.00),
(N'MED-005',N'Ernesto',   N'Palma',     N'Cruz',     N'CED-1001005', 3,  N'5555556666', N'ernesto.palma@hospital.mx',   '2014-04-20', N'BASE',        N'MATUTINO',   92000.00),
(N'MED-006',N'Fabiola',   N'Ramos',     N'Bravo',    N'CED-1001006', 6,  N'5566667777', N'fabiola.ramos@hospital.mx',   '2017-11-05', N'BASE',        N'NOCTURNO',   98000.00),
(N'MED-007',N'Gerardo',   N'Valencia',  N'Ponce',    N'CED-1001007', 7,  N'5577778888', N'gerardo.valencia@hospital.mx','2011-07-15', N'BASE',        N'MATUTINO',  115000.00),
(N'MED-008',N'Helena',    N'Quirós',    N'Torres',   N'CED-1001008', 4,  N'5588889999', N'helena.quiros@hospital.mx',   '2019-02-28', N'BASE',        N'VESPERTINO', 78000.00),
(N'MED-009',N'Ignacio',   N'Morales',   N'Lara',     N'CED-1001009', 9,  N'5599990000', N'ignacio.morales@hospital.mx', '2016-08-01', N'BASE',        N'MATUTINO',   89000.00),
(N'MED-010',N'Julia',     N'Espinoza',  N'Cano',     N'CED-1001010', 10, N'5500001111', N'julia.espinoza@hospital.mx',  '2021-01-15', N'BASE',        N'MATUTINO',   85000.00),
(N'MED-011',N'Kevin',     N'Ríos',      N'Gómez',    N'CED-1001011', 11, N'5511223344', N'kevin.rios@hospital.mx',      '2013-05-20', N'BASE',        N'MATUTINO',   90000.00),
(N'MED-012',N'Lorena',    N'Heredia',   N'Soto',     N'CED-1001012', 12, N'5522334455', N'lorena.heredia@hospital.mx',  '2018-10-01', N'BASE',        N'VESPERTINO', 87000.00),
(N'MED-013',N'Mauricio',  N'Delgado',   N'Fuerte',   N'CED-1001013', 13, N'5533445566', N'mauricio.delgado@hospital.mx','2010-03-15', N'BASE',        N'MATUTINO',  110000.00),
(N'MED-014',N'Norma',     N'Guzmán',    N'Peña',     N'CED-1001014', 14, N'5544556677', N'norma.guzman@hospital.mx',    '2022-04-01', N'EVENTUAL',    N'NOCTURNO',   72000.00),
(N'MED-015',N'Oscar',     N'Barajas',   N'Nieto',    N'CED-1001015', 15, N'5555667788', N'oscar.barajas@hospital.mx',   '2015-09-10', N'BASE',        N'MATUTINO',   84000.00),
(N'MED-016',N'Paula',     N'Castañeda', N'Ruiz',     N'CED-1001016', 16, N'5566778899', N'paula.castaneda@hospital.mx', '2017-12-01', N'BASE',        N'MATUTINO',   91000.00),
(N'MED-017',N'Quintín',   N'Alvarado',  N'Reyna',    N'CED-1001017', 17, N'5577889900', N'quintin.alvarado@hospital.mx','2014-06-15', N'BASE',        N'MATUTINO',   96000.00),
(N'MED-018',N'Rebeca',    N'Torres',    N'Nava',     N'CED-1001018', 18, N'5588990011', N'rebeca.torres@hospital.mx',   '2019-08-20', N'BASE',        N'VESPERTINO', 86000.00),
(N'MED-019',N'Samuel',    N'Ibáñez',    N'León',     N'CED-1001019', 19, N'5599001122', N'samuel.ibanez@hospital.mx',   '2009-02-01', N'BASE',        N'MATUTINO',  125000.00),
(N'MED-020',N'Teresa',    N'Molina',    N'Vega',     N'CED-1001020', 20, N'5500112233', N'teresa.molina@hospital.mx',   '2020-11-01', N'BASE',        N'MATUTINO',   82000.00);
GO

-- ============================================================
-- 20. CORE.ENFERMERO (area_id 1..20)
-- ============================================================
INSERT INTO core.enfermero
    (codigo_empleado, nombre, apellido_paterno, apellido_materno,
     area_id, turno, cedula_prof, telefono, email, fecha_ingreso)
VALUES
(N'ENF-001',N'Alicia',     N'Mendoza',  N'Bravo',    1,  N'MATUTINO',   N'ENF-CED-001', N'5511100001', N'alicia.m@hospital.mx',    '2018-01-15'),
(N'ENF-002',N'Bruno',      N'Caldera',  N'Soto',     2,  N'NOCTURNO',   N'ENF-CED-002', N'5522200002', N'bruno.c@hospital.mx',     '2019-03-10'),
(N'ENF-003',N'Cecilia',    N'Delgado',  N'Ruiz',     3,  N'MATUTINO',   N'ENF-CED-003', N'5533300003', N'cecilia.d@hospital.mx',   '2017-06-20'),
(N'ENF-004',N'David',      N'Espinosa', N'García',   4,  N'VESPERTINO', N'ENF-CED-004', N'5544400004', N'david.e@hospital.mx',     '2020-09-01'),
(N'ENF-005',N'Elena',      N'Fuentes',  N'Herrero',  5,  N'MATUTINO',   N'ENF-CED-005', N'5555500005', N'elena.f@hospital.mx',     '2016-11-15'),
(N'ENF-006',N'Felipe',     N'Guerrero', N'Ibáñez',   6,  N'NOCTURNO',   N'ENF-CED-006', N'5566600006', N'felipe.g@hospital.mx',    '2021-02-20'),
(N'ENF-007',N'Gloria',     N'Hurtado',  N'Juárez',   7,  N'VESPERTINO', N'ENF-CED-007', N'5577700007', N'gloria.h@hospital.mx',    '2018-07-05'),
(N'ENF-008',N'Hugo',       N'Ibarra',   N'Kuri',     8,  N'MATUTINO',   N'ENF-CED-008', N'5588800008', N'hugo.i@hospital.mx',      '2022-01-10'),
(N'ENF-009',N'Irene',      N'Juárez',   N'Lagos',    9,  N'NOCTURNO',   N'ENF-CED-009', N'5599900009', N'irene.j@hospital.mx',     '2015-04-25'),
(N'ENF-010',N'Javier',     N'Kirchner', N'Mora',     10, N'MATUTINO',   N'ENF-CED-010', N'5500000010', N'javier.k@hospital.mx',    '2019-12-01'),
(N'ENF-011',N'Karen',      N'Luna',     N'Navarro',  11, N'VESPERTINO', N'ENF-CED-011', N'5511100011', N'karen.l@hospital.mx',     '2017-08-15'),
(N'ENF-012',N'Luis',       N'Macias',   N'Orozco',   12, N'MATUTINO',   N'ENF-CED-012', N'5522200012', N'luis.m@hospital.mx',      '2020-05-20'),
(N'ENF-013',N'Marisol',    N'Nieto',    N'Palacios', 13, N'NOCTURNO',   N'ENF-CED-013', N'5533300013', N'marisol.n@hospital.mx',   '2018-03-01'),
(N'ENF-014',N'Nicolás',    N'Ojeda',    N'Quiróz',   14, N'MATUTINO',   N'ENF-CED-014', N'5544400014', N'nicolas.o@hospital.mx',   '2021-10-10'),
(N'ENF-015',N'Olga',       N'Paredes',  N'Ríos',     15, N'VESPERTINO', N'ENF-CED-015', N'5555500015', N'olga.p@hospital.mx',      '2016-07-25'),
(N'ENF-016',N'Pablo',      N'Quiróz',   N'Salinas',  16, N'MATUTINO',   N'ENF-CED-016', N'5566600016', N'pablo.q@hospital.mx',     '2022-03-15'),
(N'ENF-017',N'Raquel',     N'Ríos',     N'Torres',   1,  N'NOCTURNO',   N'ENF-CED-017', N'5577700017', N'raquel.r@hospital.mx',    '2014-09-01'),
(N'ENF-018',N'Sergio',     N'Santos',   N'Ugarte',   2,  N'MATUTINO',   N'ENF-CED-018', N'5588800018', N'sergio.s@hospital.mx',    '2019-06-20'),
(N'ENF-019',N'Tania',      N'Torres',   N'Valdez',   3,  N'VESPERTINO', N'ENF-CED-019', N'5599900019', N'tania.t@hospital.mx',     '2020-01-15'),
(N'ENF-020',N'Ulises',     N'Urrutia',  N'Valero',   4,  N'NOCTURNO',   N'ENF-CED-020', N'5500000020', N'ulises.u@hospital.mx',    '2018-11-10');
GO

-- ============================================================
-- 21. CORE.CAMA (area_id 1..9, tipo_cama_id 1..20)
-- ============================================================
INSERT INTO core.cama
    (codigo_cama, numero_cama, area_id, tipo_cama_id, sexo_permitido, es_aislamiento, tiene_monitoreo, disponible)
VALUES
(N'URG-C001', N'001', 1, 18, NULL, 0, 1, 1),
(N'URG-C002', N'002', 1, 18, NULL, 0, 1, 0),
(N'UCI-C001', N'001', 2,  4, NULL, 0, 1, 0),
(N'UCI-C002', N'002', 2,  4, NULL, 0, 1, 1),
(N'UCI-C003', N'003', 2,  5, NULL, 1, 1, 1),
(N'CIR-C001', N'001', 3, 16, NULL, 0, 0, 1),
(N'CIR-C002', N'002', 3,  1, NULL, 0, 0, 0),
(N'CIR-C003', N'003', 3,  3, NULL, 0, 0, 1),
(N'GIN-C001', N'001', 4,  8, N'F', 0, 0, 0),
(N'GIN-C002', N'002', 4,  8, N'F', 0, 0, 1),
(N'GIN-C003', N'003', 4,  2, N'F', 0, 0, 1),
(N'PED-C001', N'001', 5,  6, NULL, 0, 0, 0),
(N'PED-C002', N'002', 5,  6, NULL, 0, 0, 1),
(N'CAR-C001', N'001', 6, 13, NULL, 0, 1, 0),
(N'CAR-C002', N'002', 6, 13, NULL, 0, 1, 1),
(N'NEU-C001', N'001', 7,  1, NULL, 0, 0, 1),
(N'ONC-C001', N'001', 8, 10, NULL, 0, 0, 0),
(N'ONC-C002', N'002', 8, 10, NULL, 0, 0, 1),
(N'ORT-C001', N'001', 9,  1, NULL, 0, 0, 0),
(N'NEO-C001', N'001',19,  7, NULL, 0, 1, 1);
GO

-- ============================================================
-- 22. CLINICA.CITA
-- (paciente 1..20, medico 1..20, area 1..15, tipo_consulta 1..15, estado_cita 1..15)
-- ============================================================
INSERT INTO clinica.cita
    (paciente_id, medico_id, area_id, tipo_consulta_id, estado_cita_id,
     fecha_hora_programada, fecha_hora_llegada, fecha_hora_atencion,
     motivo, canal_agendamiento, prioridad)
VALUES
(1,  1,  6, 1, 5, '2026-01-10 09:00', '2026-01-10 08:55', '2026-01-10 09:05', N'Control hipertensión',       N'PRESENCIAL', N'NORMAL'),
(2,  2,  4, 1, 5, '2026-01-12 10:00', '2026-01-12 09:50', '2026-01-12 10:10', N'Revisión ginecológica',      N'APP',        N'NORMAL'),
(3,  3,  3, 2, 5, '2026-01-15 11:00', '2026-01-15 11:00', '2026-01-15 11:15', N'Post-op apendicectomía',     N'TELEFONO',   N'NORMAL'),
(4,  8,  5, 4, 5, '2026-01-18 09:30', '2026-01-18 09:25', '2026-01-18 09:35', N'Chequeo pediátrico anual',   N'APP',        N'NORMAL'),
(5,  1,  6, 2, 5, '2026-01-20 10:00', '2026-01-20 09:55', '2026-01-20 10:05', N'Ajuste de medicamento',      N'PRESENCIAL', N'NORMAL'),
(6,  6,  7, 1, 5, '2026-01-22 11:30', '2026-01-22 11:20', '2026-01-22 11:35', N'Cefaleas frecuentes',        N'WEB',        N'NORMAL'),
(7,  3,  3, 3, 5, '2026-01-25 08:00', NULL,               '2026-01-25 08:05', N'Dolor abdominal agudo',      N'URGENCIAS',  N'URGENTE'),
(8,  9,  9, 2, 5, '2026-01-28 12:00', '2026-01-28 11:50', '2026-01-28 12:10', N'Control fractura rodilla',   N'TELEFONO',   N'NORMAL'),
(9,  1,  6, 2, 8, '2026-02-01 09:00', NULL,               NULL,               N'No se presentó',             N'PRESENCIAL', N'NORMAL'),
(10, 8,  5, 9, 5, '2026-02-03 10:00', '2026-02-03 09:45', '2026-02-03 10:05', N'Vacuna refuerzo',            N'APP',        N'NORMAL'),
(11, 11, 12,1, 5, '2026-02-05 11:00', '2026-02-05 11:05', '2026-02-05 11:15', N'Valoración diabetes tipo 2', N'WEB',        N'NORMAL'),
(12, 2,  4, 1, 5, '2026-02-08 09:30', '2026-02-08 09:20', '2026-02-08 09:40', N'Primera consulta ginecología',N'APP',       N'NORMAL'),
(13, 7,  8, 2, 5, '2026-02-10 10:00', '2026-02-10 09:55', '2026-02-10 10:10', N'Seguimiento quimioterapia',  N'PRESENCIAL', N'NORMAL'),
(14, 8,  5, 2, 5, '2026-02-12 11:00', '2026-02-12 10:55', '2026-02-12 11:05', N'Control pediátrico',         N'APP',        N'NORMAL'),
(15, 5,  9, 2, 5, '2026-02-15 09:00', '2026-02-15 08:50', '2026-02-15 09:05', N'Fisioterapia post-fractura', N'TELEFONO',   N'NORMAL'),
(16, 6,  7, 1, 5, '2026-02-18 10:30', '2026-02-18 10:25', '2026-02-18 10:35', N'Revisión neurológica',       N'WEB',        N'NORMAL'),
(17, 13, 14,2, 5, '2026-02-20 11:00', '2026-02-20 10:55', '2026-02-20 11:10', N'Control insuficiencia renal', N'PRESENCIAL', N'ALTA'),
(18, 2,  4, 1, 5, '2026-02-22 09:00', '2026-02-22 08:55', '2026-02-22 09:05', N'Primera consulta ginecología',N'APP',       N'NORMAL'),
(19, 1,  6, 2, 1, '2026-06-15 10:00', NULL,               NULL,               N'Control cardiológico',       N'PRESENCIAL', N'NORMAL'),
(20, 8,  5, 4, 2, '2026-06-20 11:00', NULL,               NULL,               N'Chequeo preventivo pediátrico',N'APP',      N'NORMAL');
GO

-- ============================================================
-- 23. CLINICA.CONSULTA
-- ============================================================
INSERT INTO clinica.consulta
    (cita_id, paciente_id, medico_id, area_id, tipo_consulta_id,
     fecha_consulta, triage_nivel, peso_kg, talla_cm, imc,
     temperatura, presion_sistolica, presion_diastolica, frecuencia_cardiaca,
     saturacion_o2, motivo, notas_clinicas, plan_tratamiento, requiere_hospitalizacion)
VALUES
(1,  1,  1,  6, 1, '2026-01-10 09:05', NULL, 82.0, 175, 26.8, 36.5, 145, 90, 78, 98.0, N'Control hipertensión', N'PA elevada, ajustar medicación', N'Continuar losartan, cita en 1 mes', 0),
(2,  2,  2,  4, 1, '2026-01-12 10:10', NULL, 62.5, 162, 23.8, 36.6,  110, 70, 72, 99.0, N'Revisión ginecológica', N'Sin hallazgos patológicos', N'Papanicolaou en 6 meses', 0),
(3,  3,  3,  3, 2, '2026-01-15 11:15', NULL, 78.0, 178, 24.6, 36.8, 120, 80, 76, 97.0, N'Post-op apendicectomía', N'Cicatriz en buenas condiciones', N'Alta definitiva', 0),
(4,  4,  8,  5, 4, '2026-01-18 09:35', NULL, 28.5, 132, 16.4, 36.7, 100, 60, 95, 99.0, N'Chequeo pediátrico', N'Desarrollo normal para su edad', N'Vacuna pentavalente próxima visita', 0),
(5,  5,  1,  6, 2, '2026-01-20 10:05', NULL, 91.0, 170, 31.5, 36.4, 150, 95, 82, 97.5, N'Ajuste medicamento',  N'HTA descontrolada, agregar diurético', N'Agregar clortalidona 12.5mg', 1),
(6,  6,  6,  7, 1, '2026-01-22 11:35', NULL, 60.0, 165, 22.0, 37.0, 115, 75, 70, 99.0, N'Cefaleas frecuentes', N'Migraña sin aura', N'Sumatriptán PRN, profilaxis con propranolol', 0),
(7,  7,  3,  3, 3, '2026-01-25 08:05', 2,    85.0, 180, 26.2, 38.2, 130, 85, 100,95.0, N'Dolor abdominal agudo',N'McBurney positivo, dx apendicitis aguda', N'Cirugía emergente', 1),
(8,  8,  9,  9, 2, '2026-01-28 12:10', NULL, 72.0, 163, 27.1, 36.5, 118, 76, 74, 98.5, N'Control fractura',    N'Consolidación ósea adecuada', N'Retiro de yeso en 2 semanas', 0),
(10,10,  8,  5, 9, '2026-02-03 10:05', NULL, 35.0, 145, 16.6, 36.8, 100, 62, 90, 99.0, N'Vacuna refuerzo',     N'Vacuna aplicada sin reacciones', N'Próxima dosis en 1 año', 0),
(11,11, 11, 12, 1, '2026-02-05 11:15', NULL, 88.0, 172, 29.8, 36.6, 125, 80, 80, 98.0, N'Valoración DM2',      N'HbA1c 8.2%, ajustar dosis insulina', N'Insulina NPH aumentar 2UI nocturna', 0),
(12,12,  2,  4, 1, '2026-02-08 09:40', NULL, 56.0, 160, 21.9, 36.7, 108, 68, 68, 99.0, N'Primera ginecología', N'Sin hallazgos, ciclos regulares', N'Control en 1 año', 0),
(13,13,  7,  8, 2, '2026-02-10 10:10', NULL, 69.0, 174, 22.8, 36.5, 112, 72, 74, 98.0, N'Seguimiento QT',      N'Ciclo 4/6 tolerado, leucopenia leve', N'Próximo ciclo en 21 días', 0),
(14,14,  8,  5, 2, '2026-02-12 11:05', NULL, 38.2, 140, 19.5, 36.9, 100, 60, 92, 99.0, N'Control pediátrico',  N'Sin fiebre, vacunas al día', N'Vitamina D 400UI diario', 0),
(15,15,  5,  9, 2, '2026-02-15 09:05', NULL, 80.0, 176, 25.8, 36.6, 120, 78, 75, 98.5, N'Fisioterapia',        N'Movilidad mejorada post-fractura', N'Fisioterapia 3x por semana', 0),
(16,16,  6,  7, 1, '2026-02-18 10:35', NULL, 63.5, 168, 22.5, 36.8, 110, 70, 72, 99.0, N'Revisión neurológica',N'Migraña crónica, buen control', N'Mantener topiramate', 0),
(17,17, 13, 14, 2, '2026-02-20 11:10', NULL, 74.0, 171, 25.3, 36.4, 130, 85, 70, 97.0, N'ERC estadio 3',       N'Creatinina 2.1, FG 38 ml/min', N'Nefrología cada 3 meses', 0),
(18,18,  2,  4, 1, '2026-02-22 09:05', NULL, 55.0, 163, 20.7, 36.6, 105, 65, 70, 99.0, N'Primera ginecología', N'Menarquia a los 13, ciclos regulares', N'Papanicolaou en 3 años', 0),
(NULL,5,  1,  6, 3, '2026-03-01 02:30', 1,   91.0, 170, 31.5, 38.0, 180,110, 95, 94.0, N'Crisis hipertensiva',  N'PA 180/110 + cefalea intensa, ingresa UCI', N'Nitroprusiato IV + monitoreo', 1),
(NULL,9,  2,  4, 3, '2026-03-10 15:00', 2,   68.0, 161, 26.2, 37.5, 115, 75, 88, 97.0, N'Sangrado transvaginal',N'Sangrado moderado 6 hrs, ecografía pendiente', N'Reposo, ecografía urgente', 1),
(NULL,13, 7,  8, 2, '2026-04-05 10:00', NULL,68.0, 174, 22.5, 36.5, 110, 70, 72, 98.5, N'Ciclo 5 quimioterapia',N'Ciclo 5/6 completado, náuseas controladas', N'Último ciclo en 21 días', 0);
GO

-- ============================================================
-- 24. CLINICA.DIAGNOSTICO_PACIENTE (continuación)
-- ============================================================
INSERT INTO clinica.diagnostico_paciente (consulta_id, diagnostico_id, tipo_dx, es_confirmado)
VALUES
(1,  1,  N'PRIMARIO',   1),
(2,  20, N'PRIMARIO',   1),
(3,  20, N'PRIMARIO',   1),
(4,  20, N'PRIMARIO',   1),
(5,  1,  N'PRIMARIO',   1),
(5,  13, N'SECUNDARIO', 1),
(6,  5,  N'PRIMARIO',   1),
(7,  4,  N'PRIMARIO',   1),
(8,  5,  N'PRIMARIO',   1),
(9,  2,  N'PRIMARIO',   1),
(10, 20, N'PRIMARIO',   1),
(11, 2,  N'PRIMARIO',   1),
(12, 20, N'PRIMARIO',   1),
(13, 11, N'PRIMARIO',   1),
(14, 20, N'PRIMARIO',   1),
(15, 5,  N'PRIMARIO',   1),
(16, 5,  N'PRIMARIO',   1),
(17, 16, N'PRIMARIO',   1),
(18, 20, N'PRIMARIO',   1),
(19, 1,  N'PRIMARIO',   1),
(20, 5,  N'PRESUNTIVO', 0);
GO

-- ============================================================
-- 25. CLINICA.RECETA (consulta_id existentes, medicamento_id 1..20)
-- ============================================================
INSERT INTO clinica.receta
    (consulta_id, medicamento_id, dosis, frecuencia, duracion_dias,
     via_administracion, indicaciones, surtida)
VALUES
(1,  6,  N'50 mg',   N'Cada 24 hrs',  30,  N'Oral',          N'Tomar en ayunas por la mañana',              1),
(1,  1,  N'500 mg',  N'Cada 8 hrs',   5,   N'Oral',          N'Si hay cefalea asociada a PA alta',          1),
(5,  6,  N'100 mg',  N'Cada 24 hrs',  30,  N'Oral',          N'Doblar dosis de losartan',                   1),
(6,  1,  N'500 mg',  N'Cada 8 hrs',   3,   N'Oral',          N'Para el dolor de cabeza',                    1),
(7,  3,  N'30 mg',   N'Cada 8 hrs',   2,   N'Intramuscular', N'Analgesia post-quirúrgica',                  1),
(7,  2,  N'500 mg',  N'Cada 8 hrs',   7,   N'Oral',          N'Profilaxis antibiótica post-op',             1),
(9,  8,  N'10 UI',   N'Cada 24 hrs',  30,  N'Subcutánea',    N'Insulina NPH nocturna',                      1),
(9,  4,  N'850 mg',  N'Cada 12 hrs',  30,  N'Oral',          N'Con alimentos',                              1),
(11, 8,  N'12 UI',   N'Cada 24 hrs',  30,  N'Subcutánea',    N'Ajuste de dosis nocturna',                   0),
(11, 4,  N'850 mg',  N'Cada 8 hrs',   30,  N'Oral',          N'Con alimentos, tres veces al día',           0),
(13, 10, N'8 mg',    N'Cada 8 hrs',   5,   N'Intravenosa',   N'Antieméticos durante quimioterapia',         1),
(13, 12, N'8 mg',    N'Cada 24 hrs',  3,   N'Intravenosa',   N'Premedicación ciclo QT',                     1),
(15, 1,  N'500 mg',  N'Cada 8 hrs',   5,   N'Oral',          N'Analgesia post-fisioterapia',                1),
(16, 1,  N'1000 mg', N'Cada 12 hrs',  10,  N'Oral',          N'Dolor migraña',                              1),
(17, 14, N'40 mg',   N'Cada 24 hrs',  30,  N'Subcutánea',    N'Anticoagulación en ERC',                     0),
(19, 3,  N'30 mg',   N'Dosis única',  1,   N'Intramuscular', N'Crisis hipertensiva urgente',                1),
(19, 18, N'500 mg',  N'Cada 8 hrs',   7,   N'Intravenosa',   N'Infección secundaria sospechosa',            1),
(20, 5,  N'20 mg',   N'Cada 24 hrs',  14,  N'Oral',          N'Protección gástrica',                        1),
(20, 15, N'100 mg',  N'Cada 12 hrs',  3,   N'Intravenosa',   N'Analgesia post-quirúrgica',                  0),
(14, 1,  N'250 mg',  N'Cada 8 hrs',   3,   N'Oral',          N'Fiebre en caso necesario',                   1);
GO

-- ============================================================
-- 26. CLINICA.HOSPITALIZACION
-- (paciente_id, cama_id, medico_responsable_id, consulta_origen_id,
--  area_ingreso_id, estado_hospitalizacion_id)
-- ============================================================
INSERT INTO clinica.hospitalizacion
    (paciente_id, cama_id, medico_responsable_id, consulta_origen_id,
     area_ingreso_id, estado_hospitalizacion_id,
     fecha_ingreso, fecha_egreso,
     motivo_ingreso, diagnostico_ingreso, diagnostico_egreso,
     dias_estancia_estimados)
VALUES
(5,  2,  1,  5,  2,  1,  '2026-01-20 14:00', NULL,               N'Crisis hipertensiva',         N'HTA severa PA 180/110',        NULL,                          5),
(7,  7,  3,  7,  3,  4,  '2026-01-25 09:00', '2026-01-28 12:00', N'Apendicitis aguda',           N'Apendicitis aguda no perforada',N'Post-apendicectomía lap.',    3),
(9,  9,  2,  20, 4,  2,  '2026-03-10 16:00', '2026-03-14 10:00', N'Sangrado transvaginal',       N'Amenaza de aborto',             N'Alta por mejoría',            4),
(13, 17, 7,  13, 8,  8,  '2026-02-10 11:00', NULL,               N'Hospitalización oncológica',  N'Cáncer mama ciclo 4/6',        NULL,                          5),
(17, 14, 13, 17, 14, 1,  '2026-02-20 12:00', NULL,               N'ERC estadio 3 descompensada', N'Creatinina 2.8, edema',        NULL,                          7),
(1,  14, 1,  1,  6,  10, '2026-03-05 08:00', '2026-03-10 10:00', N'Arritmia supraventricular',   N'TSV paroxística',               N'Cardioversión exitosa',       5),
(3,  6,  3,  3,  3,  2,  '2026-04-01 09:00', '2026-04-04 11:00', N'Hernia inguinal',             N'Hernia inguinal derecha',       N'Post-hernioplastia',          3),
(11, 4,  11, 11, 12, 1,  '2026-04-15 10:00', NULL,               N'Cetoacidosis diabética',      N'DM2 descompensada, CAD',       NULL,                          4),
(15, 19, 5,  15, 9,  11, '2026-04-20 14:00', '2026-04-26 10:00', N'Fractura fémur',              N'Fx. fémur proximal derecho',    N'Post-prótesis cadera total',  6),
(6,  16, 6,  16, 7,  10, '2026-05-01 09:00', '2026-05-05 12:00', N'Status epiléptico',           N'Epilepsia descontrolada',       N'Alta con ajuste medicación',  4),
(2,  10, 2,  NULL,4,  1,  '2026-05-10 07:00', NULL,               N'Parto',                       N'Embarazo 38 SDG',              NULL,                          2),
(4,  12, 8,  4,  5,  10, '2026-05-15 11:00', '2026-05-17 10:00', N'Bronquiolitis',               N'Bronquiolitis viral moderada',  N'Alta con mejoría clínica',    2),
(8,  3,  1,  NULL,2,  9,  '2026-05-20 22:00', NULL,               N'IAM anterior extenso',        N'Infarto agudo miocardio',       NULL,                          7),
(16, 20, 6,  16, 7,  10, '2026-05-25 10:00', '2026-05-28 12:00', N'Neuralgia del trigémino',     N'Síndrome trigémino severo',     N'Control del dolor logrado',   3),
(19, 2,  1,  19, 2,  9,  '2026-06-01 03:00', NULL,               N'Crisis hipertensiva UCI',     N'PA 200/120 + encefalopatía',   NULL,                          7),
(20, 13, 8,  NULL,5,  1,  '2026-06-02 09:00', NULL,               N'Faringitis + fiebre alta',    N'Faringitis estreptocócica',    NULL,                          2),
(14, 11, 8,  14, 5,  1,  '2026-06-03 10:00', NULL,               N'Neumonía atípica',            N'Neumonía viral pediátrica',    NULL,                          4),
(10, 1,  3,  NULL,1,  13, '2026-06-04 20:00', NULL,               N'Dolor abdominal observación', N'Síndrome doloroso abdominal',  NULL,                          1),
(12, 18, 2,  12, 4,  1,  '2026-06-05 08:00', NULL,               N'Embarazo patológico',         N'Gestación 32 SDG + amenaza',   NULL,                          5),
(18, 9,  2,  18, 4,  1,  '2026-06-06 09:00', NULL,               N'Mioma uterino',               N'Mioma submucoso sintomático',  NULL,                          3);
GO

-- ============================================================
-- 27. CLINICA.CIRUGIA
-- (hospitalizacion_id, procedimiento_id, medico_cirujano_id, area_id)
-- ============================================================
INSERT INTO clinica.cirugia
    (hospitalizacion_id, procedimiento_id, medico_cirujano_id, area_id,
     fecha_cirugia, duracion_real_min, resultado, tipo_anestesia, costo_real)
VALUES
(2,  1,  3,  18, '2026-01-25 10:00', 85,  N'EXITOSO',     N'General balanceada',          34500.00),
(7,  20, 3,  18, '2026-04-01 10:00', 65,  N'EXITOSO',     N'Raquídea',                    17500.00),
(9,  13, 5,  18, '2026-04-21 07:00', 145, N'EXITOSO',     N'General + bloqueo espinal',   78000.00),
(6,  5,  1,  6,  '2026-03-06 09:00', 42,  N'EXITOSO',     N'Sedación consciente',         21000.00),
(13, 8,  7,  8,  '2026-05-21 08:00', 30,  N'EXITOSO',     N'Sedación local',               7800.00),
(4,  10, 7,  8,  '2026-02-11 09:00', 175, N'EXITOSO',     N'Sin anestesia (IV)',           17500.00),
(3,  11, 2,  4,  '2026-03-11 07:00', 110, N'EXITOSO',     N'Epidural',                    11500.00),
(11, 11, 2,  4,  '2026-05-10 07:30', 95,  N'EXITOSO',     N'Epidural',                    11000.00),
(15, 6,  6,  7,  '2026-05-02 10:00', 28,  N'EXITOSO',     N'Sin anestesia',                1750.00),
(12, 7,  12, 13, '2026-05-16 11:00', 22,  N'EXITOSO',     N'Sedación consciente',          3400.00),
(5,  9,  13, 14, '2026-01-22 08:00', 235, N'EXITOSO',     N'Sin anestesia (local)',         6300.00),
(8,  9,  13, 14, '2026-04-16 08:00', 240, N'EXITOSO',     N'Sin anestesia (local)',         6300.00),
(17, 5,  1,  6,  '2026-05-21 09:00', 50,  N'EXITOSO',     N'Sedación consciente',         21500.00),
(19, 16, 6,  7,  '2026-06-02 10:00', 18,  N'EXITOSO',     N'Sin anestesia local',          2150.00),
(20, 2,  3,  18, '2026-06-06 11:00', 70,  N'EN PROCESO',  N'General balanceada',          39000.00),
(16, 4,  5,  18, '2026-03-08 08:00', 58,  N'EXITOSO',     N'Raquídea',                    27500.00),
(10, 6,  6,  7,  '2026-05-01 11:00', 25,  N'EXITOSO',     N'Sin anestesia',                1700.00),
(14, 16, 6,  7,  '2026-05-26 09:00', 20,  N'EXITOSO',     N'Sin anestesia local',          2100.00),
(1,  15, 1,  6,  '2026-01-21 10:00', 32,  N'EXITOSO',     N'Sin anestesia',                2450.00),
(18, 17, 2,  4,  '2026-06-04 08:00', 120, N'EXITOSO',     N'General balanceada',          44000.00);
GO

-- ============================================================
-- 28. CLINICA.SIGNOS_VITALES
-- (hospitalizacion_id, enfermero_id)
-- ============================================================
INSERT INTO clinica.signos_vitales
    (hospitalizacion_id, enfermero_id, fecha_registro,
     temperatura, presion_sistolica, presion_diastolica, frecuencia_cardiaca,
     frecuencia_respiratoria, saturacion_o2, glucosa, peso_kg, dolor_escala)
VALUES
(1,  1,  '2026-01-20 14:30', 36.8, 175, 105, 92,  20, 95.0, 105.0, 91.0, 7),
(1,  1,  '2026-01-21 06:00', 36.6, 160, 98,  85,  18, 96.5, 98.0,  NULL, 5),
(1,  17, '2026-01-21 22:00', 36.7, 152, 94,  80,  17, 97.0, 92.0,  NULL, 4),
(2,  3,  '2026-01-25 10:30', 37.2, 125, 82,  88,  18, 97.5, 90.0,  78.0, 6),
(2,  3,  '2026-01-26 06:00', 36.9, 120, 78,  82,  16, 98.0, 88.0,  NULL, 3),
(3,  4,  '2026-03-10 17:00', 37.5, 118, 76,  90,  20, 97.0, NULL,  68.0, 4),
(4,  13, '2026-02-10 12:00', 36.5, 115, 72,  76,  16, 98.5, 95.0,  69.0, 2),
(5,  14, '2026-02-20 13:00', 36.6, 132, 86,  74,  17, 97.0, 88.0,  74.0, 3),
(6,  6,  '2026-03-05 09:00', 36.8, 148, 90,  110, 22, 96.0, 102.0, 82.0, 5),
(7,  3,  '2026-04-01 10:30', 37.0, 122, 80,  84,  17, 97.5, 92.0,  78.0, 4),
(8,  12, '2026-04-15 11:00', 36.5, 128, 84,  78,  16, 98.0, 245.0, 88.0, 3),
(9,  9,  '2026-04-20 15:00', 36.7, 120, 78,  82,  18, 98.0, 94.0,  80.0, 4),
(10, 7,  '2026-05-01 10:00', 36.9, 115, 74,  72,  16, 99.0, 88.0,  60.0, 2),
(11, 4,  '2026-05-10 08:00', 36.6, 112, 70,  75,  15, 99.0, NULL,  62.5, 1),
(12, 5,  '2026-05-15 12:00', 37.8, 102, 64,  110, 28, 93.0, 92.0,  38.2, 5),
(13, 2,  '2026-05-20 23:00', 36.5, 88,  58,  105, 22, 92.0, 108.0, 72.0, 8),
(14, 11, '2026-05-25 11:00', 36.8, 118, 76,  74,  17, 98.5, 90.0,  63.5, 4),
(15, 1,  '2026-06-01 04:00', 36.9, 195, 115, 98,  22, 93.0, 112.0, 91.0, 9),
(16, 5,  '2026-06-02 10:00', 38.5, 105, 65,  105, 30, 95.0, 90.0,  35.0, 6),
(17, 14, '2026-06-03 11:00', 38.2, 108, 68,  112, 32, 94.0, 88.0,  38.2, 7);
GO

-- ============================================================
-- 29. CLINICA.ORDEN_LABORATORIO
-- (al menos un consulta_id o hospitalizacion_id debe ser NOT NULL)
-- ============================================================
INSERT INTO clinica.orden_laboratorio
    (consulta_id, hospitalizacion_id, paciente_id, medico_solicitante_id,
     tipo_estudio_lab_id, prioridad, estado_orden, indicaciones)
VALUES
(1,  NULL, 1,  1,  1,  N'NORMAL',   N'RESULTADOS', N'BH de control anual'),
(1,  NULL, 1,  1,  11, N'NORMAL',   N'RESULTADOS', N'Panel lipídico control'),
(5,  NULL, 5,  1,  2,  N'URGENTE',  N'RESULTADOS', N'QS por crisis hipertensiva'),
(7,  NULL, 7,  3,  1,  N'URGENTE',  N'RESULTADOS', N'BH pre-quirúrgica'),
(NULL,1,   5,  1,  2,  N'URGENTE',  N'RESULTADOS', N'QS monitoreo UCI'),
(NULL,1,   5,  1,  10, N'URGENTE',  N'RESULTADOS', N'TP en paciente anticoagulado'),
(NULL,2,   7,  3,  8,  N'NORMAL',   N'RESULTADOS', N'Cultivo herida quirúrgica'),
(11, NULL, 11, 11, 7,  N'NORMAL',   N'RESULTADOS', N'HbA1c control trimestral'),
(11, NULL, 11, 11, 2,  N'NORMAL',   N'RESULTADOS', N'QS incluyendo glucosa'),
(NULL,5,  17, 13, 12, N'NORMAL',   N'RESULTADOS', N'Creatinina y BUN'),
(13, NULL, 13, 7,  1,  N'NORMAL',   N'RESULTADOS', N'BH pre-ciclo QT'),
(NULL,4,  13, 7,  4,  N'URGENTE',  N'RESULTADOS', N'PCR marcador inflamatorio'),
(17, NULL, 17, 13, 12, N'NORMAL',   N'RESULTADOS', N'Creatinina control'),
(NULL,8,  11, 11, 9,  N'URGENTE',  N'RESULTADOS', N'Gasometría en CAD'),
(NULL,13, 8,  1,  5,  N'URGENTE',  N'RESULTADOS', N'Troponina en sospecha IAM'),
(NULL,13, 8,  1,  10, N'URGENTE',  N'RESULTADOS', N'TP por anticoagulación'),
(6,  NULL, 6,  6,  6,  N'NORMAL',   N'RESULTADOS', N'TSH en paciente con migraña'),
(19, NULL, 9,  2,  1,  N'NORMAL',   N'RESULTADOS', N'BH embarazo primer trimestre'),
(NULL,15, 19, 1,  2,  N'URGENTE',  N'RESULTADOS', N'QS crisis hipertensiva UCI'),
(NULL,19, 12, 2,  18, N'NORMAL',   N'SOLICITADA', N'Antígeno dengue por fiebre');
GO

-- ============================================================
-- 30. CLINICA.RESULTADO_LABORATORIO
-- (orden_lab_id 1..20)
-- ============================================================
INSERT INTO clinica.resultado_laboratorio
    (orden_lab_id, fecha_resultado, resultado_texto, resultado_num,
     unidad, valor_referencia, anormal, validado_por, estatus_resultado)
VALUES
(1,  '2026-01-10 14:00', N'Hb 14.2, leucocitos 7500, plaquetas 220000', NULL,   N'--',    N'Ver valores ref.',   0, N'QFB López',   N'FINAL'),
(2,  '2026-01-10 14:30', N'CT 195, LDL 120, HDL 45, TG 160',           NULL,   N'mg/dL', N'CT < 200',           0, N'QFB López',   N'FINAL'),
(3,  '2026-01-20 16:00', N'Glucosa 105, creat 1.1, urea 30',            NULL,   N'mg/dL', N'Glucosa 70-100',     1, N'QFB Martínez',N'FINAL'),
(4,  '2026-01-25 09:30', N'Hb 13.8, leucocitos 14200, plaquetas 180000',NULL,   N'--',    N'Ver valores ref.',   1, N'QFB Martínez',N'FINAL'),
(5,  '2026-01-21 06:30', N'Glucosa 115, creat 1.4, urea 45',            NULL,   N'mg/dL', N'Creat 0.6-1.2',     1, N'QFB Soto',    N'FINAL'),
(6,  '2026-01-21 07:00', NULL,                                           15.2,  N'seg',   N'11 - 13 seg',        1, N'QFB Soto',    N'FINAL'),
(7,  '2026-01-28 10:00', N'Sin crecimiento bacteriano',                  NULL,  N'--',    N'Sin crecimiento',    0, N'QFB Herrera', N'FINAL'),
(8,  '2026-02-05 13:00', NULL,                                           8.2,   N'%',     N'< 5.7% normal',      1, N'QFB Torres',  N'FINAL'),
(9,  '2026-02-05 13:30', N'Glucosa 210, creat 1.0, urea 28',            NULL,  N'mg/dL', N'Glucosa 70-100',     1, N'QFB Torres',  N'FINAL'),
(10, '2026-02-22 10:00', NULL,                                           2.1,   N'mg/dL', N'Hombre: 0.74-1.35',  1, N'QFB Ruiz',    N'FINAL'),
(11, '2026-02-10 12:30', N'Hb 10.5, leucocitos 2800, plaquetas 95000',  NULL,  N'--',    N'Leucopenia leve',    1, N'QFB Flores',  N'FINAL'),
(12, '2026-02-11 08:00', NULL,                                           42.0,  N'mg/L',  N'< 5.0 mg/L',         1, N'QFB Flores',  N'FINAL'),
(13, '2026-02-20 14:00', NULL,                                           2.3,   N'mg/dL', N'Hombre: 0.74-1.35',  1, N'QFB Ruiz',    N'FINAL'),
(14, '2026-04-15 12:00', N'pH 7.28, pO2 88, pCO2 28, HCO3 14',        NULL,  N'--',    N'pH 7.35-7.45',       1, N'QFB Vega',    N'FINAL'),
(15, '2026-05-20 23:30', NULL,                                           1850.0,N'ng/L',  N'< 14 ng/L',          1, N'QFB Medina',  N'FINAL'),
(16, '2026-05-20 23:45', NULL,                                           18.5,  N'seg',   N'11 - 13 seg',        1, N'QFB Medina',  N'FINAL'),
(17, '2026-02-18 14:00', NULL,                                           3.8,   N'mUI/L', N'0.27 - 4.20 mUI/L',  0, N'QFB García',  N'FINAL'),
(18, '2026-03-10 18:00', N'Hb 11.2, leucocitos 9500, plaquetas 245000', NULL,  N'--',    N'Ver valores ref.',   0, N'QFB Ramírez',  N'FINAL'),
(19, '2026-06-01 05:00', N'Glucosa 188, creat 1.8, urea 52',            NULL,  N'mg/dL', N'Creat 0.6-1.2',     1, N'QFB Soto',    N'FINAL'),
(20, NULL,                NULL,                                           NULL,  NULL,     NULL,                  0, NULL,           N'PRELIMINAR');
GO

-- ============================================================
-- 31. CLINICA.TRASLADO_CAMA
-- ============================================================
INSERT INTO clinica.traslado_cama
    (hospitalizacion_id, cama_origen_id, cama_destino_id,
     fecha_traslado, motivo, autorizado_por_medico_id)
VALUES
(1,  2,  3,  '2026-01-21 08:00', N'Empeoramiento PA, requiere UCI',           1),
(6,  14, 15, '2026-03-06 11:00', N'Traslado a cama con monitoreo cardíaco',   1),
(8,  4,  5,  '2026-04-16 09:00', N'Aislamiento por infección intrahospitalaria',13),
(13, 3,  4,  '2026-05-21 07:00', N'Mejoría clínica, sale de UCI crítica',     1),
(15, 19, 2,  '2026-06-01 04:00', N'Crisis UCI, traslado urgente',             1),
(4,  17, 18, '2026-02-12 10:00', N'Cama oncológica disponible',               7),
(11, 10, 11, '2026-05-11 09:00', N'Traslado a habitación post-parto privada', 2),
(9,  19, 7,  '2026-04-22 14:00', N'Post-quirúrgico traslado a cirugía',       5),
(7,  6,  8,  '2026-04-02 10:00', N'Habitación privada disponible',            3),
(5,  1,  2,  '2026-01-20 15:00', N'Cama UCI disponible',                      1),
(2,  7,  6,  '2026-01-26 10:00', N'Alta UCI, traslado a cirugía general',     3),
(14, 20, 16, '2026-05-26 10:00', N'Traslado a Neurología post UCI',           6),
(10, 16, 7,  '2026-05-02 11:00', N'Traslado a área de aislamiento',           6),
(16, 12, 13, '2026-06-03 12:00', N'Cama pediátrica disponible en otro piso',  8),
(12, 12, 11, '2026-05-16 09:00', N'Traslado a sala pediátrica general',       8),
(17, 14, 3,  '2026-06-04 12:00', N'Traslado preventivo a UCI',               13),
(3,  9,  10, '2026-03-12 08:00', N'Cambio de cama ginecológica disponible',   2),
(20, 9,  10, '2026-06-07 10:00', N'Cambio por limpieza profunda',             2),
(19, 2,  5,  '2026-06-02 06:00', N'Traslado a UCI aislamiento',               1),
(18, 18, 17, '2026-06-05 11:00', N'Cama oncológica disponible para mioma',    2);
GO

-- ============================================================
-- 32. CLINICA.ADMINISTRACION_MEDICAMENTO
-- ============================================================
INSERT INTO clinica.administracion_medicamento
    (hospitalizacion_id, receta_id, medicamento_id, enfermero_id,
     fecha_administracion, dosis_administrada, via_administracion, reaccion_adversa)
VALUES
(1,  1,  6,  1,  '2026-01-20 20:00', N'50 mg',    N'Oral',          0),
(1,  2,  1,  1,  '2026-01-20 20:00', N'500 mg',   N'Oral',          0),
(1,  NULL,17, 17, '2026-01-21 22:00', N'10 mg/2ml',N'Intravenosa',  0),
(2,  5,  3,  3,  '2026-01-25 14:00', N'30 mg',    N'Intramuscular', 0),
(2,  6,  2,  3,  '2026-01-25 20:00', N'500 mg',   N'Oral',          0),
(4,  12, 12, 13, '2026-02-10 12:00', N'8 mg/2ml', N'Intravenosa',  0),
(4,  11, 10, 13, '2026-02-10 14:00', N'8 mg',     N'Intravenosa',  0),
(5,  17, 14, 14, '2026-02-20 14:00', N'40 mg',    N'Subcutánea',   0),
(5,  NULL,16,14, '2026-02-20 20:00', N'50 mg/2ml',N'Intravenosa',  0),
(6,  NULL,6,  6, '2026-03-05 10:00', N'100 mg',   N'Oral',          0),
(7,  7,  3,  3,  '2026-04-01 12:00', N'30 mg',    N'Intramuscular', 0),
(7,  8,  2,  3,  '2026-04-01 22:00', N'500 mg',   N'Oral',          0),
(8,  9,  8,  12, '2026-04-15 22:00', N'12 UI',    N'Subcutánea',   0),
(8,  10, 4,  12, '2026-04-15 08:00', N'850 mg',   N'Oral',          0),
(9,  NULL,14, 9, '2026-04-20 16:00', N'40 mg',    N'Subcutánea',   0),
(13, NULL,6,  2, '2026-05-20 23:00', N'100 mg',   N'Oral',          0),
(13, NULL,13, 2, '2026-05-21 06:00', N'10 mg',    N'Intravenosa',  1),
(15, NULL,3,  1, '2026-06-01 04:00', N'30 mg',    N'Intramuscular', 0),
(15, NULL,18, 1, '2026-06-01 06:00', N'500 mg IV',N'Intravenosa',  0),
(11, NULL,10, 4, '2026-05-10 09:00', N'8 mg',     N'Intravenosa',  0);
GO

-- ============================================================
-- 33. BILLING.FACTURA
-- ============================================================
INSERT INTO billing.factura
    (folio_factura, paciente_id, hospitalizacion_id, consulta_id,
     fecha_emision, subtotal, iva, descuento, total,
     estado_pago_id, metodo_pago_id, referencia_pago)
VALUES
(N'FAC-2026-0001', 1,  NULL, 1,  '2026-01-10', 1200.00,  192.00,  0.00,   1392.00,  2, 1,  NULL),
(N'FAC-2026-0002', 2,  NULL, 2,  '2026-01-12', 900.00,   144.00,  0.00,   1044.00,  2, 2,  N'TPV-0001'),
(N'FAC-2026-0003', 3,  NULL, 3,  '2026-01-15', 800.00,   128.00,  0.00,   928.00,   2, 1,  NULL),
(N'FAC-2026-0004', 7,  2,    7,  '2026-01-28', 52000.00, 8320.00, 500.00, 59820.00, 2, 6,  N'SEG-AXA-0100'),
(N'FAC-2026-0005', 5,  1,    5,  '2026-02-01', 38000.00, 6080.00, 0.00,   44080.00, 3, 3,  N'TPV-0050'),
(N'FAC-2026-0006', 11, NULL, 11, '2026-02-05', 1500.00,  240.00,  0.00,   1740.00,  2, 1,  NULL),
(N'FAC-2026-0007', 13, 4,    13, '2026-02-15', 95000.00, 15200.00,5000.00,105200.00,8, 6,  N'SEG-GNP-0200'),
(N'FAC-2026-0008', 17, 5,    17, '2026-03-01', 42000.00, 6720.00, 0.00,   48720.00, 2, 4,  N'SPEI-0300'),
(N'FAC-2026-0009', 9,  3,    20, '2026-03-15', 18000.00, 2880.00, 0.00,   20880.00, 2, 6,  N'SEG-MAP-0400'),
(N'FAC-2026-0010', 15, 9,    15, '2026-05-01', 98000.00, 15680.00,2000.00,111680.00,3, 3,  N'TPV-0200'),
(N'FAC-2026-0011', 6,  10,   16, '2026-05-06', 25000.00, 4000.00, 0.00,   29000.00, 2, 4,  N'SPEI-0500'),
(N'FAC-2026-0012', 1,  6,    NULL,'2026-03-11', 32000.00, 5120.00, 0.00,   37120.00, 2, 6,  N'SEG-GNP-0600'),
(N'FAC-2026-0013', 3,  7,    NULL,'2026-04-05', 22000.00, 3520.00, 500.00, 25020.00, 2, 1,  NULL),
(N'FAC-2026-0014', 8,  13,   NULL,'2026-06-01', 75000.00, 12000.00,0.00,   87000.00, 1, NULL,NULL),
(N'FAC-2026-0015', 4,  12,   4,  '2026-05-18', 14000.00, 2240.00, 0.00,   16240.00, 2, 2,  N'TPV-0600'),
(N'FAC-2026-0016', 2,  11,   NULL,'2026-05-12', 15000.00, 2400.00, 0.00,   17400.00, 2, 1,  NULL),
(N'FAC-2026-0017', 16, 14,   16, '2026-05-29', 10000.00, 1600.00, 0.00,   11600.00, 2, 3,  N'TPV-0700'),
(N'FAC-2026-0018', 12, NULL, 12, '2026-02-08', 750.00,   120.00,  0.00,   870.00,   2, 2,  N'TPV-0800'),
(N'FAC-2026-0019', 14, NULL, 14, '2026-02-12', 600.00,   96.00,   0.00,   696.00,   2, 9,  NULL),
(N'FAC-2026-0020', 18, NULL, 18, '2026-02-22', 700.00,   112.00,  0.00,   812.00,   2, 1,  NULL);
GO

-- ============================================================
-- 34. BILLING.DETALLE_FACTURA
-- ============================================================
INSERT INTO billing.detalle_factura
    (factura_id, renglon_numero, concepto, procedimiento_id, medicamento_id,
     cantidad, precio_unitario, porcentaje_descuento, importe)
VALUES
(1,  1, N'Consulta cardiología primera vez',   NULL, NULL, 1, 1200.00, 0,    1200.00),
(2,  1, N'Consulta ginecología primera vez',   NULL, NULL, 1,  900.00, 0,     900.00),
(3,  1, N'Consulta post-quirúrgica',           NULL, NULL, 1,  800.00, 0,     800.00),
(4,  1, N'Apendicectomía laparoscópica',       1,    NULL, 1, 34500.00,0,   34500.00),
(4,  2, N'Estancia hospitalaria 3 días',       NULL, NULL, 3,  2400.00,0,    7200.00),
(4,  3, N'Amoxicilina 500mg x14',             NULL, 2,    14,    8.00, 0,     112.00),
(4,  4, N'Ketorolaco 30mg x6',                NULL, 3,    6,    15.00, 0,      90.00),
(5,  1, N'UCI estancia 5 días',               NULL, NULL, 5,  8000.00, 0,   40000.00),
(5,  2, N'Nitroprusiato IV',                  NULL, NULL, 1,  2500.00, 0,    2500.00),
(6,  1, N'Consulta endocrinología',           NULL, NULL, 1,  1500.00, 0,    1500.00),
(7,  1, N'Quimioterapia ciclo 4/6',           10,   NULL, 1, 18000.00, 0,   18000.00),
(7,  2, N'Ondansetrón 8mg x6',               NULL, 10,   6,    22.00, 0,     132.00),
(7,  3, N'Dexametasona 8mg x3',              NULL, 12,   3,    18.00, 0,      54.00),
(7,  4, N'Hospitalización oncológica 5 días', NULL, NULL, 5,  3500.00, 0,   17500.00),
(8,  1, N'Hemodiálisis x2 sesiones',         9,    NULL, 2,  6500.00, 0,   13000.00),
(8,  2, N'Enoxaparina 40mg x14',             NULL, 14,  14,    85.00, 0,    1190.00),
(9,  1, N'Estancia hospitalaria parto',       11,   NULL, 1, 12000.00, 0,   12000.00),
(9,  2, N'Medicamentos parto',               NULL, NULL, 1,  3000.00, 0,    3000.00),
(10, 1, N'Prótesis total de cadera',         13,   NULL, 1, 80000.00, 0,   80000.00),
(10, 2, N'Enoxaparina 40mg x10',            NULL, 14,  10,    85.00, 0,     850.00);
GO

-- ============================================================
-- 35. BILLING.PAGO
-- ============================================================
INSERT INTO billing.pago
    (factura_id, metodo_pago_id, fecha_pago, monto, moneda,
     referencia_operacion, confirmado, recibido_por)
VALUES
(1,  1,  '2026-01-10', 1392.00,   N'MXN', NULL,           1, N'Caja 01 - Rosa Méndez'),
(2,  2,  '2026-01-12', 1044.00,   N'MXN', N'TPV-0001',    1, N'Caja 02 - Jorge Reyes'),
(3,  1,  '2026-01-15', 928.00,    N'MXN', NULL,           1, N'Caja 01 - Rosa Méndez'),
(4,  6,  '2026-01-29', 59820.00,  N'MXN', N'SEG-AXA-0100',1, N'Cuentas x Cobrar'),
(5,  3,  '2026-02-01', 20000.00,  N'MXN', N'TPV-0050',    1, N'Caja 03 - Luis Garza'),
(6,  1,  '2026-02-05', 1740.00,   N'MXN', NULL,           1, N'Caja 01 - Rosa Méndez'),
(7,  6,  '2026-02-16', 105200.00, N'MXN', N'SEG-GNP-0200',1, N'Cuentas x Cobrar'),
(8,  4,  '2026-03-02', 48720.00,  N'MXN', N'SPEI-0300',   1, N'Tesorería'),
(9,  6,  '2026-03-16', 20880.00,  N'MXN', N'SEG-MAP-0400',1, N'Cuentas x Cobrar'),
(11, 4,  '2026-05-07', 29000.00,  N'MXN', N'SPEI-0500',   1, N'Tesorería'),
(12, 6,  '2026-03-12', 37120.00,  N'MXN', N'SEG-GNP-0600',1, N'Cuentas x Cobrar'),
(13, 1,  '2026-04-06', 25020.00,  N'MXN', NULL,           1, N'Caja 02 - Jorge Reyes'),
(15, 2,  '2026-05-19', 16240.00,  N'MXN', N'TPV-0600',    1, N'Caja 03 - Luis Garza'),
(16, 1,  '2026-05-13', 17400.00,  N'MXN', NULL,           1, N'Caja 01 - Rosa Méndez'),
(17, 3,  '2026-05-30', 11600.00,  N'MXN', N'TPV-0700',    1, N'Caja 02 - Jorge Reyes'),
(18, 2,  '2026-02-08', 870.00,    N'MXN', N'TPV-0800',    1, N'Caja 03 - Luis Garza'),
(19, 9,  '2026-02-12', 696.00,    N'MXN', NULL,           1, N'Caja IMSS'),
(20, 1,  '2026-02-22', 812.00,    N'MXN', NULL,           1, N'Caja 01 - Rosa Méndez'),
(5,  3,  '2026-02-15', 24080.00,  N'MXN', N'TPV-0051',    1, N'Pago parcial saldo'),
(10, 3,  '2026-05-05', 50000.00,  N'MXN', N'TPV-0201',    1, N'Anticipo prótesis cadera');
GO