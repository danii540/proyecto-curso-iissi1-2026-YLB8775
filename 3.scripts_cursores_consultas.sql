-- =========================================================================
-- 3. Consultas y cursores (MariaDB)
-- Academia de Fútbol "Gol & Formación"
-- =========================================================================


-- -------------------------------------------------------------------------
-- CONSULTA 1   (R.F.01, R.F.02)
-- Listar todos los jugadores con el grupo y la temporada de su equipo, el total de dinero que han pagado y su rendimiento medio.
-- -------------------------------------------------------------------------
SELECT u.nombre, e.grupo, e.temporada,
       IFNULL(SUM(p.importe), 0) AS totalPagado,
       FN_RENDIMIENTO_MEDIO(j.id) AS rendimientoMedio
FROM Jugadores j
JOIN Usuarios u ON j.id = u.id
LEFT JOIN Pertenencias pe ON j.id = pe.jugadorId
LEFT JOIN Equipos e ON pe.equipoId = e.id
LEFT JOIN Pagos p ON j.id = p.jugadorId
GROUP BY j.id, e.id
ORDER BY e.temporada DESC, e.grupo, u.nombre;


-- -------------------------------------------------------------------------
-- CONSULTA 2   (R.F.03, R.F.04)
-- Listar las sesiones de entrenamiento por orden de fecha, con el campo donde se realizan, su estado, el gestor que lo alquila y el equipo que entrena.
-- -------------------------------------------------------------------------
SELECT c.ubicacion AS campo, c.estado, u.nombre AS gestorResponsable,
       e.grupo AS equipo, s.fechaHoraInicio, s.fechaHoraFin
FROM SesionesEntrenamiento s
JOIN Campos c ON s.campoId = c.id
JOIN Usuarios u ON c.gestorId = u.id
JOIN Equipos e ON s.equipoId = e.id
ORDER BY s.fechaHoraInicio;


-- -------------------------------------------------------------------------
-- CONSULTA 3   (R.F.03, R.I.06)
-- ENUNCIADO: Listar las participaciones ordenadas por sesión, con el día de la
-- sesión, el equipo, el jugador, la fecha en que acudió y su rendimiento.
-- -------------------------------------------------------------------------
SELECT DATE(s.fechaHoraInicio) AS diaSesion, e.grupo AS equipo,
       u.nombre AS jugador, pa.fechaAcude, pa.rendimiento
FROM Participaciones pa
JOIN SesionesEntrenamiento s ON pa.sesionId = s.id
JOIN Equipos e ON s.equipoId = e.id
JOIN Usuarios u ON pa.jugadorId = u.id
ORDER BY s.fechaHoraInicio, e.grupo, u.nombre;


-- -------------------------------------------------------------------------
-- CONSULTA 4   (R.F.02, R.I.04)
-- Listar los equipos que tienen más de 2 jugadores, con su número de jugadores, ordenados de más a menos jugadores.
-- -------------------------------------------------------------------------
SELECT e.grupo, e.temporada, COUNT(*) AS numJugadores
FROM Equipos e
JOIN Pertenencias pe ON e.id = pe.equipoId
GROUP BY e.id, e.grupo, e.temporada
HAVING numJugadores > 2
ORDER BY numJugadores DESC;


-- -------------------------------------------------------------------------
-- PROCEDIMIENTO CON CURSOR pInformeMorosidad   (R.F.01, R.N.01)
-- Recorrer con un cursor los jugadores que pertenecen a algún equipo y no han pagado todavía el mes actual, y mostrar para cada uno su nombre, su equipo y su teléfono.
-- -------------------------------------------------------------------------
DELIMITER //
CREATE OR REPLACE PROCEDURE pInformeMorosidad ()
BEGIN
     DECLARE fin BOOLEAN DEFAULT FALSE;
     DECLARE nombreJugador VARCHAR(100);
     DECLARE telefonoJugador VARCHAR(20);
     DECLARE grupoEquipo VARCHAR(50);

     -- Cursor con los jugadores sin pago en el mes actual
     DECLARE cMorosos CURSOR FOR
          SELECT u.nombre, u.telefono, e.grupo
          FROM Jugadores j
          JOIN Usuarios u ON j.id = u.id
          JOIN Pertenencias pe ON j.id = pe.jugadorId
          JOIN Equipos e ON pe.equipoId = e.id
          WHERE FN_TIENE_PAGO_CORRIENTE(j.id, CURDATE()) = 0
          ORDER BY e.grupo, u.nombre;

     -- Cuando el cursor no tiene más filas, se marca el final
     DECLARE CONTINUE HANDLER FOR NOT FOUND SET fin = TRUE;

     DROP TEMPORARY TABLE IF EXISTS InformeMorosos;
     CREATE TEMPORARY TABLE InformeMorosos (linea VARCHAR(300));

     OPEN cMorosos;

     -- Se lee la primera fila
     FETCH cMorosos INTO nombreJugador, telefonoJugador, grupoEquipo;

     -- Mientras queden filas: se guarda la fila y se lee la siguiente
     WHILE NOT fin DO
          INSERT INTO InformeMorosos (linea)
          VALUES (CONCAT('Jugador: ', nombreJugador, ' | Equipo: ', grupoEquipo,
                         ' | Tel: ', telefonoJugador));

          FETCH cMorosos INTO nombreJugador, telefonoJugador, grupoEquipo;
     END WHILE;

     CLOSE cMorosos;

     SELECT linea AS jugadoresSinPagoMesActual FROM InformeMorosos;
     DROP TEMPORARY TABLE InformeMorosos;
END //
DELIMITER ;

CALL pInformeMorosidad();
