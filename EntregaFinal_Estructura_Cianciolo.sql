-- Crear base de datos
DROP DATABASE IF EXISTS ux_management_final;
CREATE DATABASE ux_management_final;
USE ux_management_final;

-- TABLAS DIMENSIONALES
-- Tabla 1: Agente
CREATE TABLE Agente (
    id_agente INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    id_equipo INT,
    fecha_ingreso DATE,
    estado VARCHAR(20) DEFAULT 'Activo',
    INDEX idx_equipo (id_equipo),
    INDEX idx_estado (estado)
) COMMENT='Información de agentes de atención';

-- Tabla 2: Equipo
CREATE TABLE Equipo (
    id_equipo INT AUTO_INCREMENT PRIMARY KEY,
    nombre_equipo VARCHAR(50) NOT NULL,
    id_pais INT,
    lider_equipo VARCHAR(100),
    INDEX idx_pais (id_pais)
) COMMENT='Equipos de trabajo por país';

-- Tabla 3: País
CREATE TABLE Pais (
    id_pais INT AUTO_INCREMENT PRIMARY KEY,
    nombre_pais VARCHAR(50) NOT NULL UNIQUE,
    codigo_pais VARCHAR(3) NOT NULL UNIQUE,
    zona_horaria VARCHAR(50)
) COMMENT='Países';

-- Tabla 4: Cliente
CREATE TABLE Cliente (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombre_cliente VARCHAR(100) NOT NULL,
    email_cliente VARCHAR(100),
    telefono VARCHAR(20),
    id_pais INT,
    fecha_registro DATE,
    INDEX idx_pais (id_pais)
) COMMENT='Tickets clientes';

-- Tabla 5: Categoría de Ticket
CREATE TABLE Categoria_Ticket (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nombre_categoria VARCHAR(100) NOT NULL,
    descripcion TEXT,
    sla_horas INT DEFAULT 24
) COMMENT='Tipos de consultas/tipificacion';

-- Tabla 6: Canal de Atención
CREATE TABLE Canal_Atencion (
    id_canal INT AUTO_INCREMENT PRIMARY KEY,
    nombre_canal VARCHAR(50) NOT NULL UNIQUE,
    activo BOOLEAN DEFAULT TRUE
) COMMENT='Canales de comunicacion';

-- Tabla 7: Estado de Ticket
CREATE TABLE Estado_Ticket (
    id_estado INT AUTO_INCREMENT PRIMARY KEY,
    nombre_estado VARCHAR(50) NOT NULL UNIQUE,
    orden_proceso INT
) COMMENT='Estados de los ticket';

-- Tabla 8: Turno
CREATE TABLE Turno (
    id_turno INT AUTO_INCREMENT PRIMARY KEY,
    nombre_turno VARCHAR(20) NOT NULL,
    hora_inicio TIME,
    hora_fin TIME
) COMMENT= 'Turnos de los agentes' ;

-- Tabla 9: Prioridad
CREATE TABLE Prioridad (
    id_prioridad INT AUTO_INCREMENT PRIMARY KEY,
    nivel_prioridad VARCHAR(20) NOT NULL UNIQUE,
    tiempo_respuesta_max INT COMMENT='Tiempo máximo en horas'
) COMMENT='Priorizacion de tickets';

-- TABLAS TRANSACCIONALES
-- Tabla 10: Ticket (principal)
CREATE TABLE Ticket (
    id_ticket INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_agente INT,
    id_categoria INT NOT NULL,
    id_canal INT NOT NULL,
    id_estado INT NOT NULL,
    id_prioridad INT NOT NULL,
    fecha_creacion DATETIME DEFAULT CURRENT_TIMESTAMP,
    fecha_asignacion DATETIME,
    fecha_resolucion DATETIME,
    tiempo_resolucion_horas DECIMAL(10,2),
    cumple_sla BOOLEAN,
    descripcion TEXT,
    INDEX idx_cliente (id_cliente),
    INDEX idx_agente (id_agente),
    INDEX idx_categoria (id_categoria),
    INDEX idx_estado (id_estado),
    INDEX idx_fecha_creacion (fecha_creacion),
    FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente),
    FOREIGN KEY (id_agente) REFERENCES Agente(id_agente),
    FOREIGN KEY (id_categoria) REFERENCES Categoria_Ticket(id_categoria),
    FOREIGN KEY (id_canal) REFERENCES Canal_Atencion(id_canal),
    FOREIGN KEY (id_estado) REFERENCES Estado_Ticket(id_estado),
    FOREIGN KEY (id_prioridad) REFERENCES Prioridad(id_prioridad)
) COMMENT='Registro de todos los tickets';

-- Tabla 11: Interacción (log)
CREATE TABLE Interaccion (
    id_interaccion INT AUTO_INCREMENT PRIMARY KEY,
    id_ticket INT NOT NULL,
    id_agente INT,
    fecha_interaccion DATETIME DEFAULT CURRENT_TIMESTAMP,
    tipo_interaccion VARCHAR(50),
    comentario TEXT,
    tiempo_invertido_min INT,
    INDEX idx_ticket (id_ticket),
    INDEX idx_agente (id_agente),
    INDEX idx_fecha (fecha_interaccion),
    FOREIGN KEY (id_ticket) REFERENCES Ticket(id_ticket),
    FOREIGN KEY (id_agente) REFERENCES Agente(id_agente)
) COMMENT='Log de interacciones en tickets';

-- TABLAS DE MÉTRICAS

-- Tabla 12: Volumen
CREATE TABLE Volumen (
    id_volumen INT AUTO_INCREMENT PRIMARY KEY,
    id_agente INT NOT NULL,
    fecha_periodo DATE NOT NULL,
    cantidad_tickets INT DEFAULT 0,
    INDEX idx_agente (id_agente),
    INDEX idx_fecha (fecha_periodo),
    FOREIGN KEY (id_agente) REFERENCES Agente(id_agente)
) COMMENT= 'Volumen de tickets por agente y  período';

-- Tabla 13: Cumplimiento SLA
CREATE TABLE Cumplimiento_SLA (
    id_SLA INT AUTO_INCREMENT PRIMARY KEY,
    id_volumen INT NOT NULL,
    cumple_SLA INT DEFAULT 0,
    no_cumple_SLA INT DEFAULT 0,
    FOREIGN KEY (id_volumen) REFERENCES Volumen(id_volumen)
) COMMENT= 'Cumplimiento de SLA por volumen';

-- Tabla 14: Favorabilidad
CREATE TABLE Favorabilidad (
    id_favorabilidad INT AUTO_INCREMENT PRIMARY KEY,
    id_volumen INT NOT NULL,
    nivel_favorabilidad VARCHAR(50),
    puntaje_numerico DECIMAL(3,2),
    FOREIGN KEY (id_volumen) REFERENCES Volumen(id_volumen)
) COMMENT='Nivel de satisfacción por volumen';

-- TABLA DE HECHOS

-- Tabla 15: Hechos Métricas Diarias
CREATE TABLE Hechos_Metricas_Diarias (
    id_metrica INT AUTO_INCREMENT PRIMARY KEY,
    fecha DATE NOT NULL,
    id_agente INT NOT NULL,
    id_pais INT NOT NULL,
    id_equipo INT NOT NULL,
    total_tickets INT DEFAULT 0,
    tickets_resueltos INT DEFAULT 0,
    tickets_sla_cumplido INT DEFAULT 0,
    tiempo_promedio_resolucion DECIMAL(10,2),
    favorabilidad_promedio DECIMAL(3,2),
    INDEX idx_fecha (fecha),
    INDEX idx_agente (id_agente),
    INDEX idx_pais (id_pais),
    INDEX idx_equipo (id_equipo),
    FOREIGN KEY (id_agente) REFERENCES Agente(id_agente),
    FOREIGN KEY (id_pais) REFERENCES Pais(id_pais),
    FOREIGN KEY (id_equipo) REFERENCES Equipo(id_equipo)
) COMMENT='Tabla Consolidado diario de métricas por agente';

-- TABLA DE AUDITORÍA

-- Tabla 16: Registro de Volumen
CREATE TABLE Auditoria_Volumen (
    id_auditoria INT AUTO_INCREMENT PRIMARY KEY,
    id_volumen INT,
    accion VARCHAR(10),
    id_agente_anterior INT,
    cantidad_tickets_anterior INT,
    id_agente_nuevo INT,
    cantidad_tickets_nuevo INT,
    usuario VARCHAR(100),
    fecha_auditoria TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) COMMENT='Registro de cambios en volúmenes';


-- KEYS PENDIENTES

ALTER TABLE Agente 
ADD CONSTRAINT fk_agente_equipo 
FOREIGN KEY (id_equipo) REFERENCES Equipo(id_equipo);

ALTER TABLE Equipo 
ADD CONSTRAINT fk_equipo_pais 
FOREIGN KEY (id_pais) REFERENCES Pais(id_pais);

ALTER TABLE Cliente 
ADD CONSTRAINT fk_cliente_pais 
FOREIGN KEY (id_pais) REFERENCES Pais(id_pais);

-- Verificación de tablas creadas
SELECT 'Base de datos creada exitosamente' AS mensaje;
SHOW TABLES;
