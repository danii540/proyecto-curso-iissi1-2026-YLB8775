-- =========================================================================
-- 3. Consultas y cursores (MariaDB)
-- =========================================================================

-- -------------------------------------------------------------------------
-- CONSULTA 1   (R.F.01, R.F.02)
-- ENUNCIADO: Listar todos los jugadores con el grupo y la temporada de su
-- equipo, el total de dinero que han pagado y su rendimiento medio.
-- -------------------------------------------------------------------------
SELECT u.nombre AS jugador,
       e.grupo,
       e.temporada,
       IFNULL((SELECT SUM(p.importe) FROM Pagos p WHERE p.id_jugador = j.id_usuario), 0) AS total_pagado,
       FN_RENDIMIENTO_MEDIO(j.id_usuario) AS rendimiento_medio
FROM Usuarios u
JOIN Jugadores j ON u.id_usuario = j.id_usuario
LEFT JOIN Pertenece_Equipo pe ON j.id_usuario = pe.id_jugador
LEFT JOIN Equipos e ON pe.id_equipo = e.id_equipo
ORDER BY e.temporada DESC, e.grupo, u.nombre;

-- -------------------------------------------------------------------------
-- CONSULTA 2   (R.F.03, R.F.04)
-- ENUNCIADO: Listar las sesiones de entrenamiento por orden de fecha, con el
-- campo donde se realizan, su estado, el gestor que lo alquila y el equipo
-- que entrena.
-- -------------------------------------------------------------------------
SELECT c.ubicacion AS campo,
       c.estado,
       ug.nombre AS gestor_responsable,
       e.grupo AS equipo,
       s.fecha_hora_inicio,
       s.fecha_hora_fin
FROM Sesiones_Entrenamiento s
JOIN Campos c ON s.id_campo = c.id_campo
JOIN Usuarios ug ON c.id_gestor = ug.id_usuario
JOIN Equipos e ON s.id_equipo = e.id_equipo
ORDER BY s.fecha_hora_inicio;

-- -------------------------------------------------------------------------
-- CONSULTA 3   (R.F.03, R.I.06)
-- ENUNCIADO: Listar las participaciones ordenadas por sesión, con el día de la
-- sesión, el equipo, el jugador, la fecha en que acudió y su rendimiento.
-- -------------------------------------------------------------------------
SELECT DATE(s.fecha_hora_inicio) AS dia_sesion,
       e.grupo AS equipo,
       u.nombre AS jugador,
       pa.fecha_acude,
       pa.rendimiento
FROM Participaciones pa
JOIN Sesiones_Entrenamiento s ON pa.id_sesion = s.id_sesion
JOIN Equipos e ON s.id_equipo = e.id_equipo
JOIN Usuarios u ON pa.id_jugador = u.id_usuario
ORDER BY s.fecha_hora_inicio, e.grupo, u.nombre;

DELIMITER //

-- -------------------------------------------------------------------------
-- PROCEDIMIENTO CON CURSOR PR_INFORME_MOROSIDAD   (R.F.01, R.N.01)
-- ENUNCIADO: Recorrer con un cursor los jugadores que pertenecen a algún equipo
-- y no han pagado todavía el mes actual, y mostrar para cada uno su nombre,
-- su equipo y su teléfono.
-- (En MariaDB no hay bloques anónimos ni DBMS_OUTPUT: el cursor va dentro de
-- un procedimiento y el informe se devuelve con un SELECT final.)
-- -------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE PR_INFORME_MOROSIDAD ()
BEGIN
    DECLARE v_fin BOOLEAN DEFAULT FALSE;
    DECLARE v_id_usuario INT;
    DECLARE v_nombre VARCHAR(100);
    DECLARE v_telefono VARCHAR(20);
    DECLARE v_grupo VARCHAR(50);

    DECLARE c_morosos CURSOR FOR
        SELECT u.id_usuario, u.nombre, u.telefono, e.grupo
        FROM Usuarios u
        JOIN Jugadores j ON u.id_usuario = j.id_usuario
        JOIN Pertenece_Equipo pe ON j.id_usuario = pe.id_jugador
        JOIN Equipos e ON pe.id_equipo = e.id_equipo
        WHERE FN_TIENE_PAGO_CORRIENTE(j.id_usuario, CURDATE()) = 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;

    DROP TEMPORARY TABLE IF EXISTS tmp_informe_morosos;
    CREATE TEMPORARY TABLE tmp_informe_morosos (linea VARCHAR(300));

    OPEN c_morosos;
    bucle: LOOP
        FETCH c_morosos INTO v_id_usuario, v_nombre, v_telefono, v_grupo;
        IF v_fin THEN
            LEAVE bucle;
        END IF;
        INSERT INTO tmp_informe_morosos
        VALUES (CONCAT('Jugador: ', v_nombre, ' | Equipo: ', v_grupo, ' | Tel: ', v_telefono));
    END LOOP;
    CLOSE c_morosos;

    SELECT linea AS informe_jugadores_sin_pago_mes_actual FROM tmp_informe_morosos;
    DROP TEMPORARY TABLE tmp_informe_morosos;
END//

DELIMITER ;

CALL PR_INFORME_MOROSIDAD();
