USE ux_management_final;

-- INSERCIÓN DE DATOS - TABLAS MAESTRAS

-- Insertar Países
INSERT INTO Pais (nombre_pais, codigo_pais, zona_horaria) VALUES 
('Argentina', 'ARG', 'America/Argentina/Buenos_Aires'),
('México', 'MEX', 'America/Mexico_City'),
('Chile', 'CHL', 'America/Santiago'),
('Colombia', 'COL', 'America/Bogota'),
('Uruguay', 'URY', 'America/Montevideo');

-- Insertar Equipos
INSERT INTO Equipo (nombre_equipo, id_pais, lider_equipo) VALUES 
('Equipo ARG Alpha', 1, 'María Rodríguez'),
('Equipo ARG Beta', 1, 'Carlos Fernández'),
('Equipo MEX Gamma', 2, 'Ana López'),
('Equipo CHL Delta', 3, 'Pedro Silva'),
('Equipo COL Epsilon', 4, 'Lucía Martínez');

-- Insertar Agentes
INSERT INTO Agente (nombre, email, id_equipo, fecha_ingreso, estado) VALUES 
('Juan Pérez', 'juan.perez@uxsa.com', 1, '2023-01-15', 'Activo'),
('María González', 'maria.gonzalez@uxsa.com', 1, '2023-02-20', 'Activo'),
('Carlos López', 'carlos.lopez@uxsa.com', 2, '2023-03-10', 'Activo'),
('Ana Martínez', 'ana.martinez@uxsa.com', 2, '2023-04-05', 'Activo'),
('Pedro Rodríguez', 'pedro.rodriguez@uxsa.com', 3, '2023-05-12', 'Activo'),
('Lucía Silva', 'lucia.silva@uxsa.com', 3, '2023-06-18', 'Activo'),
('Diego Torres', 'diego.torres@uxsa.com', 4, '2023-07-22', 'Activo'),
('Sofía Herrera', 'sofia.herrera@uxsa.com', 4, '2023-08-30', 'Activo'),
('Roberto Díaz', 'roberto.diaz@uxsa.com', 5, '2023-09-14', 'Activo'),
('Carmen Ruiz', 'carmen.ruiz@uxsa.com', 5, '2023-10-08', 'Activo');

-- Insertar Clientes
INSERT INTO Cliente (nombre_cliente, email_cliente, telefono, id_pais, fecha_registro) VALUES 
('Empresa Tech SA', 'contacto@techsa.com', '+54-11-4444-5555', 1, '2023-01-10'),
('Comercio Digital SRL', 'info@comerciodigital.com', '+54-11-5555-6666', 1, '2023-02-15'),
('Soluciones IT Ltda', 'soporte@solucionesit.com.mx', '+52-55-1234-5678', 2, '2023-03-20'),
('Innovación Chile SpA', 'contacto@innovacioncl.cl', '+56-2-9876-5432', 3, '2023-04-12'),
('Grupo Empresarial CO', 'info@grupoco.com.co', '+57-1-3334-4445', 4, '2023-05-18'),
('Servicios UY SA', 'contacto@serviciosuy.com.uy', '+598-2-5556-6667', 5, '2023-06-22'),
('Retail Express ARG', 'soporte@retailexpress.com.ar', '+54-11-7777-8888', 1, '2023-07-10'),
('Fintech México', 'ayuda@fintechmx.com', '+52-55-8888-9999', 2, '2023-08-05'),
('Logística CHL', 'contacto@logisticachl.cl', '+56-2-1111-2222', 3, '2023-09-15'),
('Cloud Solutions', 'info@cloudsolutions.com', '+57-1-2222-3333', 4, '2023-10-20');

-- Insertar Categorías de Ticket
INSERT INTO Categoria_Ticket (nombre_categoria, descripcion, sla_horas) VALUES 
('Consulta General', 'Consultas generales sobre productos o servicios', 24),
('Problema Técnico', 'Incidencias técnicas que requieren solución', 4),
('Facturación', 'Consultas relacionadas con facturación y pagos', 12),
('Cancelación', 'Solicitudes de cancelación de servicio', 8),
('Actualización de Datos', 'Cambios en información de cuenta', 24),
('Reclamo', 'Quejas o reclamos de clientes', 6),
('Soporte Avanzado', 'Consultas que requieren conocimiento especializado', 8);

-- Insertar Canales de Atención
INSERT INTO Canal_Atencion (nombre_canal, activo) VALUES 
('Chatbot', TRUE),
('Email', TRUE),
('Teléfono', TRUE),
('WhatsApp', TRUE),
('Portal Web', TRUE);

-- Insertar Estados de Ticket
INSERT INTO Estado_Ticket (nombre_estado, orden_proceso) VALUES 
('Nuevo', 1),
('Asignado', 2),
('En Proceso', 3),
('Pendiente Cliente', 4),
('Resuelto', 5),
('Cerrado', 6);

-- Insertar Turnos
INSERT INTO Turno (nombre_turno, hora_inicio, hora_fin) VALUES 
('Mañana', '08:00:00', '14:00:00'),
('Tarde', '14:00:00', '20:00:00'),
('Noche', '20:00:00', '02:00:00');

-- Insertar Prioridades
INSERT INTO Prioridad (nivel_prioridad, tiempo_respuesta_max) VALUES 
('Alta', 2),
('Media', 8),
('Baja', 24);

-- INSERCIÓN DE DATOS TRANSACCIONALES

-- Insertar Tickets (muestra)
INSERT INTO Ticket (id_cliente, id_agente, id_categoria, id_canal, id_estado, id_prioridad, 
                    fecha_creacion, fecha_asignacion, fecha_resolucion, tiempo_resolucion_horas, cumple_sla, descripcion) VALUES 
(1, 1, 1, 1, 6, 2, '2025-11-01 09:00:00', '2025-11-01 09:15:00', '2025-11-01 14:30:00', 5.25, TRUE, 'Consulta sobre funcionalidades del producto'),
(2, 1, 2, 1, 6, 1, '2025-11-01 10:00:00', '2025-11-01 10:05:00', '2025-11-01 12:00:00', 2.00, TRUE, 'Error en módulo de reportes'),
(3, 2, 3, 2, 6, 2, '2025-11-01 11:00:00', '2025-11-01 11:30:00', '2025-11-01 18:00:00', 6.50, TRUE, 'Dudas sobre factura mensual'),
(4, 2, 1, 1, 6, 3, '2025-11-01 13:00:00', '2025-11-01 13:20:00', '2025-11-02 09:00:00', 20.00, TRUE, 'Información de planes disponibles'),
(5, 3, 4, 3, 6, 1, '2025-11-02 08:00:00', '2025-11-02 08:10:00', '2025-11-02 15:00:00', 7.00, TRUE, 'Solicitud de baja de servicio'),
(6, 3, 2, 1, 6, 1, '2025-11-02 09:30:00', '2025-11-02 09:40:00', '2025-11-02 13:00:00', 3.50, TRUE, 'Falla en acceso al sistema'),
(7, 4, 5, 4, 6, 2, '2025-11-02 10:00:00', '2025-11-02 10:15:00', '2025-11-02 17:00:00', 6.75, TRUE, 'Actualización de email de contacto'),
(8, 4, 6, 2, 6, 1, '2025-11-02 14:00:00', '2025-11-02 14:10:00', '2025-11-02 20:00:00', 6.00, TRUE, 'Reclamo por demora en respuesta'),
(1, 5, 1, 1, 6, 2, '2025-11-03 08:30:00', '2025-11-03 08:45:00', '2025-11-03 16:00:00', 7.25, TRUE, 'Consulta sobre integración API'),
(2, 5, 2, 1, 5, 1, '2025-11-03 09:00:00', '2025-11-03 09:05:00', '2025-11-03 11:30:00', 2.50, TRUE, 'Error crítico en producción'),
(3, 6, 3, 2, 6, 2, '2025-11-03 11:00:00', '2025-11-03 11:20:00', '2025-11-03 19:00:00', 7.67, TRUE, 'Solicitud de nota de crédito'),
(4, 6, 7, 3, 6, 1, '2025-11-03 15:00:00', '2025-11-03 15:10:00', '2025-11-03 21:00:00', 6.00, TRUE, 'Configuración avanzada de módulo'),
(5, 7, 1, 1, 6, 3, '2025-11-04 09:00:00', '2025-11-04 09:30:00', '2025-11-05 10:00:00', 24.50, FALSE, 'Información general de servicios'),
(6, 7, 2, 1, 6, 1, '2025-11-04 10:00:00', '2025-11-04 10:08:00', '2025-11-04 13:00:00', 3.00, TRUE, 'Bug en interfaz de usuario'),
(7, 8, 4, 4, 6, 1, '2025-11-04 11:00:00', '2025-11-04 11:15:00', '2025-11-04 18:00:00', 7.00, TRUE, 'Cancelación de servicio adicional'),
(8, 8, 6, 2, 6, 1, '2025-11-04 13:00:00', '2025-11-04 13:12:00', '2025-11-04 19:00:00', 6.00, TRUE, 'Queja por calidad de atención'),
(1, 9, 5, 1, 6, 2, '2025-11-05 08:00:00', '2025-11-05 08:20:00', '2025-11-05 14:00:00', 5.67, TRUE, 'Cambio de razón social'),
(2, 9, 1, 1, 6, 2, '2025-11-05 09:00:00', '2025-11-05 09:15:00', '2025-11-05 16:00:00', 6.75, TRUE, 'Consulta sobre nuevas funcionalidades'),
(3, 10, 2, 3, 6, 1, '2025-11-05 10:00:00', '2025-11-05 10:10:00', '2025-11-05 14:00:00', 4.00, FALSE, 'Incidente en base de datos'),
(4, 10, 3, 2, 6, 2, '2025-11-05 12:00:00', '2025-11-05 12:25:00', '2025-11-05 20:00:00', 7.58, TRUE, 'Consulta sobre facturación anual');

-- Insertar más tickets para volumen
INSERT INTO Ticket (id_cliente, id_agente, id_categoria, id_canal, id_estado, id_prioridad, 
                    fecha_creacion, fecha_asignacion, fecha_resolucion, tiempo_resolucion_horas, cumple_sla) VALUES 
(5, 1, 1, 1, 6, 2, '2025-11-06 09:00:00', '2025-11-06 09:10:00', '2025-11-06 15:00:00', 6.00, TRUE),
(6, 2, 2, 1, 6, 1, '2025-11-06 10:00:00', '2025-11-06 10:05:00', '2025-11-06 13:00:00', 3.00, TRUE),
(7, 3, 3, 2, 6, 2, '2025-11-06 11:00:00', '2025-11-06 11:15:00', '2025-11-06 19:00:00', 7.75, TRUE),
(8, 4, 1, 1, 6, 3, '2025-11-06 13:00:00', '2025-11-06 13:25:00', '2025-11-07 10:00:00', 20.58, TRUE),
(9, 5, 4, 3, 6, 1, '2025-11-07 08:00:00', '2025-11-07 08:12:00', '2025-11-07 14:00:00', 5.80, TRUE),
(10, 6, 2, 1, 6, 1, '2025-11-07 09:00:00', '2025-11-07 09:08:00', '2025-11-07 12:00:00', 3.00, TRUE),
(1, 7, 5, 4, 6, 2, '2025-11-07 10:00:00', '2025-11-07 10:20:00', '2025-11-07 18:00:00', 7.67, TRUE),
(2, 8, 6, 2, 6, 1, '2025-11-07 14:00:00', '2025-11-07 14:15:00', '2025-11-07 20:00:00', 5.75, TRUE),
(3, 9, 1, 1, 6, 2, '2025-11-08 08:00:00', '2025-11-08 08:18:00', '2025-11-08 15:00:00', 6.70, TRUE),
(4, 10, 2, 1, 6, 1, '2025-11-08 09:00:00', '2025-11-08 09:07:00', '2025-11-08 11:30:00', 2.50, TRUE);

-- Insertar Interacciones
INSERT INTO Interaccion (id_ticket, id_agente, fecha_interaccion, tipo_interaccion, comentario, tiempo_invertido_min) VALUES 
(1, 1, '2025-11-01 09:15:00', 'Asignación', 'Ticket asignado al agente', 5),
(1, 1, '2025-11-01 10:00:00', 'Respuesta', 'Envío de información solicitada', 15),
(1, 1, '2025-11-01 14:30:00', 'Cierre', 'Cliente confirmó solución', 10),
(2, 1, '2025-11-01 10:05:00', 'Asignación', 'Ticket de alta prioridad', 3),
(2, 1, '2025-11-01 11:00:00', 'Resolución', 'Bug corregido y testeado', 45),
(3, 2, '2025-11-01 11:30:00', 'Asignación', 'Consulta de facturación', 5),
(3, 2, '2025-11-01 13:00:00', 'Seguimiento', 'Verificación con área contable', 20),
(3, 2, '2025-11-01 18:00:00', 'Cierre', 'Factura explicada y enviada', 12);

-- INSERCIÓN DATOS DE MÉTRICAS

-- Insertar Volúmenes
INSERT INTO Volumen (id_agente, fecha_periodo, cantidad_tickets) VALUES 
(1, '2025-11-01', 85),
(2, '2025-11-01', 92),
(3, '2025-11-01', 78),
(4, '2025-11-01', 105),
(5, '2025-11-01', 88),
(6, '2025-11-01', 95),
(7, '2025-11-01', 72),
(8, '2025-11-01', 89),
(9, '2025-11-01', 91),
(10, '2025-11-01', 87);

-- Insertar Cumplimiento SLA
INSERT INTO Cumplimiento_SLA (id_volumen, cumple_SLA, no_cumple_SLA) VALUES 
(1, 80, 5),
(2, 88, 4),
(3, 72, 6),
(4, 98, 7),
(5, 82, 6),
(6, 90, 5),
(7, 65, 7),
(8, 84, 5),
(9, 86, 5),
(10, 82, 5);

-- Insertar Favorabilidad
INSERT INTO Favorabilidad (id_volumen, nivel_favorabilidad, puntaje_numerico) VALUES 
(1, 'Bueno', 8.0),
(2, 'Excelente', 10.0),
(3, 'Regular', 6.0),
(4, 'Excelente', 10.0),
(5, 'Bueno', 8.0),
(6, 'Bueno', 8.0),
(7, 'Regular', 6.0),
(8, 'Bueno', 8.0),
(9, 'Bueno', 8.0),
(10, 'Bueno', 8.0);

-- INSERCIÓN TABLA DE HECHOS

INSERT INTO Hechos_Metricas_Diarias (fecha, id_agente, id_pais, id_equipo, total_tickets, 
                                      tickets_resueltos, tickets_sla_cumplido, tiempo_promedio_resolucion, favorabilidad_promedio) VALUES 
('2025-11-01', 1, 1, 1, 85, 80, 80, 5.50, 8.0),
('2025-11-01', 2, 1, 1, 92, 88, 88, 6.25, 10.0),
('2025-11-01', 3, 1, 2, 78, 72, 72, 6.80, 6.0),
('2025-11-01', 4, 1, 2, 105, 98, 98, 5.90, 10.0),
('2025-11-01', 5, 2, 3, 88, 82, 82, 6.10, 8.0),
('2025-11-01', 6, 2, 3, 95, 90, 90, 5.80, 8.0),
('2025-11-01', 7, 3, 4, 72, 65, 65, 7.20, 6.0),
('2025-11-01', 8, 3, 4, 89, 84, 84, 6.00, 8.0),
('2025-11-01', 9, 4, 5, 91, 86, 86, 5.95, 8.0),
('2025-11-01', 10, 4, 5, 87, 82, 82, 6.30, 8.0);

-- VERIFICACIONES

SELECT 'Datos insertados correctamente' AS mensaje;

-- Contar registros por tabla
SELECT 'Países' AS tabla, COUNT(*) AS total FROM Pais
UNION ALL
SELECT 'Equipos', COUNT(*) FROM Equipo
UNION ALL
SELECT 'Agentes', COUNT(*) FROM Agente
UNION ALL
SELECT 'Clientes', COUNT(*) FROM Cliente
UNION ALL
SELECT 'Categorías', COUNT(*) FROM Categoria_Ticket
UNION ALL
SELECT 'Canales', COUNT(*) FROM Canal_Atencion
UNION ALL
SELECT 'Estados', COUNT(*) FROM Estado_Ticket
UNION ALL
SELECT 'Turnos', COUNT(*) FROM Turno
UNION ALL
SELECT 'Prioridades', COUNT(*) FROM Prioridad
UNION ALL
SELECT 'Tickets', COUNT(*) FROM Ticket
UNION ALL
SELECT 'Interacciones', COUNT(*) FROM Interaccion
UNION ALL
SELECT 'Volúmenes', COUNT(*) FROM Volumen
UNION ALL
SELECT 'SLA', COUNT(*) FROM Cumplimiento_SLA
UNION ALL
SELECT 'Favorabilidad', COUNT(*) FROM Favorabilidad
UNION ALL
SELECT 'Hechos', COUNT(*) FROM Hechos_Metricas_Diarias;
