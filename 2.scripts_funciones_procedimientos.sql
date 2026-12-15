-- =========================================================================
-- 2. Funciones y procedimientos (MariaDB)
-- Academia de Fútbol "Gol & Formación"
-- =========================================================================

DELIMITER //

-- -------------------------------------------------------------------------
-- FUNCIÓN FN_TIENE_PAGO_CORRIENTE   (R01, R.N.01, R.N.03, R.F.01)
-- Dado un jugador y una fecha, devolver 1 si el jugador tiene algún pago en el mismo mes y año de esa fecha, y 0 si no lo tiene.
-- -------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION FN_TIENE_PAGO_CORRIENTE (
    p_id_jugador INT,
    p_fecha DATE
) RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_count INT DEFAULT 0;

    SELECT COUNT(*) INTO v_count
    FROM Pagos
    WHERE jugadorId = p_id_jugador
      AND MONTH(fecha) = MONTH(p_fecha)
      AND YEAR(fecha) = YEAR(p_fecha);

    IF v_count > 0 THEN
        RETURN 1;
    END IF;
    RETURN 0;
END//

-- -------------------------------------------------------------------------
-- FUNCIÓN FN_RENDIMIENTO_MEDIO   (R.F.03, R.I.06)
-- Dado un jugador, devolver la media del rendimiento de todas sus participaciones, o 0 si todavía no ha participado en ninguna sesión.
-- -------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION FN_RENDIMIENTO_MEDIO (
    p_id_jugador INT
) RETURNS DECIMAL(4,2)
READS SQL DATA
BEGIN
    DECLARE v_media DECIMAL(4,2);

    SELECT IFNULL(AVG(rendimiento), 0) INTO v_media
    FROM Participaciones
    WHERE jugadorId = p_id_jugador;

    RETURN v_media;
END//

DELIMITER ;

-- -------------------------------------------------------------------------
-- PROCEDIMIENTO pRegistrarJugador   (R07, R.I.01, R.I.02, R.N.F. 01)
-- Dar de alta a un jugador con sus datos de usuario y su fecha de nacimiento, creándolo a la vez como Usuario y como Jugador (o no creando nada si algo falla) y guardando su contraseña cifrada.
-- -------------------------------------------------------------------------
DELIMITER //
CREATE OR REPLACE PROCEDURE pRegistrarJugador (emailUsuario VARCHAR(100), contrasenaUsuario VARCHAR(255),
	nombreUsuario VARCHAR(100), telefonoUsuario VARCHAR(20), fechaDeNacimiento DATE)
BEGIN
     DECLARE numUsuarios INT;

     -- Manejo de errores: si algo falla, se deshace todo
     DECLARE EXIT HANDLER FOR SQLEXCEPTION
     BEGIN
          ROLLBACK;
          RESIGNAL;
     END;

     SET numUsuarios = (SELECT COUNT(*) FROM Usuarios WHERE email=emailUsuario);

     IF(numUsuarios > 0) THEN
         SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
	'Ya existe un usuario con este email';
     END IF;

     START TRANSACTION;

     INSERT INTO Usuarios (email, contrasena, nombre, telefono, tipoUsuario)
     VALUES (emailUsuario, SHA2(contrasenaUsuario, 256), nombreUsuario, telefonoUsuario, 'JUGADOR');

     INSERT INTO Jugadores (id, fechaNacimiento)
     VALUES (LAST_INSERT_ID(), fechaDeNacimiento);

     COMMIT;
END //
DELIMITER ;


-- -------------------------------------------------------------------------
-- PROCEDIMIENTO pRegistrarGestor   (R07, R.I.01, R.I.03, R.N.F. 01)
-- Dar de alta a un gestor con sus datos de usuario, creándolo a la vez como Usuario y como Gestor (o no creando nada si algo falla) y guardando su contraseña cifrada.
-- -------------------------------------------------------------------------
DELIMITER //
CREATE OR REPLACE PROCEDURE pRegistrarGestor (emailUsuario VARCHAR(100), contrasenaUsuario VARCHAR(255),
	nombreUsuario VARCHAR(100), telefonoUsuario VARCHAR(20))
BEGIN
     DECLARE numUsuarios INT;

     -- Manejo de errores: si algo falla, se deshace todo
     DECLARE EXIT HANDLER FOR SQLEXCEPTION
     BEGIN
          ROLLBACK;
          RESIGNAL;
     END;

     SET numUsuarios = (SELECT COUNT(*) FROM Usuarios WHERE email=emailUsuario);

     IF(numUsuarios > 0) THEN
         SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
	'Ya existe un usuario con este email';
     END IF;

     START TRANSACTION;

     INSERT INTO Usuarios (email, contrasena, nombre, telefono, tipoUsuario)
     VALUES (emailUsuario, SHA2(contrasenaUsuario, 256), nombreUsuario, telefonoUsuario, 'GESTOR');

     INSERT INTO Gestores (id)
     VALUES (LAST_INSERT_ID());

     COMMIT;
END //
DELIMITER ;


-- -------------------------------------------------------------------------
-- PROCEDIMIENTO pRegistrarParticipacion   (R.F.03, R.I.06)
-- Registrar que un jugador acude a una sesión de entrenamiento en una fecha y con un rendimiento, comprobando antes que existen el jugador y la sesión. Las reglas R01, R03 y R09 las comprueba el trigger de Participaciones y R02, el CHECK de la tabla.
-- -------------------------------------------------------------------------
DELIMITER //
CREATE OR REPLACE PROCEDURE pRegistrarParticipacion (idDeJugador INT, idDeSesion INT,
	fechaDeAcude DATE, rendimientoSesion INT)
BEGIN
     DECLARE numJugadores INT;
     DECLARE numSesiones INT;

     SET numJugadores = (SELECT COUNT(*) FROM Jugadores WHERE id=idDeJugador);

     IF(numJugadores = 0) THEN
         SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
	'No existe ningún jugador con este ID';
     END IF;

     SET numSesiones = (SELECT COUNT(*) FROM SesionesEntrenamiento WHERE id=idDeSesion);

     IF(numSesiones = 0) THEN
         SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
	'No existe ninguna sesión de entrenamiento con este ID';
     END IF;

     INSERT INTO Participaciones (fechaAcude, rendimiento, jugadorId, sesionId)
     VALUES (fechaDeAcude, rendimientoSesion, idDeJugador, idDeSesion);
END //
DELIMITER ;
