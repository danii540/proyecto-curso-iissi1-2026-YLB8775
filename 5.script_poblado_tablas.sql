-- =========================================================================
-- 5. Poblado de tablas y escenarios de prueba (MariaDB)
-- =========================================================================

-- 1. Gestora y jugadores (las contraseñas se guardan como hash SHA-256, R.N.F. 01)
CALL PR_REGISTRAR_GESTOR('marta@golyformacion.es', 'Marta2026!', 'Marta Gómez', '600111222');                      -- id 1
CALL PR_REGISTRAR_JUGADOR('lucas@golyformacion.es', 'Lucas2026!', 'Lucas Martín', '600333444', DATE '2015-05-12');   -- id 2
CALL PR_REGISTRAR_JUGADOR('ana@golyformacion.es', 'Ana2026!', 'Ana Ruiz', '600555666', DATE '2015-08-20');           -- id 3
CALL PR_REGISTRAR_JUGADOR('pablo@golyformacion.es', 'Pablo2026!', 'Pablo Díaz', '600777888', DATE '2011-02-10');     -- id 4

-- 2. Campos alquilados por Marta
INSERT INTO Campos (ubicacion, estado, id_gestor) VALUES ('Polideportivo Norte', 'ACTIVO', 1);   -- id 1
INSERT INTO Campos (ubicacion, estado, id_gestor) VALUES ('Campo Municipal Sur', 'INACTIVO', 1); -- id 2

-- 3. Equipos
INSERT INTO Equipos (grupo, temporada) VALUES ('Alevín A', '2026/2027'); -- id 1
INSERT INTO Equipos (grupo, temporada) VALUES ('Cadete B', '2026/2027'); -- id 2

-- 4. Jugadores en equipos (Lucas y Ana -> Alevín A; Pablo -> Cadete B)
INSERT INTO Pertenece_Equipo (id_jugador, id_equipo) VALUES (2, 1);
INSERT INTO Pertenece_Equipo (id_jugador, id_equipo) VALUES (3, 1);
INSERT INTO Pertenece_Equipo (id_jugador, id_equipo) VALUES (4, 2);

-- 5. Pagos
INSERT INTO Pagos (importe, fecha, id_jugador) VALUES (45.00, DATE '2026-11-02', 2); -- Lucas, noviembre
INSERT INTO Pagos (importe, fecha, id_jugador) VALUES (45.00, DATE '2026-10-03', 3); -- Ana, solo octubre
INSERT INTO Pagos (importe, fecha, id_jugador) VALUES (50.00, DATE '2026-11-05', 4); -- Pablo, noviembre

-- 6. Sesiones de Alevín A en el Polideportivo Norte
INSERT INTO Sesiones_Entrenamiento (fecha_hora_inicio, fecha_hora_fin, id_equipo, id_campo)
VALUES ('2026-11-10 17:00:00', '2026-11-10 18:30:00', 1, 1); -- id 1
INSERT INTO Sesiones_Entrenamiento (fecha_hora_inicio, fecha_hora_fin, id_equipo, id_campo)
VALUES ('2026-11-17 17:00:00', '2026-11-17 18:30:00', 1, 1); -- id 2

-- =========================================================================
-- ESCENARIOS DE PRUEBA (apartado 5.2 del README)
-- =========================================================================
DELIMITER //

-- -------------------------------------------------------------------------
-- PROCEDIMIENTO PR_EJECUTAR_ESCENARIOS   (apartado 5.2, R.N.F. 02)
-- ENUNCIADO: Ejecutar los 12 escenarios de prueba del README y mostrar, para
-- cada uno, si el sistema lo acepta o qué error devuelve. Cada escenario va en
-- su propio bloque con un manejador que captura el error esperado.
-- -------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE PR_EJECUTAR_ESCENARIOS ()
BEGIN
    DECLARE v_msg TEXT;
    DECLARE v_i INT;
    DECLARE v_equipo INT;
    DECLARE v_jugador INT;

    DROP TEMPORARY TABLE IF EXISTS tmp_resultados;
    CREATE TEMPORARY TABLE tmp_resultados (escenario VARCHAR(60), resultado VARCHAR(400));

    -- ESCENARIO 1. Participación válida: Lucas acude a la sesión del 10/11 con Rendimiento 8
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
            INSERT INTO tmp_resultados VALUES ('1. Participacion valida', CONCAT('FALLO INESPERADO: ', v_msg));
        END;
        CALL PR_REGISTRAR_PARTICIPACION(2, 1, DATE '2026-11-10', 8);
        INSERT INTO tmp_resultados VALUES ('1. Participacion valida', 'OK: participacion de Lucas registrada');
    END;

    -- ESCENARIO 2 (viola R01; R.N.01, R.N.03): Ana no ha pagado noviembre
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
            INSERT INTO tmp_resultados VALUES ('2. Sin pago del mes (R01)', CONCAT('Rechazado: ', v_msg));
        END;
        CALL PR_REGISTRAR_PARTICIPACION(3, 1, DATE '2026-11-10', 7);
        INSERT INTO tmp_resultados VALUES ('2. Sin pago del mes (R01)', 'ERROR: deberia haberse rechazado');
    END;

    -- ESCENARIO 3 (viola R02; R.N.02): Lucas en la sesión del 17/11 con Rendimiento 11
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
            INSERT INTO tmp_resultados VALUES ('3. Rendimiento 11 (R02)', CONCAT('Rechazado: ', v_msg));
        END;
        CALL PR_REGISTRAR_PARTICIPACION(2, 2, DATE '2026-11-17', 11);
        INSERT INTO tmp_resultados VALUES ('3. Rendimiento 11 (R02)', 'ERROR: deberia haberse rechazado');
    END;

    -- ESCENARIO 4 (viola R03; R.N.04): Pablo (Cadete B) en una sesión de Alevín A
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
            INSERT INTO tmp_resultados VALUES ('4. Otro equipo (R03)', CONCAT('Rechazado: ', v_msg));
        END;
        CALL PR_REGISTRAR_PARTICIPACION(4, 1, DATE '2026-11-10', 9);
        INSERT INTO tmp_resultados VALUES ('4. Otro equipo (R03)', 'ERROR: deberia haberse rechazado');
    END;

    -- ESCENARIO 5 (viola R04; R.I.04): jugador número 26 en Infantil A
    INSERT INTO Equipos (grupo, temporada) VALUES ('Infantil A', '2026/2027');
    SET v_equipo = LAST_INSERT_ID();
    SET v_i = 1;
    WHILE v_i <= 26 DO
        CALL PR_REGISTRAR_JUGADOR(CONCAT('infantil', v_i, '@golyformacion.es'), 'Infantil2026!',
                                  CONCAT('Jugador Infantil ', v_i), '600000000', DATE '2013-01-01');
        SET v_jugador = LAST_INSERT_ID();
        IF v_i <= 25 THEN
            INSERT INTO Pertenece_Equipo (id_jugador, id_equipo) VALUES (v_jugador, v_equipo);
        END IF;
        SET v_i = v_i + 1;
    END WHILE;
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
            INSERT INTO tmp_resultados VALUES ('5. Jugador 26 (R04)', CONCAT('Rechazado: ', v_msg));
        END;
        INSERT INTO Pertenece_Equipo (id_jugador, id_equipo) VALUES (v_jugador, v_equipo);
        INSERT INTO tmp_resultados VALUES ('5. Jugador 26 (R04)', 'ERROR: deberia haberse rechazado');
    END;

    -- ESCENARIO 6 (viola R05; R.I.08): sesión en el Campo Municipal Sur, que está inactivo
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
            INSERT INTO tmp_resultados VALUES ('6. Campo inactivo (R05)', CONCAT('Rechazado: ', v_msg));
        END;
        INSERT INTO Sesiones_Entrenamiento (fecha_hora_inicio, fecha_hora_fin, id_equipo, id_campo)
        VALUES ('2026-11-24 17:00:00', '2026-11-24 18:30:00', 1, 2);
        INSERT INTO tmp_resultados VALUES ('6. Campo inactivo (R05)', 'ERROR: deberia haberse rechazado');
    END;

    -- ESCENARIO 7 (viola R06; R.I.04): otro equipo Alevín A en 2026/2027
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
            INSERT INTO tmp_resultados VALUES ('7. Equipo repetido (R06)', CONCAT('Rechazado: ', v_msg));
        END;
        INSERT INTO Equipos (grupo, temporada) VALUES ('Alevín A', '2026/2027');
        INSERT INTO tmp_resultados VALUES ('7. Equipo repetido (R06)', 'ERROR: deberia haberse rechazado');
    END;

    -- ESCENARIO 8 (viola R07; R.I.01): cambiar a Lucas de JUGADOR a GESTOR
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
            INSERT INTO tmp_resultados VALUES ('8. Cambio de tipo (R07)', CONCAT('Rechazado: ', v_msg));
        END;
        UPDATE Usuarios SET tipo_usuario = 'GESTOR' WHERE id_usuario = 2;
        INSERT INTO tmp_resultados VALUES ('8. Cambio de tipo (R07)', 'ERROR: deberia haberse rechazado');
    END;

    -- ESCENARIO 9 (viola R08; R.I.05): sesión de 19:00 a 18:00
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
            INSERT INTO tmp_resultados VALUES ('9. Fin antes de inicio (R08)', CONCAT('Rechazado: ', v_msg));
        END;
        INSERT INTO Sesiones_Entrenamiento (fecha_hora_inicio, fecha_hora_fin, id_equipo, id_campo)
        VALUES ('2026-11-24 19:00:00', '2026-11-24 18:00:00', 1, 1);
        INSERT INTO tmp_resultados VALUES ('9. Fin antes de inicio (R08)', 'ERROR: deberia haberse rechazado');
    END;

    -- ESCENARIO 10 (viola R09; R.I.06): Lucas en la sesión del 17/11 con fechaAcude 18/11
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
            INSERT INTO tmp_resultados VALUES ('10. Fecha de asistencia (R09)', CONCAT('Rechazado: ', v_msg));
        END;
        CALL PR_REGISTRAR_PARTICIPACION(2, 2, DATE '2026-11-18', 7);
        INSERT INTO tmp_resultados VALUES ('10. Fecha de asistencia (R09)', 'ERROR: deberia haberse rechazado');
    END;

    -- ESCENARIO 11 (viola R04; R.I.04): mover a Pablo a Infantil A, que ya tiene 25
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
            INSERT INTO tmp_resultados VALUES ('11. Mover a equipo lleno (R04)', CONCAT('Rechazado: ', v_msg));
        END;
        UPDATE Pertenece_Equipo SET id_equipo = v_equipo WHERE id_jugador = 4;
        INSERT INTO tmp_resultados VALUES ('11. Mover a equipo lleno (R04)', 'ERROR: deberia haberse rechazado');
    END;

    -- ESCENARIO 12 (protege R01 y R03): cambiar de equipo la sesión del 10/11, que ya tiene participaciones
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
            INSERT INTO tmp_resultados VALUES ('12. Cambiar equipo de sesion', CONCAT('Rechazado: ', v_msg));
        END;
        UPDATE Sesiones_Entrenamiento SET id_equipo = 2 WHERE id_sesion = 1;
        INSERT INTO tmp_resultados VALUES ('12. Cambiar equipo de sesion', 'ERROR: deberia haberse rechazado');
    END;

    SELECT * FROM tmp_resultados;
    DROP TEMPORARY TABLE tmp_resultados;
END//

DELIMITER ;

CALL PR_EJECUTAR_ESCENARIOS();
