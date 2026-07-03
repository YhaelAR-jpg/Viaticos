-- ============================================
-- SISTEMA DE VIÁTICOS - UPFIM
-- Script de base de datos completo
-- ============================================

CREATE DATABASE IF NOT EXISTS viaticos_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE viaticos_db;

-- ============================================
-- TABLA: roles
-- ============================================
CREATE TABLE IF NOT EXISTS roles (
  id     TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(50)      NOT NULL COMMENT 'Nombre del rol',
  PRIMARY KEY (id),
  UNIQUE KEY uq_nombre (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Roles del sistema de viáticos';

-- Insertar los 5 roles
INSERT IGNORE INTO roles (nombre) VALUES
  ('Empleado'),
  ('Jefe Inmediato'),
  ('Fiscalización'),
  ('Contador'),
  ('Rector');

-- ============================================
-- TABLA: usuarios
-- ============================================
CREATE TABLE IF NOT EXISTS usuarios (
  id               INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  nombre           VARCHAR(150)     NOT NULL COMMENT 'Nombre completo',
  email            VARCHAR(150)     NOT NULL COMMENT 'Correo electrónico (usado para login)',
  password_hash    VARCHAR(255)     NOT NULL COMMENT 'Contraseña hasheada con password_hash()',
  departamento     VARCHAR(150)         NULL COMMENT 'Departamento al que pertenece',
  id_rol           TINYINT UNSIGNED NOT NULL COMMENT 'Rol del usuario',
  activo           TINYINT(1)       NOT NULL DEFAULT 1 COMMENT '1 = activo, 0 = inactivo',
  fecha_registro   DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,

  PRIMARY KEY (id),
  UNIQUE KEY uq_email (email),
  INDEX idx_rol (id_rol),
  CONSTRAINT fk_usuarios_rol FOREIGN KEY (id_rol) REFERENCES roles (id) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Usuarios del sistema de viáticos';

-- Usuarios de ejemplo (contraseña: "viaticos2024" — cámbiala en producción)
INSERT IGNORE INTO usuarios (nombre, email, password_hash, departamento, id_rol) VALUES
  ('Juan Pérez García',      'empleado@upfim.edu.mx',      '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Ingeniería',    1),
  ('María López Hernández',  'jefe@upfim.edu.mx',          '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Ingeniería',    2),
  ('Carlos Ramírez Cruz',    'fiscalizacion@upfim.edu.mx', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Administración',3),
  ('Ana González Torres',    'contador@upfim.edu.mx',      '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Contabilidad',  4),
  ('Dr. Roberto Salinas',    'rector@upfim.edu.mx',        '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Rectoría',      5);

-- ============================================
-- TABLA: solicitudes_viaticos
-- ============================================
CREATE TABLE IF NOT EXISTS solicitudes_viaticos (
  id               INT UNSIGNED    NOT NULL AUTO_INCREMENT,
  id_usuario       INT UNSIGNED        NULL COMMENT 'Usuario que creó la solicitud',
  nombre           VARCHAR(150)    NOT NULL,
  departamento     VARCHAR(150)    NOT NULL,
  motivo           VARCHAR(500)    NOT NULL,
  monto            DECIMAL(10, 2)  NOT NULL,
  fecha_inicio     DATE            NOT NULL,
  fecha_fin        DATE            NOT NULL,
  fecha_registro   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  estatus          ENUM(
                     'pendiente',
                     'aprobado_jefe',
                     'aprobado_fiscalizacion',
                     'aprobado_contador',
                     'aprobado_rector',
                     'rechazado'
                   ) NOT NULL DEFAULT 'pendiente',

  PRIMARY KEY (id),
  INDEX idx_usuario (id_usuario),
  INDEX idx_estatus (estatus),
  INDEX idx_fecha_registro (fecha_registro),
  CONSTRAINT fk_solicitudes_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuarios (id)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Solicitudes de viáticos UPFIM';

-- Datos de ejemplo
INSERT INTO solicitudes_viaticos (id_usuario, nombre, departamento, motivo, monto, fecha_inicio, fecha_fin, estatus) VALUES
  (1, 'Juan Pérez García',   'Ingeniería',    'Asistencia a congreso de tecnología en CDMX', 3500.00, '2026-04-15', '2026-04-17', 'pendiente'),
  (1, 'Juan Pérez García',   'Ingeniería',    'Curso de actualización en Querétaro',          4800.00, '2026-05-05', '2026-05-07', 'aprobado_jefe'),
  (3, 'Carlos Ramírez Cruz', 'Administración','Reunión de presupuesto anual en CDMX',         2200.00, '2026-04-20', '2026-04-21', 'aprobado_fiscalizacion');

-- ============================================
-- VISTA: solicitudes con info de usuario y rol
-- ============================================
CREATE OR REPLACE VIEW v_solicitudes AS
  SELECT
    s.id,
    s.nombre,
    s.departamento,
    s.motivo,
    s.monto,
    s.fecha_inicio,
    s.fecha_fin,
    s.estatus,
    s.fecha_registro,
    u.email        AS email_usuario,
    r.nombre       AS rol_usuario
  FROM solicitudes_viaticos s
  LEFT JOIN usuarios u ON s.id_usuario = u.id
  LEFT JOIN roles    r ON u.id_rol     = r.id
  ORDER BY s.fecha_registro DESC;

-- ============================================
-- Verificación final
-- ============================================
SELECT '✅ Base de datos creada correctamente' AS mensaje;

SELECT r.nombre AS Rol, u.nombre AS Usuario, u.email, u.departamento
FROM usuarios u
JOIN roles r ON u.id_rol = r.id;
