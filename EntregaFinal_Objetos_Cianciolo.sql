-- ================================================
-- ENTREGA FINAL - Script de Objetos SQL
-- Alumno: Santiago Cianciolo
-- Fecha: 28/11/2025
-- Curso: SQL - CoderHouse
-- ================================================

USE ux_management_final;

-- ================================================
-- VISTAS
-- ================================================

-- Vista 1: Resumen de agentes (Entrega 2 adaptada)
DROP VIEW IF EXISTS vw_resumen_agentes;
CREATE VIEW vw_resumen_agentes AS
SELECT 
    a.id_agente,
    a.nombre,
    e.nombre_equipo,
    p.nombre_pais,
    COUNT(DISTINCT v.id_volumen) AS total_periodos,
    SUM(v.cantidad_tickets) AS total_tickets,
    AVG(f.puntaje_numerico) AS promedio_favorabilidad,
    AVG((s.cumple_SLA / (s.cumple_SLA + s.no_cumple_SLA)) * 100) AS porcentaje_cumplimiento_promedio
FROM Agente a
LEFT JOIN Equipo e ON a.id_equipo = e.id_equipo
LEFT JOIN Pais p ON e.id_pais = p.id_pais
LEFT JOIN Volumen v ON a.id_agente = v.id_agente
LEFT JOIN Cumplimiento_SLA s ON v.id_volumen = s.id_volumen
LEFT JOIN Favorabilidad f ON v.id_volumen = f.id_volumen
WHERE a.estado = 'Activo'
GROUP BY a.id_agente, a.nombre, e.nombre_equipo, p.nombre_pais;

-- Vista 2: Cumplimiento detallado (Entrega 2 adaptada)
DROP VIEW IF EXISTS vw_cumplimiento_detallado;
CREATE VIEW vw_cumplimiento_detallado AS
SELECT 
    a.nombre AS agente_nombre,
    e.nombre_equipo,
    v.fecha_periodo,
    v.cantidad_tickets,
    s.cumple_SLA,
    s.no_cumple_SLA,
    ROUND((s.cumple_SLA / (s.cumple_SLA + s.no_cumple_SLA)) * 100, 2) AS porcentaje_cumplimiento,
    f.nivel_favorabilidad,
    f.puntaje_numerico,
    CASE 
        WHEN (s.cumple_SLA / (s.cumple_SLA + s.no_cumple_SLA)) * 100 >= 95 THEN 'Excelente'
        WHEN (s.cumple_SLA / (s.cumple_SLA + s.no_cumple_SLA)) * 100 >= 85 THEN 'Bueno'
        WHEN (s.cumple_SLA / (s.cumple_SLA + s.no_cumple_SLA)) * 100 >= 75 THEN 'Regular'
        ELSE 'Bajo'
    END AS rendimiento_sla
FROM Agente a
JOIN Equipo e ON a.id_equipo = e.id_equipo
JOIN Volumen v ON a.id_agente = v.id_agente
JOIN Cumplimiento_SLA s ON v.id_volumen = s.id_volumen
JOIN Favorabilidad f ON v.id_volumen = f.id_volumen
ORDER BY v.fecha_periodo DESC, a.nombre;

-- Vista 3: Tickets por Categoría (NUEVA)
DROP VIEW IF EXISTS vw_tickets_por_categoria;
CREATE VIEW vw_tickets_por_categoria AS
SELECT 
    c.nombre_categoria,
    COUNT(t.id_ticket) AS total_tickets,
    SUM(CASE WHEN t.cumple_sla = TRUE THEN 1 ELSE 0 END) AS tickets_cumplen_sla,
    ROUND(AVG(t.tiempo_resolucion_horas), 2) AS tiempo_promedio_resolucion,
    c.sla_horas AS sla_objetivo,
    ROUND((SUM(CASE WHEN t.cumple_sla = TRUE THEN 1 ELSE 0 END) / COUNT(t.id_ticket)) * 100, 2) AS porcentaje_cumplimiento
FROM Categoria_Ticket c
LEFT JOIN Ticket t ON c.id_categoria = t.id_categoria
GROUP BY c.id_categoria, c.nombre_categoria, c.sla_horas
ORDER BY total_tickets DESC;

-- Vista 4: Ranking de Agentes (NUEVA)
DROP VIEW IF EXISTS vw_ranking_agentes;
CREATE VIEW vw_ranking_agentes AS
SELECT 
    a.nombre AS agente,
    e.nombre_equipo,
    p.nombre_pais,
    COUNT(t.id_ticket) AS tickets_atendidos,
    SUM(CASE WHEN t.cumple_sla = TRUE THEN 1 ELSE 0 END) AS tickets_sla_ok,
    ROUND(AVG(t.tiempo_resolucion_horas), 2) AS tiempo_promedio,
    ROUND((SUM(CASE WHEN t.cumple_sla = TRUE THEN 1 ELSE 0 END) / COUNT(t.id_ticket)) * 100, 2) AS porcentaje_sla,
    RANK() OVER (ORDER BY (SUM(CASE WHEN t.cumple_sla = TRUE THEN 1 ELSE 0 END) / COUNT(t.id_ticket)) * 100 DESC) AS ranking
FROM Agente a
JOIN Equipo e ON a.id_equipo = e.id_equipo
JOIN Pais p ON e.id_pais = p.id_pais
LEFT JOIN Ticket t ON a.id_agente = t.id_agente
WHERE a.estado = 'Activo'
GROUP BY a.id_agente, a.nombre, e.nombre_equipo, p.nombre_pais
HAVING COUNT(t.id_ticket) > 0
ORDER BY ranking;

-- Vista 5: Alertas de Bajo Cumplimiento SLA (NUEVA)
DROP VIEW IF EXISTS vw_alertas_sla;
CREATE VIEW vw_alertas_sla AS
SELECT 
    a.nombre AS agente,
    e.nombre_equipo,
    v.fecha_periodo,
    v.cantidad_tickets,
    s.cumple_SLA,
    s.no_cumple_SLA,
    ROUND((s.cumple_SLA / (s.cumple_SLA + s.no_cumple_SLA)) * 100, 2) AS porcentaje_cumplimiento,
    CASE 
        WHEN (s.cumple_SLA / (s.cumple_SLA + s.no_cumple_SLA)) * 100 < 75 THEN 'CRÍTICO'
        WHEN (s.cumple_SLA / (s.cumple_SLA + s.no_cumple_SLA)) * 100 < 85 THEN 'ADVERTENCIA'
        ELSE 'ACEPTABLE'
    END AS nivel_alerta
FROM Agente a
JOIN Equipo e ON a.id_equipo = e.id_equipo
JOIN Volumen v ON a.id_agente = v.id_agente
JOIN Cumplimiento_SLA s ON v.id_volumen = s.id_volumen
WHERE (s.cumple_SLA / (s.cumple_SLA + s.no_cumple_SLA)) * 100 < 85
ORDER BY porcentaje_cumplimiento ASC;

-- ================================================
-- FUNCIONES
-- ================================================

-- Función 1: Calcular porcentaje de cumplimiento (Entrega 2)
DROP FUNCTION IF EXISTS fn_porcentaje_cumplimiento;
DELIMITER //
CREATE FUNCTION fn_porcentaje_cumplimiento(p_id_agente INT)
RETURNS DECIMAL(5,2)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE v_cumple_total INT DEFAULT 0;
    DECLARE v_no_cumple_total INT DEFAULT 0;
    DECLARE v_porcentaje DECIMAL(5,2) DEFAULT 0;
    
    SELECT 
        SUM(s.cumple_SLA), 
        SUM(s.no_cumple_SLA)
    INTO v_cumple_total, v_no_cumple_total
    FROM Volumen v
    JOIN Cumplimiento_SLA s ON v.id_volumen = s.id_volumen
    WHERE v.id_agente = p_id_agente;
    
    IF (v_cumple_total + v_no_cumple_total) > 0 THEN
        SET v_porcentaje = (v_cumple_total / (v_cumple_total + v_no_cumple_total)) * 100;
    END IF;
    
    RETURN v_porcentaje;
END //
DELIMITER ;

-- Función 2: Convertir favorabilidad a número (Entrega 2)
DROP FUNCTION IF EXISTS fn_favorabilidad_a_numero;
DELIMITER //
CREATE FUNCTION fn_favorabilidad_a_numero(p_nivel VARCHAR(50))
RETURNS DECIMAL(3,2)
DETERMINISTIC
BEGIN
    DECLARE v_numero DECIMAL(3,2);
    
    CASE p_nivel
        WHEN 'Excelente' THEN SET v_numero = 10.0;
        WHEN 'Bueno' THEN SET v_numero = 8.0;
        WHEN 'Regular' THEN SET v_numero = 6.0;
        WHEN 'Malo' THEN SET v_numero = 4.0;
        ELSE SET v_numero = 5.0;
    END CASE;
    
    RETURN v_numero;
END //
DELIMITER ;

-- ================================================
-- STORED PROCEDURES
-- ================================================

-- Procedimiento 1: Insertar volumen completo (Entrega 2 adaptado)
DROP PROCEDURE IF EXISTS sp_insertar_volumen_completo;
DELIMITER //
CREATE PROCEDURE sp_insertar_volumen_completo(
    IN p_id_agente INT,
    IN p_fecha_periodo DATE,
    IN p_cantidad_tickets INT,
    IN p_cumple_sla INT,
    IN p_no_cumple_sla INT,
    IN p_nivel_favorabilidad VARCHAR(50)
)
BEGIN
    DECLARE v_id_volumen INT;
    DECLARE v_puntaje_numerico DECIMAL(3,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Insertar volumen
    INSERT INTO Volumen (id_agente, fecha_periodo, cantidad_tickets) 
    VALUES (p_id_agente, p_fecha_periodo, p_cantidad_tickets);
    
    SET v_id_volumen = LAST_INSERT_ID();
    
    -- Insertar cumplimiento SLA
    INSERT INTO Cumplimiento_SLA (id_volumen, cumple_SLA, no_cumple_SLA)
    VALUES (v_id_volumen, p_cumple_sla, p_no_cumple_sla);
    
    -- Convertir favorabilidad a número
    SET v_puntaje_numerico = fn_favorabilidad_a_numero(p_nivel_favorabilidad);
    
    -- Insertar favorabilidad
    INSERT INTO Favorabilidad (id_volumen, nivel_favorabilidad, puntaje_numerico)
    VALUES (v_id_volumen, p_nivel_favorabilidad, v_puntaje_numerico);
    
    COMMIT;
    
    SELECT v_id_volumen AS nuevo_id_volumen, 'Volumen insertado correctamente' AS mensaje;
END //
DELIMITER ;

-- Procedimiento 2: Reporte de agente (Entrega 2 adaptado)
DROP PROCEDURE IF EXISTS sp_reporte_agente;
DELIMITER //
CREATE PROCEDURE sp_reporte_agente(
    IN p_id_agente INT
)
BEGIN
    -- Información detallada del agente
    SELECT 
        a.nombre AS agente,
        e.nombre_equipo,
        v.fecha_periodo,
        v.cantidad_tickets,
        s.cumple_SLA,
        s.no_cumple_SLA,
        ROUND((s.cumple_SLA / (s.cumple_SLA + s.no_cumple_SLA)) * 100, 2) AS porcentaje_cumplimiento,
        f.nivel_favorabilidad,
        f.puntaje_numerico
    FROM Agente a
    JOIN Equipo e ON a.id_equipo = e.id_equipo
    JOIN Volumen v ON a.id_agente = v.id_agente
    JOIN Cumplimiento_SLA s ON v.id_volumen = s.id_volumen
    JOIN Favorabilidad f ON v.id_volumen = f.id_volumen
    WHERE a.id_agente = p_id_agente
    ORDER BY v.fecha_periodo DESC;
    
    -- Resumen del agente
    SELECT 
        'RESUMEN DEL AGENTE' AS tipo_info,
        COUNT(*) AS total_registros,
        SUM(v.cantidad_tickets) AS total_tickets,
        fn_porcentaje_cumplimiento(p_id_agente) AS porcentaje_cumplimiento_general,
        AVG(f.puntaje_numerico) AS favorabilidad_promedio
    FROM Volumen v
    JOIN Favorabilidad f ON v.id_volumen = f.id_volumen
    WHERE v.id_agente = p_id_agente;
END //
DELIMITER ;

-- ================================================
-- TRIGGERS
-- ================================================

-- Trigger 1: Auditoría de volumen - UPDATE (Entrega 2)
DROP TRIGGER IF EXISTS tr_auditoria_volumen_update;
DELIMITER //
CREATE TRIGGER tr_auditoria_volumen_update
    AFTER UPDATE ON Volumen
    FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Volumen (
        id_volumen, accion, 
        id_agente_anterior, cantidad_tickets_anterior,
        id_agente_nuevo, cantidad_tickets_nuevo,
        usuario
    ) VALUES (
        NEW.id_volumen, 'UPDATE',
        OLD.id_agente, OLD.cantidad_tickets,
        NEW.id_agente, NEW.cantidad_tickets,
        USER()
    );
END //
DELIMITER ;

-- Trigger 2: Auditoría de volumen - DELETE (Entrega 2)
DROP TRIGGER IF EXISTS tr_auditoria_volumen_delete;
DELIMITER //
CREATE TRIGGER tr_auditoria_volumen_delete
    AFTER DELETE ON Volumen
    FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Volumen (
        id_volumen, accion,
        id_agente_anterior, cantidad_tickets_anterior,
        usuario
    ) VALUES (
        OLD.id_volumen, 'DELETE',
        OLD.id_agente, OLD.cantidad_tickets,
        USER()
    );
END //
DELIMITER ;

-- ================================================
-- PRUEBAS DE FUNCIONAMIENTO
-- ================================================

SELECT '========================================' AS separador;
SELECT 'PRUEBA DE VISTAS' AS tipo_prueba;
SELECT '========================================' AS separador;

SELECT 'Vista: vw_resumen_agentes' AS vista;
SELECT * FROM vw_resumen_agentes LIMIT 5;

SELECT 'Vista: vw_cumplimiento_detallado' AS vista;
SELECT * FROM vw_cumplimiento_detallado LIMIT 5;

SELECT 'Vista: vw_tickets_por_categoria' AS vista;
SELECT * FROM vw_tickets_por_categoria;

SELECT 'Vista: vw_ranking_agentes' AS vista;
SELECT * FROM vw_ranking_agentes LIMIT 5;

SELECT 'Vista: vw_alertas_sla' AS vista;
SELECT * FROM vw_alertas_sla;

SELECT '========================================' AS separador;
SELECT 'PRUEBA DE FUNCIONES' AS tipo_prueba;
SELECT '========================================' AS separador;

SELECT 'Función: fn_porcentaje_cumplimiento' AS funcion;
SELECT 
    nombre, 
    fn_porcentaje_cumplimiento(id_agente) AS porcentaje
FROM Agente 
WHERE estado = 'Activo'
LIMIT 5;

SELECT 'Función: fn_favorabilidad_a_numero' AS funcion;
SELECT 
    'Excelente' AS nivel,
    fn_favorabilidad_a_numero('Excelente') AS puntaje
UNION ALL
SELECT 'Bueno', fn_favorabilidad_a_numero('Bueno')
UNION ALL
SELECT 'Regular', fn_favorabilidad_a_numero('Regular');

SELECT '========================================' AS separador;
SELECT 'PRUEBA DE STORED PROCEDURES' AS tipo_prueba;
SELECT '========================================' AS separador;

SELECT 'Procedimiento: sp_reporte_agente' AS procedimiento;
CALL sp_reporte_agente(1);

SELECT 'Procedimiento: sp_insertar_volumen_completo' AS procedimiento;
CALL sp_insertar_volumen_completo(1, '2025-11-15', 95, 88, 7, 'Bueno');

SELECT '========================================' AS separador;
SELECT 'PRUEBA DE TRIGGERS' AS tipo_prueba;
SELECT '========================================' AS separador;

SELECT 'Trigger: tr_auditoria_volumen_update' AS trigger_prueba;
UPDATE Volumen SET cantidad_tickets = 100 WHERE id_volumen = 1;
SELECT * FROM Auditoria_Volumen ORDER BY fecha_auditoria DESC LIMIT 1;

SELECT '========================================' AS separador;
SELECT 'Scripts ejecutados correctamente' AS resultado;
SELECT '========================================' AS separador;
