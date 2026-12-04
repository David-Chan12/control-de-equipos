-- Modelo lógico de datos de la Plataforma de Inventario JS2
-- Representa las colecciones de Cloud Firestore como entidades para su diagrama en MySQL Workbench.
-- Los nombres de tablas y columnas son los mismos de las colecciones y campos reales.
-- centros_salud y fallas son catálogos que en el sistema viven en catalogos.js.

CREATE SCHEMA IF NOT EXISTS inventario_js2 DEFAULT CHARACTER SET utf8mb4;
USE inventario_js2;

CREATE TABLE usuarios (
  uid VARCHAR(128) NOT NULL COMMENT 'Identificador de Firebase Authentication',
  nombre VARCHAR(120) NULL,
  email VARCHAR(150) NOT NULL COMMENT 'Debe estar en la lista de cuentas autorizadas',
  PRIMARY KEY (uid),
  UNIQUE INDEX uq_usuarios_email (email)
) ENGINE = InnoDB COMMENT = 'Cuentas autorizadas (Authentication + colección usuarios)';

CREATE TABLE preferencias (
  uid VARCHAR(128) NOT NULL,
  tema ENUM('claro','medio','oscuro') NOT NULL DEFAULT 'claro',
  email VARCHAR(150) NOT NULL,
  actualizado DATETIME NOT NULL,
  PRIMARY KEY (uid),
  CONSTRAINT fk_preferencias_usuarios FOREIGN KEY (uid) REFERENCES usuarios (uid)
) ENGINE = InnoDB COMMENT = 'Modo de color por cuenta';

CREATE TABLE centros_salud (
  clues CHAR(11) NOT NULL COMMENT 'Formato: 5 letras + 6 dígitos',
  centroSalud VARCHAR(120) NOT NULL,
  PRIMARY KEY (clues)
) ENGINE = InnoDB COMMENT = 'Catálogo de unidades (catalogos.js)';

CREATE TABLE fallas (
  fallaId VARCHAR(30) NOT NULL,
  falla VARCHAR(80) NOT NULL,
  fallaCorta VARCHAR(40) NOT NULL,
  prioridad ENUM('ALTA','MEDIA','BAJA') NOT NULL,
  PRIMARY KEY (fallaId)
) ENGINE = InnoDB COMMENT = 'Catálogo de fallas con prioridad (catalogos.js)';

CREATE TABLE equipos (
  id VARCHAR(20) NOT NULL COMMENT 'Id del documento',
  codigoInterno VARCHAR(30) NOT NULL,
  codigoQr VARCHAR(30) NOT NULL,
  tipoEquipo VARCHAR(60) NOT NULL,
  marca VARCHAR(60) NOT NULL,
  modelo VARCHAR(80) NOT NULL,
  numeroSerie VARCHAR(80) NOT NULL,
  estado ENUM('DISPONIBLE','EN USO','MANTENIMIENTO','RESGUARDO','BAJA') NOT NULL,
  activo TINYINT(1) NOT NULL DEFAULT 1,
  procesador VARCHAR(100) NULL COMMENT 'mapa especificaciones',
  ramGb SMALLINT NULL COMMENT 'mapa especificaciones',
  almacenamientoGb SMALLINT NULL COMMENT 'mapa especificaciones',
  tipoAlmacenamiento VARCHAR(20) NULL COMMENT 'mapa especificaciones',
  sistemaOperativo VARCHAR(60) NULL COMMENT 'mapa especificaciones',
  clues CHAR(11) NOT NULL COMMENT 'mapa ubicacionRef',
  area VARCHAR(80) NULL COMMENT 'mapa ubicacionRef (opcional)',
  fechaAdquisicion DATE NULL,
  fechaAlta DATETIME NOT NULL,
  fechaFinGarantia DATE NULL,
  observaciones TEXT NULL,
  motivoBaja VARCHAR(255) NULL,
  fechaBaja DATETIME NULL,
  PRIMARY KEY (id),
  UNIQUE INDEX uq_equipos_codigo (codigoInterno),
  INDEX idx_equipos_serie (numeroSerie),
  CONSTRAINT fk_equipos_centros FOREIGN KEY (clues) REFERENCES centros_salud (clues)
) ENGINE = InnoDB COMMENT = 'Colección central del inventario';

CREATE TABLE reportes_fallas (
  id VARCHAR(20) NOT NULL,
  equipoId VARCHAR(20) NOT NULL,
  fallaId VARCHAR(30) NOT NULL,
  clues CHAR(11) NOT NULL,
  departamento VARCHAR(80) NULL,
  prioridad ENUM('ALTA','MEDIA','BAJA') NOT NULL,
  comentarios TEXT NULL,
  estado ENUM('PENDIENTE','ATENDIDO','CERRADO') NOT NULL DEFAULT 'PENDIENTE',
  metodo VARCHAR(20) NOT NULL,
  fecha DATETIME NOT NULL,
  reportadoPor VARCHAR(128) NOT NULL,
  mantenimientoId VARCHAR(20) NULL,
  fechaAtencion DATETIME NULL,
  atendidoPor VARCHAR(128) NULL,
  motivoCierre VARCHAR(255) NULL,
  PRIMARY KEY (id),
  INDEX idx_reportes_estado (estado, prioridad),
  CONSTRAINT fk_reportes_equipos FOREIGN KEY (equipoId) REFERENCES equipos (id),
  CONSTRAINT fk_reportes_fallas FOREIGN KEY (fallaId) REFERENCES fallas (fallaId),
  CONSTRAINT fk_reportes_centros FOREIGN KEY (clues) REFERENCES centros_salud (clues),
  CONSTRAINT fk_reportes_usuario FOREIGN KEY (reportadoPor) REFERENCES usuarios (uid)
) ENGINE = InnoDB COMMENT = 'Reportes de falla (nunca se borran)';

CREATE TABLE mantenimientos (
  id VARCHAR(20) NOT NULL,
  equipoId VARCHAR(20) NOT NULL COMMENT 'se relaciona por codigoInterno',
  tipoServicio ENUM('Preventivo','Correctivo') NOT NULL,
  tecnico VARCHAR(120) NOT NULL,
  fechaServicio DATETIME NOT NULL,
  descripcion TEXT NOT NULL,
  reporteId VARCHAR(20) NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_mant_equipos FOREIGN KEY (equipoId) REFERENCES equipos (id),
  CONSTRAINT fk_mant_reportes FOREIGN KEY (reporteId) REFERENCES reportes_fallas (id)
) ENGINE = InnoDB COMMENT = 'Servicios preventivos y correctivos';

CREATE TABLE historial_movimientos (
  id VARCHAR(20) NOT NULL,
  equipoId VARCHAR(20) NOT NULL COMMENT 'se relaciona por codigoInterno',
  tipo ENUM('ALTA','CAMBIO') NOT NULL,
  detalle VARCHAR(500) NOT NULL,
  usuario VARCHAR(128) NOT NULL,
  fecha DATETIME NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_mov_equipos FOREIGN KEY (equipoId) REFERENCES equipos (id),
  CONSTRAINT fk_mov_usuarios FOREIGN KEY (usuario) REFERENCES usuarios (uid)
) ENGINE = InnoDB COMMENT = 'Solo agregar';

CREATE TABLE historial_accesos (
  id VARCHAR(20) NOT NULL,
  uid VARCHAR(128) NOT NULL,
  nombre VARCHAR(120) NULL,
  email VARCHAR(150) NOT NULL,
  navegador VARCHAR(80) NULL,
  fecha DATETIME NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_accesos_usuarios FOREIGN KEY (uid) REFERENCES usuarios (uid)
) ENGINE = InnoDB COMMENT = 'Solo agregar';

CREATE TABLE actividad_usuarios (
  id VARCHAR(20) NOT NULL,
  uid VARCHAR(128) NOT NULL,
  email VARCHAR(150) NOT NULL,
  nombre VARCHAR(120) NULL,
  tipo ENUM('INICIO_SESION','VISITA','ALTA','EDICION','BAJA','MANTENIMIENTO','REPORTE_FALLA','CIERRE_REPORTE','CIERRE_SESION','INACTIVIDAD') NOT NULL,
  detalle VARCHAR(500) NULL,
  pagina VARCHAR(60) NULL,
  dispositivo VARCHAR(40) NULL,
  fecha DATETIME NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_actividad_usuarios FOREIGN KEY (uid) REFERENCES usuarios (uid)
) ENGINE = InnoDB COMMENT = 'Bitácora de cuentas (solo agregar)';
