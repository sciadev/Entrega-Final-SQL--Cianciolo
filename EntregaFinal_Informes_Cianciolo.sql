-- ================================================
-- ENTREGA FINAL - Script de Informes y Consultas
-- Alumno: Santiago Cianciolo
-- Fecha: 28/11/2025
-- Curso: SQL - CoderHouse
-- ================================================

USE ux_management_final;

-- ================================================
-- INFORME 1: RESUMEN EJECUTIVO POR PAÍS
-- ================================================

SELECT 
    '========================================' AS separador,
    'INFORME 1: RESUMEN EJECUTIVO POR PAÍS' AS titulo,
    '========================================' AS separador2;

SELECT 
    p.nombre_pais AS Pais,
    COUNT(DISTINCT a.id_agente) AS Total_Agentes,
    COUNT(DISTINCT e.id_equipo) AS Total_Equipos,
    SUM(hm.total_tickets) AS Total_Tickets,
    SUM(hm.tickets_resueltos) AS Tickets_Resueltos,
    SUM(hm.tickets_sla_cumplido) AS Tickets_SLA_OK,
    ROUND((SUM(hm.tickets_sla_cumplido) / SUM(hm.total_tickets)) * 100, 2) AS Porcentaje_Cumplimiento_SLA,
    ROUND(AVG(hm.favorabilidad_promedio), 2) AS Favorabilidad_Promedio,
    ROUND(AVG(hm.tiempo_promedio_resolucion), 2) AS Tiempo_Promedio_Resolucion_Hrs
FROM Pais p
LEFT JOIN Equipo e ON p.id_pais = e.id_pais
LEFT JOIN Agente a ON e.id_equipo = a.id_equipo
LEFT JOIN Hechos_Metricas_Diarias hm ON a.id_agente = hm.id_agente
WHERE a.estado = 'Activo'
GROUP BY p.id_pais, p.nombre_pais
ORDER BY Total_Tickets DESC;

-- ================================================
-- INFORME 2: DESEMPEÑO POR EQUIPO
-- ================================================

SELECT 
    '========================================' AS separador,
    'INFORME 2: DESEMPEÑO POR EQUIPO' AS titulo,
    '========================================' AS separador2;

SELECT 
    e.nombre_equipo AS Equipo,
    p.nombre_pais AS Pais,
    e.lider_equipo AS Lider,
    COUNT(DISTINCT a.id_agente) AS Cantidad_Agentes,
    SUM(hm.total_tickets) AS Total_Tickets,
    ROUND(AVG((hm.tickets_sla_cumplido / hm.total_tickets) * 100), 2) AS Porcentaje_SLA,
    ROUND(AVG(hm.favorabilidad_promedio), 2) AS Favorabilidad_Promedio,
    CASE 
        WHEN AVG((hm.tickets_sla_cumplido / hm.total_tickets) * 100) >= 95 THEN 'Sobresaliente'
        WHEN AVG((hm.tickets_sla_cumplido / hm.total_tickets) * 100) >= 85 THEN 'Bueno'
        WHEN AVG((hm.tickets_sla_cumplido / hm.total_tickets) * 100) >= 75 THEN 'Regular'
        ELSE 'Necesita Mejora'
    END AS Clasificacion_Desempeño
FROM Equipo e
JOIN Pais p ON e.id_pais = p.id_pais
LEFT JOIN Agente a ON e.id_equipo = a.id_equipo
LEFT JOIN Hechos_Metricas_Diarias hm ON a.id_agente = hm.id_agente
WHERE a.estado = 'Activo'
GROUP BY e.id_equipo, e.nombre_equipo, p.nombre_pais, e.lider_equipo
ORDER BY Porcentaje_SLA DESC;

-- ================================================
-- INFORME 3: TOP 10 AGENTES POR CUMPLIMIENTO SLA
-- ================================================

SELECT 
    '========================================' AS separador,
    'INFORME 3: TOP 10 AGENTES - CUMPLIMIENTO SLA' AS titulo,
    '========================================' AS separador2;

SELECT 
    ROW_NUMBER() OVER (ORDER BY porcentaje_sla DESC) AS Ranking,
    agente AS Agente,
    nombre_equipo AS Equipo,
    nombre_pais AS Pais,
    tickets_atendidos AS Tickets_Atendidos,
    tickets_sla_ok AS Tickets_SLA_OK,
    porcentaje_sla AS Porcentaje_SLA,
    tiempo_promedio AS Tiempo_Promedio_Hrs
FROM vw_ranking_agentes
LIMIT 10;

-- ================================================
-- INFORME 4: ANÁLISIS POR CATEGORÍA DE TICKET
-- ================================================

SELECT 
    '========================================' AS separador,
    'INFORME 4: ANÁLISIS POR CATEGORÍA DE TICKET' AS titulo,
    '========================================' AS separador2;

SELECT 
    nombre_categoria AS Categoria,
    total_tickets AS Total_Tickets,
    tickets_cumplen_sla AS Tickets_SLA_OK,
    porcentaje_cumplimiento AS Porcentaje_Cumplimiento,
    tiempo_promedio_resolucion AS Tiempo_Promedio_Hrs,
    sla_objetivo AS SLA_Objetivo_Hrs,
    CASE 
        WHEN tiempo_promedio_resolucion <= sla_objetivo THEN 'CUMPLE'
        ELSE 'NO CUMPLE'
    END AS Estado_Tiempo_Promedio
FROM vw_tickets_por_categoria
ORDER BY total_tickets DESC;

-- ================================================
-- INFORME 5: DISTRIBUCIÓN DE TICKETS POR CANAL
-- ================================================

SELECT 
    '========================================' AS separador,
    'INFORME 5: DISTRIBUCIÓN POR CANAL DE ATENCIÓN' AS titulo,
    '========================================' AS separador2;

SELECT 
    ca.nombre_canal AS Canal,
    COUNT(t.id_ticket) AS Total_Tickets,
    ROUND((COUNT(t.id_ticket) / (SELECT COUNT(*) FROM Ticket)) * 100, 2) AS Porcentaje_Total,
    SUM(CASE WHEN t.cumple_sla = TRUE THEN 1 ELSE 0 END) AS Tickets_SLA_OK,
    ROUND((SUM(CASE WHEN t.cumple_sla = TRUE THEN 1 ELSE 0 END) / COUNT(t.id_ticket)) * 100, 2) AS Porcentaje_SLA,
    ROUND(AVG(t.tiempo_resolucion_horas), 2) AS Tiempo_Promedio_Resolucion
FROM Canal_Atencion ca
LEFT JOIN Ticket t ON ca.id_canal = t.id_canal
GROUP BY ca.id_canal, ca.nombre_canal
ORDER BY Total_Tickets DESC;

-- ================================================
-- INFORME 6: ANÁLISIS DE PRIORIDADES
-- ================================================

SELECT 
    '========================================' AS separador,
    'INFORME 6: ANÁLISIS POR PRIORIDAD' AS titulo,
    '========================================' AS separador2;

SELECT 
    pr.nivel_prioridad AS Prioridad,
    pr.tiempo_respuesta_max AS Tiempo_Max_Hrs,
    COUNT(t.id_ticket) AS Total_Tickets,
    SUM(CASE WHEN t.cumple_sla = TRUE THEN 1 ELSE 0 END) AS Tickets_SLA_OK,
    ROUND((SUM(CASE WHEN t.cumple_sla = TRUE THEN 1 ELSE 0 END) / COUNT(t.id_ticket)) * 100, 2) AS Porcentaje_Cumplimiento,
    ROUND(AVG(t.tiempo_resolucion_horas), 2) AS Tiempo_Promedio_Real,
    CASE 
        WHEN AVG(t.tiempo_resolucion_horas) <= pr.tiempo_respuesta_max THEN 'DENTRO DE META'
        ELSE 'FUERA DE META'
    END AS Estado
FROM Prioridad pr
LEFT JOIN Ticket t ON pr.id_prioridad = t.id_prioridad
GROUP BY pr.id_prioridad, pr.nivel_prioridad, pr.tiempo_respuesta_max
ORDER BY 
    CASE pr.nivel_prioridad
        WHEN 'Alta' THEN 1
        WHEN 'Media' THEN 2
        WHEN 'Baja' THEN 3
    END;

-- ================================================
-- INFORME 7: TENDENCIA TEMPORAL (si hay datos suficientes)
-- ================================================

SELECT 
    '========================================' AS separador,
    'INFORME 7: MÉTRICAS DIARIAS' AS titulo,
    '========================================' AS separador2;

SELECT 
    fecha AS Fecha,
    SUM(total_tickets) AS Total_Tickets,
    SUM(tickets_resueltos) AS Tickets_Resueltos,
    SUM(tickets_sla_cumplido) AS Tickets_SLA_OK,
    ROUND((SUM(tickets_sla_cumplido) / SUM(total_tickets)) * 100, 2) AS Porcentaje_SLA,
    ROUND(AVG(tiempo_promedio_resolucion), 2) AS Tiempo_Promedio_Hrs,
    ROUND(AVG(favorabilidad_promedio), 2) AS Favorabilidad_Promedio
FROM Hechos_Metricas_Diarias
GROUP BY fecha
ORDER BY fecha DESC;

-- ================================================
-- INFORME 8: AGENTES QUE REQUIEREN ATENCIÓN
-- ================================================

SELECT 
    '========================================' AS separador,
    'INFORME 8: ALERTAS - AGENTES BAJO RENDIMIENTO' AS titulo,
    '========================================' AS separador2;

SELECT 
    agente AS Agente,
    nombre_equipo AS Equipo,
    fecha_periodo AS Periodo,
    cantidad_tickets AS Total_Tickets,
    porcentaje_cumplimiento AS Porcentaje_SLA,
    nivel_alerta AS Nivel_Alerta,
    CASE nivel_alerta
        WHEN 'CRÍTICO' THEN 'Requiere intervención inmediata'
        WHEN 'ADVERTENCIA' THEN 'Requiere seguimiento'
        ELSE 'Monitorear'
    END AS Accion_Recomendada
FROM vw_alertas_sla
ORDER BY porcentaje_cumplimiento ASC;

-- ================================================
-- INFORME 9: ANÁLISIS DE CLIENTES
-- ================================================

SELECT 
    '========================================' AS separador,
    'INFORME 9: TOP CLIENTES POR VOLUMEN' AS titulo,
    '========================================' AS separador2;

SELECT 
    c.nombre_cliente AS Cliente,
    p.nombre_pais AS Pais,
    COUNT(t.id_ticket) AS Total_Tickets,
    SUM(CASE WHEN t.cumple_sla = TRUE THEN 1 ELSE 0 END) AS Tickets_SLA_OK,
    ROUND((SUM(CASE WHEN t.cumple_sla = TRUE THEN 1 ELSE 0 END) / COUNT(t.id_ticket)) * 100, 2) AS Porcentaje_SLA,
    ROUND(AVG(t.tiempo_resolucion_horas), 2) AS Tiempo_Promedio_Resolucion
FROM Cliente c
JOIN Pais p ON c.id_pais = p.id_pais
LEFT JOIN Ticket t ON c.id_cliente = t.id_cliente
GROUP BY c.id_cliente, c.nombre_cliente, p.nombre_pais
HAVING COUNT(t.id_ticket) > 0
ORDER BY Total_Tickets DESC
LIMIT 10;

-- ================================================
-- INFORME 10: RESUMEN GENERAL DEL SISTEMA
-- ================================================

SELECT 
    '========================================' AS separador,
    'INFORME 10: RESUMEN GENERAL DEL SISTEMA' AS titulo,
    '========================================' AS separador2;

SELECT 
    'Métricas Generales' AS Categoria,
    (SELECT COUNT(*) FROM Pais) AS Total_Paises,
    (SELECT COUNT(*) FROM Equipo) AS Total_Equipos,
    (SELECT COUNT(*) FROM Agente WHERE estado = 'Activo') AS Total_Agentes_Activos,
    (SELECT COUNT(*) FROM Cliente) AS Total_Clientes,
    (SELECT COUNT(*) FROM Ticket) AS Total_Tickets,
    (SELECT SUM(CASE WHEN cumple_sla = TRUE THEN 1 ELSE 0 END) FROM Ticket) AS Tickets_SLA_Cumplido,
    ROUND((SELECT (SUM(CASE WHEN cumple_sla = TRUE THEN 1 ELSE 0 END) / COUNT(*)) * 100 FROM Ticket), 2) AS Porcentaje_SLA_Global,
    ROUND((SELECT AVG(tiempo_resolucion_horas) FROM Ticket WHERE tiempo_resolucion_horas IS NOT NULL), 2) AS Tiempo_Promedio_Global_Hrs;

-- ================================================
-- FIN DE INFORMES
-- ================================================

SELECT '========================================' AS separador;
SELECT 'INFORMES GENERADOS EXITOSAMENTE' AS mensaje;
SELECT '========================================' AS separador;
