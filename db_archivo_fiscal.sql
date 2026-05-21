-- ============================================================
-- SISTEMA DE CONTROL DE CARPETAS FISCALES - ARCHIVO CENTRAL
-- Universidad Continental - Ingeniería Web
-- Base de datos: db_archivo_fiscal
-- ============================================================

CREATE DATABASE IF NOT EXISTS db_archivo_fiscal
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE db_archivo_fiscal;

-- ============================================================
-- TABLA: fiscalias
-- Entidad maestra - debe pre-registrarse
-- ============================================================
CREATE TABLE fiscalias (
    id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    codigo      VARCHAR(20)  NOT NULL UNIQUE COMMENT 'Ej: 4FPPC HYO',
    nombre      VARCHAR(150) NOT NULL,
    activo      TINYINT(1)   NOT NULL DEFAULT 1,
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB COMMENT='Fiscalías registradas';

-- ============================================================
-- TABLA: despachos
-- Entidad maestra - pertenece a una fiscalía
-- ============================================================
CREATE TABLE despachos (
    id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    fiscalia_id INT UNSIGNED NOT NULL,
    nombre      VARCHAR(150) NOT NULL COMMENT 'Ej: 3D',
    activo      TINYINT(1)   NOT NULL DEFAULT 1,
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_despacho_fiscalia
        FOREIGN KEY (fiscalia_id) REFERENCES fiscalias(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Despachos por fiscalía';

-- ============================================================
-- TABLA: carpetas
-- Entidad principal del sistema
-- ============================================================
CREATE TABLE carpetas (
    id                  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nro_carpeta_fiscal  VARCHAR(30)  NOT NULL UNIQUE COMMENT 'Ej: 12-2026',
    imputado            VARCHAR(200) NOT NULL,
    agraviado           VARCHAR(200) NOT NULL,
    delito              VARCHAR(200) NOT NULL,
    fiscalia_id         INT UNSIGNED NOT NULL,
    despacho_id         INT UNSIGNED NOT NULL,
    fiscal_responsable  VARCHAR(200) NOT NULL,
    folios              INT UNSIGNED NOT NULL DEFAULT 0,
    correo_electronico  VARCHAR(150) NOT NULL,
    estado              ENUM(
                            'ARCHIVO_CENTRAL',
                            'PRESTADA',
                            'DEVUELTA',
                            'DESARCHIVADA'
                        ) NOT NULL DEFAULT 'ARCHIVO_CENTRAL'
                        COMMENT 'Estado actual de la carpeta',
    estado_archivo      VARCHAR(80)  NOT NULL DEFAULT 'ARCHIVO CONSENTIDO'
                        COMMENT 'Ej: ARCHIVO CONSENTIDO',
    fecha_registro      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_carpeta_fiscalia
        FOREIGN KEY (fiscalia_id) REFERENCES fiscalias(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_carpeta_despacho
        FOREIGN KEY (despacho_id) REFERENCES despachos(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Carpetas fiscales del archivo central';

-- ============================================================
-- TABLA: prestamos
-- Registro de préstamos de carpetas
-- ============================================================
CREATE TABLE prestamos (
    id                  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    carpeta_id          INT UNSIGNED NOT NULL,
    fiscalia_solicitante VARCHAR(150) NOT NULL,
    solicitante         VARCHAR(200) NOT NULL,
    fecha_prestamo      DATE         NOT NULL,
    motivo              VARCHAR(500) NOT NULL,
    estado              ENUM('ACTIVO', 'DEVUELTO') NOT NULL DEFAULT 'ACTIVO',
    correo_alerta_5_enviado  TINYINT(1) NOT NULL DEFAULT 0
                             COMMENT '1 si ya se envió correo a los 5 días',
    correo_alerta_10_enviado TINYINT(1) NOT NULL DEFAULT 0
                             COMMENT '1 si ya se envió correo a los 10 días',
    created_at          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_prestamo_carpeta
        FOREIGN KEY (carpeta_id) REFERENCES carpetas(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Préstamos de carpetas fiscales';

-- ============================================================
-- TABLA: devoluciones
-- Registro de devoluciones de carpetas prestadas
-- ============================================================
CREATE TABLE devoluciones (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    carpeta_id      INT UNSIGNED NOT NULL,
    prestamo_id     INT UNSIGNED NOT NULL,
    fecha_devolucion DATE        NOT NULL,
    verificado_por  VARCHAR(200) NOT NULL COMMENT 'Persona que verifica la devolución',
    observaciones   TEXT,
    created_at      DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_devolucion_carpeta
        FOREIGN KEY (carpeta_id) REFERENCES carpetas(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_devolucion_prestamo
        FOREIGN KEY (prestamo_id) REFERENCES prestamos(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Devoluciones de carpetas prestadas';

-- ============================================================
-- TABLA: desarchivamientos
-- Registro de carpetas desarchivadas (estado final)
-- ============================================================
CREATE TABLE desarchivamientos (
    id                  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    carpeta_id          INT UNSIGNED NOT NULL,
    solicitante         VARCHAR(200) NOT NULL,
    motivo              TEXT         NOT NULL,
    fecha_desarchivamiento DATE      NOT NULL,
    registrado_por      VARCHAR(200) NOT NULL,
    created_at          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_desarchivamiento_carpeta
        FOREIGN KEY (carpeta_id) REFERENCES carpetas(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Carpetas desarchivadas (estado final irreversible)';

-- ============================================================
-- TABLA: historico_movimientos
-- Log completo de todos los movimientos de cada carpeta
-- ============================================================
CREATE TABLE historico_movimientos (
    id                  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    carpeta_id          INT UNSIGNED NOT NULL,
    tipo_movimiento     ENUM(
                            'INGRESO',
                            'PRESTAMO',
                            'DEVOLUCION',
                            'DESARCHIVAMIENTO'
                        ) NOT NULL,
    descripcion         TEXT         NOT NULL
                        COMMENT 'Detalle legible del movimiento',
    usuario_responsable VARCHAR(200) NOT NULL,
    fecha_movimiento    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_historico_carpeta
        FOREIGN KEY (carpeta_id) REFERENCES carpetas(id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB COMMENT='Historial completo de movimientos por carpeta';

-- ============================================================
-- ÍNDICES adicionales para mejorar búsquedas
-- ============================================================
CREATE INDEX idx_carpetas_estado        ON carpetas(estado);
CREATE INDEX idx_carpetas_fiscalia      ON carpetas(fiscalia_id);
CREATE INDEX idx_carpetas_despacho      ON carpetas(despacho_id);
CREATE INDEX idx_carpetas_fecha         ON carpetas(fecha_registro);
CREATE INDEX idx_prestamos_estado       ON prestamos(estado);
CREATE INDEX idx_prestamos_carpeta      ON prestamos(carpeta_id);
CREATE INDEX idx_historico_carpeta      ON historico_movimientos(carpeta_id);
CREATE INDEX idx_historico_tipo         ON historico_movimientos(tipo_movimiento);

-- ============================================================
-- ============================================================
-- DATOS DE PRUEBA - Fiscalías
-- ============================================================
INSERT INTO fiscalias (codigo, nombre) VALUES
('1FPPC HYO', 'Primera Fiscalía Provincial Penal Corporativa de Huancayo'),
('2FPPC HYO', 'Segunda Fiscalía Provincial Penal Corporativa de Huancayo'),
('3FPPC HYO', 'Tercera Fiscalía Provincial Penal Corporativa de Huancayo'),
('4FPPC HYO', 'Cuarta Fiscalía Provincial Penal Corporativa de Huancayo'),
('5FPPC HYO', 'Quinta Fiscalía Provincial Penal Corporativa de Huancayo'),
('FPFC HYO',  'Fiscalía Provincial de Familia Corporativa de Huancayo'),
('FPPCH HYO', 'Fiscalía Provincial Penal Corporativa de Huancayo - Chilca'),
('FPMA HYO',  'Fiscalía Provincial de Medio Ambiente de Huancayo');

-- ============================================================
-- DATOS DE PRUEBA - Despachos
-- ============================================================
INSERT INTO despachos (fiscalia_id, nombre) VALUES
-- 1FPPC HYO
(1, '1D'), (1, '2D'), (1, '3D'),
-- 2FPPC HYO
(2, '1D'), (2, '2D'), (2, '3D'),
-- 3FPPC HYO
(3, '1D'), (3, '2D'),
-- 4FPPC HYO
(4, '1D'), (4, '2D'), (4, '3D'),
-- 5FPPC HYO
(5, '1D'), (5, '2D'),
-- FPFC HYO
(6, '1D'), (6, '2D'),
-- FPPCH HYO
(7, '1D'),
-- FPMA HYO
(8, '1D');

-- ============================================================
-- DATOS DE PRUEBA - Carpetas fiscales
-- ============================================================
INSERT INTO carpetas (
    nro_carpeta_fiscal, imputado, agraviado, delito,
    fiscalia_id, despacho_id, fiscal_responsable,
    folios, correo_electronico,
    estado, estado_archivo, fecha_registro
) VALUES
-- ─── ARCHIVO_CENTRAL ─────────────────────────────────────────
('101-2024', 'CARLOS MENDOZA RIOS',      'ESTADO PERUANO',            'PECULADO DOLOSO',                   1, 1,  'ELENA QUISPE TARAZONA',    145, 'equispe@mpfn.gob.pe',   'ARCHIVO_CENTRAL', 'ARCHIVO CONSENTIDO', '2024-03-10 08:30:00'),
('102-2024', 'ROSA HUAMAN CCOPA',        'LUCIA TORRES VALDEZ',       'LESIONES LEVES',                    1, 2,  'JORGE PARIONA GOMEZ',       78, 'jpariona@mpfn.gob.pe',  'ARCHIVO_CENTRAL', 'ARCHIVO DEFINITIVO', '2024-04-22 09:00:00'),
('103-2024', 'MIGUEL TORRES RIVAS',      'BANCO DE CREDITO DEL PERU', 'ESTAFA AGRAVADA',                   2, 4,  'CARMEN SAENZ HUAROC',      310, 'csaenz@mpfn.gob.pe',    'ARCHIVO_CENTRAL', 'ARCHIVO CONSENTIDO', '2024-05-15 10:15:00'),
('104-2024', 'PEDRO CASTILLO LLANOS',    'MUNICIPALIDAD DE EL TAMBO', 'APROPIACION ILICITA',               2, 5,  'RAUL BERROCAL PAUCAR',     220, 'rberrocal@mpfn.gob.pe', 'ARCHIVO_CENTRAL', 'ARCHIVO DEFINITIVO', '2024-06-03 11:00:00'),
('105-2024', 'ANA LAURA QUISPE FLORES',  'JOSE VARGAS DELGADO',       'AMENAZAS',                          3, 7,  'PATRICIA LEON CCANTO',      55, 'pleon@mpfn.gob.pe',     'ARCHIVO_CENTRAL', 'ARCHIVO CONSENTIDO', '2024-07-18 08:45:00'),
('106-2024', 'WALTER SOLANO HINOSTROZA', 'ALICIA RAMOS BENDEZU',      'VIOLENCIA FAMILIAR',                6, 14, 'NADIA FLORES CCORAHUA',     90, 'nflores@mpfn.gob.pe',   'ARCHIVO_CENTRAL', 'ARCHIVO CONSENTIDO', '2024-08-05 09:30:00'),
('107-2024', 'ROBERTO CHAVEZ PALOMINO',  'EMPRESA MINSUR S.A.',        'DEFRAUDACION TRIBUTARIA',           4, 9,  'LUIS ALVAREZ CARHUAS',     400, 'lalvarez@mpfn.gob.pe',  'ARCHIVO_CENTRAL', 'ARCHIVO DEFINITIVO', '2024-09-12 10:00:00'),
('108-2024', 'YENI CALLUPE HUANCA',      'NIÑOS DE LA COMUNIDAD',      'OMISION A LA ASISTENCIA FAMILIAR',  6, 15, 'NADIA FLORES CCORAHUA',    60, 'nflores@mpfn.gob.pe',   'ARCHIVO_CENTRAL', 'ARCHIVO CONSENTIDO', '2024-10-01 08:00:00'),
('109-2024', 'FERNANDO NAJARRO LEON',    'ESTADO PERUANO',             'TRAFICO ILICITO DE DROGAS',         5, 12, 'OSCAR MEZA TRAVEZANO',     500, 'omeza@mpfn.gob.pe',     'ARCHIVO_CENTRAL', 'ARCHIVO DEFINITIVO', '2024-11-20 14:00:00'),
('110-2024', 'SILVIA CAMPOS RIVERA',     'JULIO GUTIERREZ RAMOS',      'DAÑOS SIMPLES',                     3, 8,  'PATRICIA LEON CCANTO',      40, 'pleon@mpfn.gob.pe',     'ARCHIVO_CENTRAL', 'ARCHIVO CONSENTIDO', '2024-12-05 09:00:00'),
-- ─── PRESTADA ────────────────────────────────────────────────
('201-2025', 'HECTOR MEZA PALACIOS',     'COMUNIDAD CAMPESINA HUARI',  'USURPACION DE TERRENOS',            4, 10, 'LUIS ALVAREZ CARHUAS',     175, 'lalvarez@mpfn.gob.pe',  'PRESTADA',        'ARCHIVO CONSENTIDO', '2025-01-08 08:30:00'),
('202-2025', 'DIANA LLACUA RAMIREZ',     'BANCO INTERBANK',            'HURTO AGRAVADO',                    1, 3,  'ELENA QUISPE TARAZONA',    130, 'equispe@mpfn.gob.pe',   'PRESTADA',        'ARCHIVO CONSENTIDO', '2025-02-14 10:00:00'),
('203-2025', 'IVAN ROJAS CALDERON',      'GERENCIA REGIONAL JUNIN',    'FALSIFICACION DE DOCUMENTOS',       2, 6,  'CARMEN SAENZ HUAROC',      255, 'csaenz@mpfn.gob.pe',    'PRESTADA',        'ARCHIVO DEFINITIVO', '2025-03-20 09:15:00'),
-- ─── DEVUELTA ─────────────────────────────────────────────────
('301-2025', 'NORMA PEREZ OBREGON',      'PABLO ASTO RAMOS',           'LESIONES GRAVES',                   5, 13, 'OSCAR MEZA TRAVEZANO',     185, 'omeza@mpfn.gob.pe',     'DEVUELTA',        'ARCHIVO CONSENTIDO', '2025-01-25 11:00:00'),
('302-2025', 'EDGAR TELLO CHAVEZ',       'MUNICIPALIDAD PROVINCIAL',   'COLUSION SIMPLE',                   4, 11, 'RAUL BERROCAL PAUCAR',     290, 'rberrocal@mpfn.gob.pe', 'DEVUELTA',        'ARCHIVO DEFINITIVO', '2025-02-10 08:30:00'),
('303-2025', 'MARLENE AGUIRRE SOTO',     'CENTRO EDUCATIVO N 30115',   'ABUSO DE AUTORIDAD',                7, 16, 'JORGE PARIONA GOMEZ',       95, 'jpariona@mpfn.gob.pe',  'DEVUELTA',        'ARCHIVO CONSENTIDO', '2025-03-05 09:45:00'),
-- ─── DESARCHIVADA ─────────────────────────────────────────────
('401-2023', 'JUAN QUISPE MAMANI',       'EMPRESA TRANSPORTES JUNIN',  'HOMICIDIO CULPOSO',                 1, 1,  'ELENA QUISPE TARAZONA',    620, 'equispe@mpfn.gob.pe',   'DESARCHIVADA',    'ARCHIVO CONSENTIDO', '2023-06-15 08:00:00'),
('402-2023', 'NICOLAS TARAZONA VEGA',    'ESTADO PERUANO',             'PECULADO DE USO',                   3, 7,  'PATRICIA LEON CCANTO',     340, 'pleon@mpfn.gob.pe',     'DESARCHIVADA',    'ARCHIVO DEFINITIVO', '2023-09-28 10:30:00'),
-- ─── 2026 mixtas ──────────────────────────────────────────────
('501-2026', 'LIZETH CONDORI HUANCA',    'JOSE ESCOBAR TAPIA',         'ROBO AGRAVADO',                     2, 4,  'CARMEN SAENZ HUAROC',      160, 'csaenz@mpfn.gob.pe',    'ARCHIVO_CENTRAL', 'ARCHIVO CONSENTIDO', '2026-01-07 08:00:00'),
('502-2026', 'ARMANDO PAUCAR CURI',      'ESTADO PERUANO',             'CONTAMINACION AMBIENTAL',           8, 17, 'BEATRIZ ORELLANA POMA',    210, 'borellana@mpfn.gob.pe', 'ARCHIVO_CENTRAL', 'ARCHIVO CONSENTIDO', '2026-01-15 09:00:00'),
('503-2026', 'MARTIN LAZO SULCA',        'ROSA MEZA HILARIO',          'ACTOS CONTRA EL PUDOR',             6, 14, 'NADIA FLORES CCORAHUA',    115, 'nflores@mpfn.gob.pe',   'ARCHIVO_CENTRAL', 'ARCHIVO DEFINITIVO', '2026-02-03 10:00:00'),
('504-2026', 'BRENDA ASTO HUANCA',       'BANCO SCOTIABANK',           'FRAUDE INFORMATICO',                1, 2,  'ELENA QUISPE TARAZONA',     88, 'equispe@mpfn.gob.pe',   'PRESTADA',        'ARCHIVO CONSENTIDO', '2026-02-20 08:30:00'),
('505-2026', 'GENARO CAPCHA ESPINOZA',   'COMUNIDAD NATIVA PANGOA',    'TALA ILEGAL',                       8, 17, 'BEATRIZ ORELLANA POMA',    275, 'borellana@mpfn.gob.pe', 'ARCHIVO_CENTRAL', 'ARCHIVO CONSENTIDO', '2026-03-10 09:00:00');

-- ============================================================
-- DATOS DE PRUEBA - Préstamos
-- ============================================================
INSERT INTO prestamos (
    carpeta_id, fiscalia_solicitante, solicitante,
    fecha_prestamo, motivo, estado,
    correo_alerta_5_enviado, correo_alerta_10_enviado
) VALUES
-- ACTIVOS
(11, '2FPPC HYO', 'DR. MARIO HUANCA SEDANO',
    DATE_SUB(CURDATE(), INTERVAL 2 DAY),
    'Revision de actuados para audiencia de control de acusacion', 'ACTIVO', 0, 0),

(12, '3FPPC HYO', 'DRA. SANDRA VILLANUEVA OROS',
    DATE_SUB(CURDATE(), INTERVAL 5 DAY),
    'Verificacion de folios y confrontacion de pruebas documentales', 'ACTIVO', 1, 0),

(13, '1FPPC HYO', 'DR. HENRY BASILIO TUCTO',
    DATE_SUB(CURDATE(), INTERVAL 12 DAY),
    'Acumulacion de carpetas por conexidad de delitos', 'ACTIVO', 1, 1),

(22, '4FPPC HYO', 'DRA. GLORIA SANTILLAN PENA',
    DATE_SUB(CURDATE(), INTERVAL 3 DAY),
    'Revision de actividad bancaria para complementar informe pericial', 'ACTIVO', 0, 0),

-- DEVUELTOS
(14, '4FPPC HYO', 'DR. CESAR VILCA PACHECO',
    '2025-04-10', 'Diligencias de verificacion de lesiones para informe medico legal', 'DEVUELTO', 1, 0),

(15, '5FPPC HYO', 'DR. RODRIGO CAMPOS HUANCA',
    '2025-04-18', 'Consulta de actuados para audiencia de juicio oral', 'DEVUELTO', 1, 1),

(16, '2FPPC HYO', 'DRA. MILAGROS CAQUI LLANA',
    '2025-05-02', 'Revision de cargo y notificaciones previas al archivo', 'DEVUELTO', 0, 0);

-- ============================================================
-- DATOS DE PRUEBA - Devoluciones
-- ============================================================
INSERT INTO devoluciones (
    carpeta_id, prestamo_id, fecha_devolucion,
    verificado_por, observaciones
) VALUES
(14, 5, '2025-04-17', 'VICTOR NAUPAS RAMOS',
    'Carpeta devuelta completa. Se verificaron 185 folios sin alteraciones.'),

(15, 6, '2025-05-03', 'VICTOR NAUPAS RAMOS',
    'Carpeta devuelta con 290 folios. Folio 47 con enmendadura, se dejo constancia en acta.'),

(16, 7, '2025-05-10', 'LADY GARCIA SULCA',
    'Carpeta devuelta en buen estado. 95 folios verificados correctamente.');

-- ============================================================
-- DATOS DE PRUEBA - Desarchivamientos
-- ============================================================
INSERT INTO desarchivamientos (
    carpeta_id, solicitante, motivo,
    fecha_desarchivamiento, registrado_por
) VALUES
(17, 'DR. FELIX CRISPIN BALTAZAR',
    'Reapertura de investigacion por nuevos elementos de conviccion aportados por testigos',
    '2024-08-20', 'VICTOR NAUPAS RAMOS'),

(18, 'DRA. PATRICIA LEON CCANTO',
    'Nulidad de resolucion de archivo dispuesta por el Fiscal Superior de Control Interno',
    '2025-01-15', 'LADY GARCIA SULCA');

-- ============================================================
-- DATOS DE PRUEBA - Histórico de movimientos
-- ============================================================
INSERT INTO historico_movimientos (
    carpeta_id, tipo_movimiento, descripcion, usuario_responsable, fecha_movimiento
) VALUES
-- Ingresos
(1,  'INGRESO', 'Carpeta ingresada al Archivo Central. N: 101-2024. Delito: PECULADO DOLOSO. Fiscalia: 1FPPC HYO. Despacho: 1D.',              'VICTOR NAUPAS RAMOS', '2024-03-10 08:30:00'),
(2,  'INGRESO', 'Carpeta ingresada al Archivo Central. N: 102-2024. Delito: LESIONES LEVES. Fiscalia: 1FPPC HYO. Despacho: 2D.',              'VICTOR NAUPAS RAMOS', '2024-04-22 09:00:00'),
(3,  'INGRESO', 'Carpeta ingresada al Archivo Central. N: 103-2024. Delito: ESTAFA AGRAVADA. Fiscalia: 2FPPC HYO. Despacho: 1D.',             'LADY GARCIA SULCA',   '2024-05-15 10:15:00'),
(4,  'INGRESO', 'Carpeta ingresada al Archivo Central. N: 104-2024. Delito: APROPIACION ILICITA. Fiscalia: 2FPPC HYO. Despacho: 2D.',         'LADY GARCIA SULCA',   '2024-06-03 11:00:00'),
(5,  'INGRESO', 'Carpeta ingresada al Archivo Central. N: 105-2024. Delito: AMENAZAS. Fiscalia: 3FPPC HYO. Despacho: 1D.',                   'VICTOR NAUPAS RAMOS', '2024-07-18 08:45:00'),
(6,  'INGRESO', 'Carpeta ingresada al Archivo Central. N: 106-2024. Delito: VIOLENCIA FAMILIAR. Fiscalia: FPFC HYO. Despacho: 1D.',           'LADY GARCIA SULCA',   '2024-08-05 09:30:00'),
(7,  'INGRESO', 'Carpeta ingresada al Archivo Central. N: 107-2024. Delito: DEFRAUDACION TRIBUTARIA. Fiscalia: 4FPPC HYO. Despacho: 1D.',     'VICTOR NAUPAS RAMOS', '2024-09-12 10:00:00'),
(8,  'INGRESO', 'Carpeta ingresada al Archivo Central. N: 108-2024. Delito: OMISION ASISTENCIA FAMILIAR. Fiscalia: FPFC HYO. Despacho: 2D.',  'LADY GARCIA SULCA',   '2024-10-01 08:00:00'),
(9,  'INGRESO', 'Carpeta ingresada al Archivo Central. N: 109-2024. Delito: TRAFICO ILICITO DE DROGAS. Fiscalia: 5FPPC HYO. Despacho: 1D.',   'VICTOR NAUPAS RAMOS', '2024-11-20 14:00:00'),
(10, 'INGRESO', 'Carpeta ingresada al Archivo Central. N: 110-2024. Delito: DAÑOS SIMPLES. Fiscalia: 3FPPC HYO. Despacho: 2D.',               'LADY GARCIA SULCA',   '2024-12-05 09:00:00'),
-- Prestadas activas
(11, 'INGRESO',  'Carpeta ingresada al Archivo Central. N: 201-2025. Delito: USURPACION DE TERRENOS. Fiscalia: 4FPPC HYO. Despacho: 2D.',    'VICTOR NAUPAS RAMOS', '2025-01-08 08:30:00'),
(11, 'PRESTAMO', 'Carpeta prestada a: 2FPPC HYO. Solicitante: DR. MARIO HUANCA SEDANO. Motivo: Revision actuados para audiencia.',            'VICTOR NAUPAS RAMOS', DATE_SUB(NOW(), INTERVAL 2 DAY)),
(12, 'INGRESO',  'Carpeta ingresada al Archivo Central. N: 202-2025. Delito: HURTO AGRAVADO. Fiscalia: 1FPPC HYO. Despacho: 3D.',            'LADY GARCIA SULCA',   '2025-02-14 10:00:00'),
(12, 'PRESTAMO', 'Carpeta prestada a: 3FPPC HYO. Solicitante: DRA. SANDRA VILLANUEVA OROS. Motivo: Verificacion de folios.',                 'LADY GARCIA SULCA',   DATE_SUB(NOW(), INTERVAL 5 DAY)),
(13, 'INGRESO',  'Carpeta ingresada al Archivo Central. N: 203-2025. Delito: FALSIFICACION DE DOCUMENTOS. Fiscalia: 2FPPC HYO. Despacho: 3D.', 'VICTOR NAUPAS RAMOS', '2025-03-20 09:15:00'),
(13, 'PRESTAMO', 'Carpeta prestada a: 1FPPC HYO. Solicitante: DR. HENRY BASILIO TUCTO. Motivo: Acumulacion por conexidad de delitos.',        'VICTOR NAUPAS RAMOS', DATE_SUB(NOW(), INTERVAL 12 DAY)),
-- Devueltas
(14, 'INGRESO',    'Carpeta ingresada al Archivo Central. N: 301-2025. Delito: LESIONES GRAVES. Fiscalia: 5FPPC HYO. Despacho: 2D.',         'VICTOR NAUPAS RAMOS', '2025-01-25 11:00:00'),
(14, 'PRESTAMO',   'Carpeta prestada a: 4FPPC HYO. Solicitante: DR. CESAR VILCA PACHECO. Motivo: Verificacion de lesiones.',                 'LADY GARCIA SULCA',   '2025-04-10 09:00:00'),
(14, 'DEVOLUCION', 'Carpeta devuelta por: DR. CESAR VILCA PACHECO. Verificada por: VICTOR NAUPAS RAMOS. Sin observaciones relevantes.',       'VICTOR NAUPAS RAMOS', '2025-04-17 10:30:00'),
(15, 'INGRESO',    'Carpeta ingresada al Archivo Central. N: 302-2025. Delito: COLUSION SIMPLE. Fiscalia: 4FPPC HYO. Despacho: 3D.',         'LADY GARCIA SULCA',   '2025-02-10 08:30:00'),
(15, 'PRESTAMO',   'Carpeta prestada a: 5FPPC HYO. Solicitante: DR. RODRIGO CAMPOS HUANCA. Motivo: Actuados para juicio oral.',              'LADY GARCIA SULCA',   '2025-04-18 08:00:00'),
(15, 'DEVOLUCION', 'Carpeta devuelta por: DR. RODRIGO CAMPOS HUANCA. Verificada por: VICTOR NAUPAS RAMOS. Folio 47 con enmendadura.',        'VICTOR NAUPAS RAMOS', '2025-05-03 11:00:00'),
(16, 'INGRESO',    'Carpeta ingresada al Archivo Central. N: 303-2025. Delito: ABUSO DE AUTORIDAD. Fiscalia: FPPCH HYO. Despacho: 1D.',      'VICTOR NAUPAS RAMOS', '2025-03-05 09:45:00'),
(16, 'PRESTAMO',   'Carpeta prestada a: 2FPPC HYO. Solicitante: DRA. MILAGROS CAQUI LLANA. Motivo: Revision de cargo y notificaciones.',     'LADY GARCIA SULCA',   '2025-05-02 08:30:00'),
(16, 'DEVOLUCION', 'Carpeta devuelta por: DRA. MILAGROS CAQUI LLANA. Verificada por: LADY GARCIA SULCA. 95 folios correctos.',               'LADY GARCIA SULCA',   '2025-05-10 09:00:00'),
-- Desarchivadas
(17, 'INGRESO',          'Carpeta ingresada al Archivo Central. N: 401-2023. Delito: HOMICIDIO CULPOSO. Fiscalia: 1FPPC HYO. Despacho: 1D.', 'VICTOR NAUPAS RAMOS', '2023-06-15 08:00:00'),
(17, 'DESARCHIVAMIENTO', 'Carpeta desarchivada. Solicitante: DR. FELIX CRISPIN BALTAZAR. Motivo: Nuevos elementos de conviccion.',            'VICTOR NAUPAS RAMOS', '2024-08-20 09:00:00'),
(18, 'INGRESO',          'Carpeta ingresada al Archivo Central. N: 402-2023. Delito: PECULADO DE USO. Fiscalia: 3FPPC HYO. Despacho: 1D.',   'LADY GARCIA SULCA',   '2023-09-28 10:30:00'),
(18, 'DESARCHIVAMIENTO', 'Carpeta desarchivada. Solicitante: DRA. PATRICIA LEON CCANTO. Motivo: Nulidad de resolucion de archivo.',           'LADY GARCIA SULCA',   '2025-01-15 10:00:00'),
-- 2026
(19, 'INGRESO',  'Carpeta ingresada al Archivo Central. N: 501-2026. Delito: ROBO AGRAVADO. Fiscalia: 2FPPC HYO. Despacho: 1D.',             'VICTOR NAUPAS RAMOS', '2026-01-07 08:00:00'),
(20, 'INGRESO',  'Carpeta ingresada al Archivo Central. N: 502-2026. Delito: CONTAMINACION AMBIENTAL. Fiscalia: FPMA HYO. Despacho: 1D.',    'LADY GARCIA SULCA',   '2026-01-15 09:00:00'),
(21, 'INGRESO',  'Carpeta ingresada al Archivo Central. N: 503-2026. Delito: ACTOS CONTRA EL PUDOR. Fiscalia: FPFC HYO. Despacho: 1D.',      'VICTOR NAUPAS RAMOS', '2026-02-03 10:00:00'),
(22, 'INGRESO',  'Carpeta ingresada al Archivo Central. N: 504-2026. Delito: FRAUDE INFORMATICO. Fiscalia: 1FPPC HYO. Despacho: 2D.',        'LADY GARCIA SULCA',   '2026-02-20 08:30:00'),
(22, 'PRESTAMO', 'Carpeta prestada a: 4FPPC HYO. Solicitante: DRA. GLORIA SANTILLAN PENA. Motivo: Revision actividad bancaria.',             'VICTOR NAUPAS RAMOS', DATE_SUB(NOW(), INTERVAL 3 DAY)),
(23, 'INGRESO',  'Carpeta ingresada al Archivo Central. N: 505-2026. Delito: TALA ILEGAL. Fiscalia: FPMA HYO. Despacho: 1D.',               'VICTOR NAUPAS RAMOS', '2026-03-10 09:00:00');

-- ============================================================
-- VISTA: vista_carpetas_completa
-- Para consultas con joins ya resueltos
-- ============================================================
CREATE OR REPLACE VIEW vista_carpetas_completa AS
SELECT
    c.id,
    c.nro_carpeta_fiscal,
    c.imputado,
    c.agraviado,
    c.delito,
    f.codigo        AS fiscalia_codigo,
    f.nombre        AS fiscalia_nombre,
    d.nombre        AS despacho_nombre,
    c.fiscal_responsable,
    c.folios,
    c.correo_electronico,
    c.estado,
    c.estado_archivo,
    c.fecha_registro
FROM carpetas c
INNER JOIN fiscalias f ON c.fiscalia_id = f.id
INNER JOIN despachos d ON c.despacho_id = d.id;

-- ============================================================
-- VISTA: vista_prestamos_activos
-- Para el reporte con semáforo de alertas
-- ============================================================
CREATE OR REPLACE VIEW vista_prestamos_activos AS
SELECT
    p.id                    AS prestamo_id,
    c.nro_carpeta_fiscal,
    c.imputado,
    c.correo_electronico,
    f.codigo                AS fiscalia_solicitante_codigo,
    p.fiscalia_solicitante,
    p.solicitante,
    p.fecha_prestamo,
    p.motivo,
    DATEDIFF(CURDATE(), p.fecha_prestamo) AS dias_transcurridos,
    CASE
        WHEN DATEDIFF(CURDATE(), p.fecha_prestamo) <= 3  THEN 'VERDE'
        WHEN DATEDIFF(CURDATE(), p.fecha_prestamo) <= 5  THEN 'AMARILLO'
        ELSE 'ROJO'
    END                     AS semaforo,
    p.correo_alerta_5_enviado,
    p.correo_alerta_10_enviado
FROM prestamos p
INNER JOIN carpetas  c ON p.carpeta_id  = c.id
INNER JOIN fiscalias f ON c.fiscalia_id = f.id
WHERE p.estado = 'ACTIVO';

-- ============================================================
-- VISTA: vista_devoluciones
-- Para el reporte de carpetas devueltas
-- ============================================================
CREATE OR REPLACE VIEW vista_devoluciones AS
SELECT
    dv.id               AS devolucion_id,
    c.nro_carpeta_fiscal,
    c.imputado,
    f.codigo            AS fiscalia_codigo,
    d.nombre            AS despacho_nombre,
    p.solicitante,
    p.fecha_prestamo,
    dv.fecha_devolucion,
    DATEDIFF(dv.fecha_devolucion, p.fecha_prestamo) AS dias_prestado,
    dv.verificado_por,
    dv.observaciones
FROM devoluciones dv
INNER JOIN carpetas  c  ON dv.carpeta_id  = c.id
INNER JOIN prestamos p  ON dv.prestamo_id = p.id
INNER JOIN fiscalias f  ON c.fiscalia_id  = f.id
INNER JOIN despachos d  ON c.despacho_id  = d.id;
