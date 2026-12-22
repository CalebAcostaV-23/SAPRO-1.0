-- ============================================================
--  SAPRO 0.9.5 — Script de instalación limpia
--  Sistema de Administración de Proyectos
--  PostgreSQL 14+
--
--  INSTRUCCIONES:
--    1. Crear la base de datos (descomentar las líneas de abajo
--       o crearla manualmente en pgAdmin antes de ejecutar).
--    2. Ejecutar este archivo completo en la base de datos.
--    3. Configurar el archivo server/.env con los datos de conexión.
--    4. El usuario administrador inicial es:
--         Usuario: admin
--         Contraseña: Admin2025!
--       Cámbiala desde la interfaz después del primer acceso.
--
--  CONTENIDO:
--    - Creación de las 31 tablas del sistema
--    - Datos de catálogos necesarios para operar la interfaz
--    - Usuario administrador inicial
--    - SIN datos de prueba (clientes, proyectos, gastos, etc.)
-- ============================================================

-- Descomentar para crear la base de datos desde cero:
-- CREATE DATABASE script_sapro;
-- \c script_sapro

-- ============================================================
-- SECCIÓN 1: CATÁLOGOS GEOGRÁFICOS
-- ============================================================

CREATE TABLE IF NOT EXISTS Pais (
    Pai_ID_Pais SERIAL PRIMARY KEY,
    Pai_Nombre  VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS Estado (
    Edo_ID_Estado SERIAL PRIMARY KEY,
    Edo_Nombre    VARCHAR(100) NOT NULL,
    Pai_ID_Pais   INT NOT NULL,
    FOREIGN KEY (Pai_ID_Pais) REFERENCES Pais(Pai_ID_Pais)
);

CREATE TABLE IF NOT EXISTS Municipio (
    Mun_ID_Municipio SERIAL PRIMARY KEY,
    Mun_Nombre       VARCHAR(100) NOT NULL,
    Edo_ID_Estado    INT NOT NULL,
    FOREIGN KEY (Edo_ID_Estado) REFERENCES Estado(Edo_ID_Estado)
);

CREATE TABLE IF NOT EXISTS Ciudad (
    Cdi_ID_Ciudad    SERIAL PRIMARY KEY,
    Cdi_Nombre       VARCHAR(100) NOT NULL,
    Mun_ID_Municipio INT NOT NULL,
    FOREIGN KEY (Mun_ID_Municipio) REFERENCES Municipio(Mun_ID_Municipio)
);

CREATE TABLE IF NOT EXISTS Direccion (
    Dir_ID_Direccion SERIAL PRIMARY KEY,
    Dir_Calle        VARCHAR(150) NOT NULL,
    Dir_Numero       VARCHAR(10)  NOT NULL,
    Dir_Colonia      VARCHAR(100) NOT NULL,
    Cdi_ID_Ciudad    INT NOT NULL,
    FOREIGN KEY (Cdi_ID_Ciudad) REFERENCES Ciudad(Cdi_ID_Ciudad)
);

-- ============================================================
-- SECCIÓN 2: CATÁLOGOS GENERALES DEL SISTEMA
-- ============================================================

CREATE TABLE IF NOT EXISTS Proveedor (
    Prv_ID_Proveedor       SERIAL PRIMARY KEY,
    Prv_Nombre_Proveedor   VARCHAR(255) NOT NULL
);

CREATE TABLE IF NOT EXISTS Estado_Proyecto (
    Epr_ID_Estatus_Proyecto SERIAL PRIMARY KEY,
    Epr_Nombre_Estatus      VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS Puesto_Proyecto (
    Ppr_ID_Puesto_Proyecto SERIAL PRIMARY KEY,
    Ppr_Nombre_Puesto      VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS Estatus_Gasto (
    Egs_ID_Estatus_Gasto SERIAL PRIMARY KEY,
    Egs_Nombre           VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS Forma_Gasto (
    Fgs_ID_Forma_Gasto SERIAL PRIMARY KEY,
    Fgs_Nombre         VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS Concepto_Gasto (
    Cgs_ID_Concepto_Gasto SERIAL PRIMARY KEY,
    Cgs_Nombre            VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS Tipo_Documento (
    Tdd_ID_Tipo_Documento SERIAL PRIMARY KEY,
    Tdd_Nombre_Tipo       VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS Estatus_Ingreso (
    Ein_ID_Estatus_Ingreso SERIAL PRIMARY KEY,
    Ein_Nombre             VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS Forma_Ingreso (
    Fin_ID_Forma_Ingreso SERIAL PRIMARY KEY,
    Fin_Nombre           VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS Concepto_Ingreso (
    Cin_ID_Concepto_Ingreso SERIAL PRIMARY KEY,
    Cin_Nombre              VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS Tipo_Cliente (
    Tpc_ID_Tipo_Cliente SERIAL PRIMARY KEY,
    Tpc_Nombre          VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS Estatus_Suscripcion (
    Ess_ID_Estatus_Suscripcion SERIAL PRIMARY KEY,
    Ess_Nombre                 VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS Tipo_Suscripcion (
    Tsu_ID_Tipo_Suscripcion SERIAL        PRIMARY KEY,
    Tsu_Nombre              VARCHAR(100)  NOT NULL UNIQUE,
    Tsu_Duracion_Dias       INT           NOT NULL,
    Tsu_Precio              DECIMAL(10,2) NOT NULL
);

-- ============================================================
-- SECCIÓN 3: TABLAS PRINCIPALES
-- ============================================================

CREATE TABLE IF NOT EXISTS Usuario (
    Usu_ID_Usuario       SERIAL PRIMARY KEY,
    Usu_Nombre           VARCHAR(100) NOT NULL,
    Usu_Apellido         VARCHAR(100) NOT NULL,
    Usu_Puesto_Principal VARCHAR(100) NOT NULL,
    Usu_Telefono         VARCHAR(20)  NOT NULL,
    Usu_Correo           VARCHAR(100) NOT NULL,
    Usu_Rol              VARCHAR(20)  NOT NULL DEFAULT 'colaborador'
);

CREATE TABLE IF NOT EXISTS Clientes (
    Cli_ID_Cliente       SERIAL PRIMARY KEY,
    Cli_Nombre           VARCHAR(150) NOT NULL,
    Tpc_ID_Tipo_Cliente  INT,
    Cli_Tipo             VARCHAR(50)  NOT NULL,
    Cli_RFC              VARCHAR(13),
    Cli_Telefono         VARCHAR(20)  NOT NULL,
    Cli_Correo           VARCHAR(100) NOT NULL,
    Cli_Contacto_Nombre  VARCHAR(150),
    Cli_Contacto_Puesto  VARCHAR(100),
    Dir_ID_Direccion     INT,
    Cli_Fecha_Registro   DATE    DEFAULT CURRENT_DATE,
    Cli_Estatus          BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (Dir_ID_Direccion)    REFERENCES Direccion(Dir_ID_Direccion),
    FOREIGN KEY (Tpc_ID_Tipo_Cliente) REFERENCES Tipo_Cliente(Tpc_ID_Tipo_Cliente)
);

CREATE INDEX IF NOT EXISTS idx_cliente_nombre  ON Clientes (Cli_Nombre);
CREATE INDEX IF NOT EXISTS idx_cliente_rfc     ON Clientes (Cli_RFC);
CREATE INDEX IF NOT EXISTS idx_cliente_correo  ON Clientes (Cli_Correo);
CREATE INDEX IF NOT EXISTS idx_cliente_estatus ON Clientes (Cli_Estatus);

CREATE TABLE IF NOT EXISTS Proyecto (
    Pro_ID_Proyecto         SERIAL PRIMARY KEY,
    Pro_Nombre              VARCHAR(100)   NOT NULL,
    Pro_Descripcion         TEXT,
    Cli_ID_Cliente          INT,
    Usu_ID_Usuario          INT,
    Dir_ID_Direccion        INT,
    Gas_ID_Gasto            INT,
    Ing_ID_Ingreso          INT,
    Pro_Fecha_Inicio        DATE           NOT NULL,
    Pro_Fecha_Finalizacion  DATE,
    Pro_Costo_Proyecto      DECIMAL(10,2),
    Epr_ID_Estatus_Proyecto INT,
    FOREIGN KEY (Cli_ID_Cliente)          REFERENCES Clientes(Cli_ID_Cliente),
    FOREIGN KEY (Usu_ID_Usuario)          REFERENCES Usuario(Usu_ID_Usuario),
    FOREIGN KEY (Dir_ID_Direccion)        REFERENCES Direccion(Dir_ID_Direccion),
    FOREIGN KEY (Epr_ID_Estatus_Proyecto) REFERENCES Estado_Proyecto(Epr_ID_Estatus_Proyecto)
);

CREATE TABLE IF NOT EXISTS Gasto (
    Gas_ID_Gasto          SERIAL PRIMARY KEY,
    Cgs_ID_Concepto_Gasto INT           NOT NULL,
    Gas_Monto             DECIMAL(10,2) NOT NULL,
    Gas_Fecha_Gasto       DATE          NOT NULL,
    Fgs_ID_Forma_Gasto    INT           NOT NULL,
    Gas_Comprobante_Gasto TEXT,
    Gas_Es_Proveedor      BOOLEAN       NOT NULL,
    Prv_ID_Proveedor      INT,
    Usu_ID_Usuario        INT           NOT NULL,
    Pro_ID_Proyecto       INT           NOT NULL,
    Egs_ID_Estatus_Gasto  INT           NOT NULL,
    FOREIGN KEY (Cgs_ID_Concepto_Gasto) REFERENCES Concepto_Gasto(Cgs_ID_Concepto_Gasto),
    FOREIGN KEY (Fgs_ID_Forma_Gasto)    REFERENCES Forma_Gasto(Fgs_ID_Forma_Gasto),
    FOREIGN KEY (Prv_ID_Proveedor)      REFERENCES Proveedor(Prv_ID_Proveedor),
    FOREIGN KEY (Usu_ID_Usuario)        REFERENCES Usuario(Usu_ID_Usuario),
    FOREIGN KEY (Pro_ID_Proyecto)       REFERENCES Proyecto(Pro_ID_Proyecto),
    FOREIGN KEY (Egs_ID_Estatus_Gasto)  REFERENCES Estatus_Gasto(Egs_ID_Estatus_Gasto)
);

CREATE TABLE IF NOT EXISTS Ingresos (
    Ing_ID_Ingreso          SERIAL PRIMARY KEY,
    Cin_ID_Concepto_Ingreso INT           NOT NULL,
    Ing_Monto               DECIMAL(10,2) NOT NULL,
    Ing_Fecha_Ingreso       DATE          NOT NULL,
    Fin_ID_Forma_Ingreso    INT           NOT NULL,
    Ing_Comprobante_Pago    TEXT,
    Pro_ID_Proyecto         INT           NOT NULL,
    Ein_ID_Estatus_Ingreso  INT           NOT NULL,
    FOREIGN KEY (Cin_ID_Concepto_Ingreso) REFERENCES Concepto_Ingreso(Cin_ID_Concepto_Ingreso),
    FOREIGN KEY (Fin_ID_Forma_Ingreso)    REFERENCES Forma_Ingreso(Fin_ID_Forma_Ingreso),
    FOREIGN KEY (Pro_ID_Proyecto)         REFERENCES Proyecto(Pro_ID_Proyecto),
    FOREIGN KEY (Ein_ID_Estatus_Ingreso)  REFERENCES Estatus_Ingreso(Ein_ID_Estatus_Ingreso)
);

CREATE TABLE IF NOT EXISTS Documento (
    Doc_ID_Documento      SERIAL PRIMARY KEY,
    Doc_Nombre            VARCHAR(100) NOT NULL,
    Doc_Descripcion       TEXT,
    Doc_Archivo           TEXT         NOT NULL,
    Pro_ID_Proyecto       INT          NOT NULL,
    Tdd_ID_Tipo_Documento INT          NOT NULL,
    FOREIGN KEY (Pro_ID_Proyecto)       REFERENCES Proyecto(Pro_ID_Proyecto),
    FOREIGN KEY (Tdd_ID_Tipo_Documento) REFERENCES Tipo_Documento(Tdd_ID_Tipo_Documento)
);

CREATE TABLE IF NOT EXISTS Comprobante (
    Com_ID_Comprobante    SERIAL PRIMARY KEY,
    Com_Nombre            VARCHAR(100) NOT NULL,
    Com_Descripcion       TEXT,
    Com_Archivo           TEXT         NOT NULL,
    Tdd_ID_Tipo_Documento INT          NOT NULL,
    FOREIGN KEY (Tdd_ID_Tipo_Documento) REFERENCES Tipo_Documento(Tdd_ID_Tipo_Documento)
);

CREATE TABLE IF NOT EXISTS Proyecto_Usuario (
    Usu_ID_Usuario         INT NOT NULL,
    Pro_ID_Proyecto        INT NOT NULL,
    Ppr_ID_Puesto_Proyecto INT NOT NULL,
    PRIMARY KEY (Usu_ID_Usuario, Pro_ID_Proyecto),
    FOREIGN KEY (Usu_ID_Usuario)         REFERENCES Usuario(Usu_ID_Usuario),
    FOREIGN KEY (Pro_ID_Proyecto)        REFERENCES Proyecto(Pro_ID_Proyecto),
    FOREIGN KEY (Ppr_ID_Puesto_Proyecto) REFERENCES Puesto_Proyecto(Ppr_ID_Puesto_Proyecto)
);

CREATE TABLE IF NOT EXISTS Login (
    Log_ID         SERIAL PRIMARY KEY,
    Log_Contraseña VARCHAR(100) NOT NULL,
    Usu_ID_Usuario INT          NOT NULL,
    Log_Activo     BOOLEAN      NOT NULL DEFAULT TRUE,
    FOREIGN KEY (Usu_ID_Usuario) REFERENCES Usuario(Usu_ID_Usuario)
);

-- ============================================================
-- SECCIÓN 4: MÓDULO DE SUSCRIPCIONES
-- ============================================================

CREATE TABLE IF NOT EXISTS Suscripcion (
    Sus_ID_Suscripcion         SERIAL        PRIMARY KEY,
    Cli_ID_Cliente             INT           NOT NULL,
    Tsu_ID_Tipo_Suscripcion    INT           NOT NULL,
    Sus_Fecha_Suscripcion      DATE          NOT NULL DEFAULT CURRENT_DATE,
    Sus_Monto_Pagado           DECIMAL(10,2) NOT NULL,
    Ess_ID_Estatus_Suscripcion INT           NOT NULL,
    CONSTRAINT fk_sus_cliente  FOREIGN KEY (Cli_ID_Cliente)          REFERENCES Clientes(Cli_ID_Cliente),
    CONSTRAINT fk_sus_tipo     FOREIGN KEY (Tsu_ID_Tipo_Suscripcion) REFERENCES Tipo_Suscripcion(Tsu_ID_Tipo_Suscripcion),
    CONSTRAINT fk_sus_estatus  FOREIGN KEY (Ess_ID_Estatus_Suscripcion) REFERENCES Estatus_Suscripcion(Ess_ID_Estatus_Suscripcion)
);

CREATE INDEX IF NOT EXISTS idx_sus_cliente ON Suscripcion(Cli_ID_Cliente);
CREATE INDEX IF NOT EXISTS idx_sus_fecha   ON Suscripcion(Sus_Fecha_Suscripcion);

CREATE TABLE IF NOT EXISTS Correo_Suscripcion (
    Csu_ID_Correo          SERIAL       PRIMARY KEY,
    Sus_ID_Suscripcion     INT          NOT NULL,
    Csu_Correo             VARCHAR(255) NOT NULL,
    Csu_Nombre_Contacto    VARCHAR(150),
    Csu_Es_Principal       BOOLEAN      NOT NULL DEFAULT FALSE,
    Csu_Fecha_Registro     DATE         NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT fk_csu_suscripcion        FOREIGN KEY (Sus_ID_Suscripcion) REFERENCES Suscripcion(Sus_ID_Suscripcion) ON DELETE CASCADE,
    CONSTRAINT uq_csu_correo_por_suscripcion UNIQUE (Sus_ID_Suscripcion, Csu_Correo)
);

CREATE INDEX IF NOT EXISTS idx_csu_suscripcion ON Correo_Suscripcion(Sus_ID_Suscripcion);

-- ============================================================
-- SECCIÓN 5: AUDITORÍA Y TRAZABILIDAD
-- ============================================================

CREATE TABLE IF NOT EXISTS Log_Actividad (
    Lact_ID       SERIAL PRIMARY KEY,
    Lact_Usuario  VARCHAR(100) NOT NULL,
    Lact_Accion   TEXT         NOT NULL,
    Lact_Objetivo TEXT,
    Lact_Tipo     VARCHAR(20)  DEFAULT 'info',
    Lact_Fecha    TIMESTAMPTZ  DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS Log_Acceso_Documento (
    Lad_ID      SERIAL PRIMARY KEY,
    Lad_Archivo VARCHAR(200) NOT NULL,
    Lad_Usuario VARCHAR(100) NOT NULL,
    Lad_Fecha   TIMESTAMPTZ  DEFAULT NOW()
);

-- ============================================================
-- SECCIÓN 6: DATOS BASE DE CATÁLOGOS
-- (Necesarios para que los formularios de la interfaz funcionen)
-- ============================================================

-- País de referencia
INSERT INTO Pais (Pai_Nombre) VALUES ('México')
ON CONFLICT DO NOTHING;

-- 32 estados de México
INSERT INTO Estado (Edo_Nombre, Pai_ID_Pais) VALUES
    ('Aguascalientes',       1),
    ('Baja California',      1),
    ('Baja California Sur',  1),
    ('Campeche',             1),
    ('Chiapas',              1),
    ('Chihuahua',            1),
    ('Ciudad de México',     1),
    ('Coahuila',             1),
    ('Colima',               1),
    ('Durango',              1),
    ('Guanajuato',           1),
    ('Guerrero',             1),
    ('Hidalgo',              1),
    ('Jalisco',              1),
    ('México',               1),
    ('Michoacán',            1),
    ('Morelos',              1),
    ('Nayarit',              1),
    ('Nuevo León',           1),
    ('Oaxaca',               1),
    ('Puebla',               1),
    ('Querétaro',            1),
    ('Quintana Roo',         1),
    ('San Luis Potosí',      1),
    ('Sinaloa',              1),
    ('Sonora',               1),
    ('Tabasco',              1),
    ('Tamaulipas',           1),
    ('Tlaxcala',             1),
    ('Veracruz',             1),
    ('Yucatán',              1),
    ('Zacatecas',            1);

-- Estatus de proyecto
INSERT INTO Estado_Proyecto (Epr_Nombre_Estatus) VALUES
    ('Planeación'),
    ('En progreso'),
    ('Pausado'),
    ('Terminado'),
    ('Cancelado');

-- Puestos dentro de un proyecto
INSERT INTO Puesto_Proyecto (Ppr_Nombre_Puesto) VALUES
    ('Gerente de Proyecto'),
    ('Ingeniero de Sistemas'),
    ('Especialista en Ciberseguridad'),
    ('Técnico de Soporte'),
    ('Coordinador de Implementación');

-- Catálogos de gastos
INSERT INTO Estatus_Gasto (Egs_Nombre) VALUES
    ('Pendiente'),
    ('Autorizado'),
    ('Pagado'),
    ('Rechazado'),
    ('Reembolsado');

INSERT INTO Forma_Gasto (Fgs_Nombre) VALUES
    ('Transferencia'),
    ('Tarjeta Corporativa'),
    ('Cheque'),
    ('Efectivo'),
    ('Pago en línea');

INSERT INTO Concepto_Gasto (Cgs_Nombre) VALUES
    ('Hardware - Servidores'),
    ('Software - Licencias'),
    ('Capacitación Técnica'),
    ('Servicios de Nube'),
    ('Mantenimiento Preventivo'),
    ('Comisiones');

-- Catálogos de ingresos
INSERT INTO Estatus_Ingreso (Ein_Nombre) VALUES
    ('Pendiente'),
    ('Confirmado'),
    ('Depositado'),
    ('Rechazado'),
    ('Parcial');

INSERT INTO Forma_Ingreso (Fin_Nombre) VALUES
    ('Transferencia Bancaria'),
    ('Depósito en Cuenta'),
    ('Pago con Tarjeta'),
    ('Cheque Bancario'),
    ('Pago en Línea');

INSERT INTO Concepto_Ingreso (Cin_Nombre) VALUES
    ('Pago Inicial'),
    ('Pago Parcial'),
    ('Pago Final'),
    ('Mantenimiento Mensual'),
    ('Soporte Técnico');

-- Tipos de documento
INSERT INTO Tipo_Documento (Tdd_Nombre_Tipo) VALUES
    ('Contrato de Servicio'),
    ('Factura'),
    ('Cotización'),
    ('Acta de Entrega'),
    ('Certificado de Garantía');

-- Tipos de cliente
INSERT INTO Tipo_Cliente (Tpc_Nombre) VALUES
    ('Institución Pública'),
    ('Institución Educativa'),
    ('Empresa Financiera'),
    ('Empresa Industrial'),
    ('Pyme/Servicios');

-- Estatus de suscripción
INSERT INTO Estatus_Suscripcion (Ess_Nombre) VALUES
    ('Activa'),
    ('Vencida'),
    ('Cancelada'),
    ('En revisión'),
    ('Suspendida')
ON CONFLICT (Ess_Nombre) DO NOTHING;

-- Tipos de suscripción con precio y duración
INSERT INTO Tipo_Suscripcion (Tsu_Nombre, Tsu_Duracion_Dias, Tsu_Precio) VALUES
    ('Mensual',    30,   2500.00),
    ('Trimestral', 90,   6500.00),
    ('Semestral',  180, 11000.00),
    ('Anual',      365, 19500.00),
    ('Bianual',    730, 34000.00)
ON CONFLICT (Tsu_Nombre) DO NOTHING;

-- ============================================================
-- SECCIÓN 7: USUARIO ADMINISTRADOR INICIAL
-- Cambia la contraseña desde la interfaz tras el primer acceso.
-- ============================================================

INSERT INTO Usuario (Usu_Nombre, Usu_Apellido, Usu_Puesto_Principal, Usu_Telefono, Usu_Correo, Usu_Rol)
VALUES ('Administrador', 'SAPRO', 'Administrador del sistema', '0000000000', 'admin@sapro.local', 'admin');

INSERT INTO Login (Log_Contraseña, Usu_ID_Usuario, Log_Activo)
VALUES ('Admin2025!', 1, TRUE);

-- ============================================================
-- FIN DEL SCRIPT
-- El sistema está listo. Accede con:
--   Usuario: Administrador SAPRO  (nombre de usuario en Login)
--   Contraseña: Admin2025!
-- Desde el módulo de Usuarios puedes crear el resto del equipo.
-- ============================================================
