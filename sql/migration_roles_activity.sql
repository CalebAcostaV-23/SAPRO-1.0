-- ==============================================================
-- MIGRACIÓN: Sistema de roles, actividad y trazabilidad de docs
-- Ejecutar en pgAdmin sobre la base de datos script_sapro
-- ==============================================================

-- 1. Agrega columna de rol a la tabla Usuario
ALTER TABLE Usuario
  ADD COLUMN IF NOT EXISTS Usu_Rol VARCHAR(20) DEFAULT 'colaborador';

-- 2. Marca al primer usuario registrado como administrador
--    (ajusta el WHERE si quieres asignar otro usuario como admin)
UPDATE Usuario
SET Usu_Rol = 'admin'
WHERE Usu_ID_Usuario = (SELECT MIN(Usu_ID_Usuario) FROM Usuario);

-- 3. Tabla de registro de actividad del sistema
CREATE TABLE IF NOT EXISTS Log_Actividad (
  Lact_ID       SERIAL PRIMARY KEY,
  Lact_Usuario  VARCHAR(100) NOT NULL,
  Lact_Accion   TEXT NOT NULL,
  Lact_Objetivo TEXT,
  Lact_Tipo     VARCHAR(20) DEFAULT 'info',
  Lact_Fecha    TIMESTAMPTZ DEFAULT NOW()
);

-- 4. Tabla de trazabilidad de acceso a documentos PDF
CREATE TABLE IF NOT EXISTS Log_Acceso_Documento (
  Lad_ID      SERIAL PRIMARY KEY,
  Lad_Archivo  VARCHAR(200) NOT NULL,
  Lad_Usuario  VARCHAR(100) NOT NULL,
  Lad_Fecha    TIMESTAMPTZ DEFAULT NOW()
);

-- Verificar resultado
SELECT 'Migración completada. Columna Usu_Rol:' AS mensaje;
SELECT Usu_ID_Usuario, Usu_Nombre, Usu_Apellido, Usu_Rol FROM Usuario ORDER BY Usu_ID_Usuario;
