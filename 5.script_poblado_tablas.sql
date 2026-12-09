SET SERVEROUTPUT ON;

-- 1. Inserción de Gestores y Jugadores mediante procedimientos
BEGIN
    PR_REGISTRAR_GESTOR('marta@golyformacion.es', 'hash_marta_123', 'Marta Gómez', '600111222');
    PR_REGISTRAR_JUGADOR('lucas@golyformacion.es', 'hash_lucas_123', 'Lucas Martín', '600333444', DATE '2015-05-12');
    PR_REGISTRAR_JUGADOR('ana@golyformacion.es', 'hash_ana_123', 'Ana Ruiz', '600555666', DATE '2015-08-20');
    PR_REGISTRAR_JUGADOR('pablo@golyformacion.es', 'hash_pablo_123', 'Pablo Díaz', '600777888', DATE '2011-02-10');
END;
/

-- 2. Inserción de Campos (Marta tiene id_usuario = 1)
INSERT INTO Campos (ubicacion, estado, id_gestor) VALUES ('Polideportivo Norte', 'ACTIVO', 1);
INSERT INTO Campos (ubicacion, estado, id_gestor) VALUES ('Campo Municipal Sur', 'INACTIVO', 1);

-- 3. Inserción de Equipos
INSERT INTO Equipos (grupo, temporada) VALUES ('Alevín A', '2026/2027');
INSERT INTO Equipos (grupo, temporada) VALUES ('Cadete B', '2026/2027');

-- 4. Asignación de Jugadores a Equipos (Lucas=2, Ana=3 -> Alevín A; Pablo=4 -> Cadete B)
INSERT INTO Pertenece_Equipo (id_jugador, id_equipo) VALUES (2, 1);
INSERT INTO Pertenece_Equipo (id_jugador, id_equipo) VALUES (3, 1);
INSERT INTO Pertenece_Equipo (id_jugador, id_equipo) VALUES (4, 2);

-- 5. Registro de Pagos
-- Lucas (id=2) paga en noviembre 2026
INSERT INTO Pagos (importe, fecha, id_jugador) VALUES (45.00, DATE '2026-11-02', 2);
-- Ana (id=3) solo tiene pago de octubre 2026
INSERT INTO Pagos (importe, fecha, id_jugador) VALUES (45.00, DATE '2026-10-03', 3);
-- Pablo (id=4) paga en noviembre 2026
INSERT INTO Pagos (importe, fecha, id_jugador) VALUES (50.00, DATE '2026-11-05', 4);

-- 6. Registro de Sesión de Entrenamiento en Polideportivo Norte (id_campo=1) para Alevín A (id_equipo=1)
INSERT INTO Sesiones_Entrenamiento (fecha_hora_inicio, fecha_hora_fin, id_equipo, id_campo)
VALUES (TIMESTAMP '2026-11-10 17:00:00', TIMESTAMP '2026-11-10 18:30:00', 1, 1);

COMMIT;

-- =========================================================================
-- EJECUCIÓN DE ESCENARIOS DE PRUEBA (APARTADO 5.2)
-- =========================================================================

-- ESCENARIO 1 (VÁLIDO): Lucas (id=2) participa en sesión 1 con rendimiento 8
BEGIN
    PR_REGISTRAR_PARTICIPACION(2, 1, DATE '2026-11-10', 8);
    DBMS_OUTPUT.PUT_LINE('Escenario 1 OK: Participación de Lucas registrada correctamente.');
END;
/

-- ESCENARIO 2 (ERROR R01/R03): Ana (id=3) no pagó noviembre
BEGIN
    PR_REGISTRAR_PARTICIPACION(3, 1, DATE '2026-11-10', 7);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Escenario 2 Rechazado Esperado -> ' || SQLERRM);
END;
/

-- ESCENARIO 3 (ERROR R02): Rendimiento 11 fuera de rango
BEGIN
    INSERT INTO Participaciones (id_jugador, id_sesion, fecha_acude, rendimiento)
    VALUES (2, 1, DATE '2026-11-10', 11);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Escenario 3 Rechazado Esperado -> ' || SQLERRM);
END;
/

-- ESCENARIO 4 (ERROR R04): Pablo (id=4, Cadete B) intenta entrenar con Alevín A (sesión 1)
BEGIN
    PR_REGISTRAR_PARTICIPACION(4, 1, DATE '2026-11-10', 9);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Escenario 4 Rechazado Esperado -> ' || SQLERRM);
END;
/
