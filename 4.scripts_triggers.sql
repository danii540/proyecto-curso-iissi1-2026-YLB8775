-- =========================================================================
-- 4. Triggers
-- Academia de Fútbol "Gol & Formación"
-- =========================================================================


-- -------------------------------------------------------------------------
-- TRIGGER tCambioTipoUsuario   (R07, R.I.01)
-- No permitir cambiar el tipo (JUGADOR o GESTOR) de un usuario que ya está registrado.
-- -------------------------------------------------------------------------
DELIMITER //
CREATE OR REPLACE TRIGGER tCambioTipoUsuario BEFORE UPDATE ON Usuarios
FOR EACH ROW
BEGIN

    IF (NOT (old.tipoUsuario <=> new.tipoUsuario)) THEN
    	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
	'R07: No se puede cambiar el tipo de un usuario.';
    END IF;
END //
DELIMITER ;


-- -------------------------------------------------------------------------
-- TRIGGER tDisjuncionJugador   (R07, R.I.01)
-- No permitir añadir a la tabla Jugadores un usuario que no sea de tipo JUGADOR.
-- -------------------------------------------------------------------------
DELIMITER //
CREATE OR REPLACE TRIGGER tDisjuncionJugador BEFORE INSERT ON Jugadores
FOR EACH ROW
BEGIN

   DECLARE tipoDeUsuario VARCHAR(10);
   SET tipoDeUsuario = (SELECT tipoUsuario FROM Usuarios WHERE id=new.id);

    IF (tipoDeUsuario <> 'JUGADOR') THEN
    	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
	'R07: El usuario debe ser de tipo JUGADOR.';
    END IF;
END //
DELIMITER ;


-- -------------------------------------------------------------------------
-- TRIGGER tDisjuncionJugadorB   (R07, R.I.01)
-- No permitir modificar una fila de Jugadores para que apunte a un usuario que no sea de tipo JUGADOR.
-- -------------------------------------------------------------------------
DELIMITER //
CREATE OR REPLACE TRIGGER tDisjuncionJugadorB BEFORE UPDATE ON Jugadores
FOR EACH ROW
BEGIN

   DECLARE tipoDeUsuario VARCHAR(10);
   SET tipoDeUsuario = (SELECT tipoUsuario FROM Usuarios WHERE id=new.id);

    IF (tipoDeUsuario <> 'JUGADOR' AND NOT (old.id <=> new.id)) THEN
    	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
	'R07: El usuario debe ser de tipo JUGADOR.';
    END IF;
END //
DELIMITER ;


-- -------------------------------------------------------------------------
-- TRIGGER tDisjuncionGestor   (R07, R.I.01)
-- No permitir añadir a la tabla Gestores un usuario que no sea de tipo GESTOR.
-- -------------------------------------------------------------------------
DELIMITER //
CREATE OR REPLACE TRIGGER tDisjuncionGestor BEFORE INSERT ON Gestores
FOR EACH ROW
BEGIN

   DECLARE tipoDeUsuario VARCHAR(10);
   SET tipoDeUsuario = (SELECT tipoUsuario FROM Usuarios WHERE id=new.id);

    IF (tipoDeUsuario <> 'GESTOR') THEN
    	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
	'R07: El usuario debe ser de tipo GESTOR.';
    END IF;
END //
DELIMITER ;


-- -------------------------------------------------------------------------
-- TRIGGER tDisjuncionGestorB   (R07, R.I.01)
-- No permitir modificar una fila de Gestores para que apunte a un usuario que no sea de tipo GESTOR.
-- -------------------------------------------------------------------------
DELIMITER //
CREATE OR REPLACE TRIGGER tDisjuncionGestorB BEFORE UPDATE ON Gestores
FOR EACH ROW
BEGIN

   DECLARE tipoDeUsuario VARCHAR(10);
   SET tipoDeUsuario = (SELECT tipoUsuario FROM Usuarios WHERE id=new.id);

    IF (tipoDeUsuario <> 'GESTOR' AND NOT (old.id <=> new.id)) THEN
    	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
	'R07: El usuario debe ser de tipo GESTOR.';
    END IF;
END //
DELIMITER ;


-- -------------------------------------------------------------------------
-- TRIGGER tMaxJugadoresEquipo   (R04, R.I.04, R.F.02)
-- No permitir añadir un jugador a un equipo que ya tiene 25 jugadores.
-- -------------------------------------------------------------------------
DELIMITER //
CREATE OR REPLACE TRIGGER tMaxJugadoresEquipo BEFORE INSERT ON Pertenencias
FOR EACH ROW
BEGIN

   DECLARE numJugadores INT;
   SET numJugadores = (SELECT COUNT(*) FROM Pertenencias WHERE equipoId=new.equipoId);

    IF (numJugadores >= 25) THEN
    	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
	'R04: El equipo ya tiene el máximo de 25 jugadores.';
    END IF;
END //
DELIMITER ;


-- -------------------------------------------------------------------------
-- TRIGGER tMaxJugadoresEquipoB   (R04, R.I.04, R.F.02)
-- No permitir mover a un jugador desde otro equipo a un equipo que ya tiene 25 jugadores.
-- -------------------------------------------------------------------------
DELIMITER //
CREATE OR REPLACE TRIGGER tMaxJugadoresEquipoB BEFORE UPDATE ON Pertenencias
FOR EACH ROW
BEGIN

   DECLARE numJugadores INT;
   SET numJugadores = (SELECT COUNT(*) FROM Pertenencias WHERE equipoId=new.equipoId);

    IF (numJugadores >= 25 AND NOT (old.equipoId <=> new.equipoId)) THEN
    	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
	'R04: El equipo ya tiene el máximo de 25 jugadores.';
    END IF;
END //
DELIMITER ;


-- -------------------------------------------------------------------------
-- TRIGGER tCampoActivo   (R05, R.I.08, R.F.04)
-- No permitir programar una sesión de entrenamiento en un campo que esté inactivo.
-- -------------------------------------------------------------------------
DELIMITER //
CREATE OR REPLACE TRIGGER tCampoActivo BEFORE INSERT ON SesionesEntrenamiento
FOR EACH ROW
BEGIN

   DECLARE estadoCampo VARCHAR(10);
   SET estadoCampo = (SELECT estado FROM Campos WHERE id=new.campoId);

    IF (estadoCampo <> 'ACTIVO') THEN
    	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
	'R05: No se puede programar una sesión en un campo INACTIVO.';
    END IF;
END //
DELIMITER ;


-- -------------------------------------------------------------------------
-- TRIGGER tCampoActivoB   (R05, R.I.08, R.F.04)
-- No permitir cambiar una sesión de entrenamiento a un campo que esté inactivo.
-- -------------------------------------------------------------------------
DELIMITER //
CREATE OR REPLACE TRIGGER tCampoActivoB BEFORE UPDATE ON SesionesEntrenamiento
FOR EACH ROW
BEGIN

   DECLARE estadoCampo VARCHAR(10);
   SET estadoCampo = (SELECT estado FROM Campos WHERE id=new.campoId);

    IF (estadoCampo <> 'ACTIVO' AND NOT (old.campoId <=> new.campoId)) THEN
    	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
	'R05: No se puede programar una sesión en un campo INACTIVO.';
    END IF;
END //
DELIMITER ;


-- -------------------------------------------------------------------------
-- TRIGGER tSesionConParticipaciones   (protege R01, R03 y R09)
-- No permitir cambiar el equipo o el día de una sesión de entrenamiento que ya tiene participaciones registradas.
-- -------------------------------------------------------------------------
DELIMITER //
CREATE OR REPLACE TRIGGER tSesionConParticipaciones BEFORE UPDATE ON SesionesEntrenamiento
FOR EACH ROW
BEGIN

   DECLARE numParticipaciones INT;
   SET numParticipaciones = (SELECT COUNT(*) FROM Participaciones WHERE sesionId=new.id);

    IF (numParticipaciones > 0 AND (NOT (old.equipoId <=> new.equipoId)
        OR DATE(old.fechaHoraInicio) <> DATE(new.fechaHoraInicio))) THEN
    	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
	'No se puede cambiar el equipo o el día de una sesión con participaciones registradas.';
    END IF;
END //
DELIMITER ;


-- -------------------------------------------------------------------------
-- TRIGGER tFechaAcude   (R09, R.I.06)
-- No permitir registrar una participación cuya fecha de asistencia no sea el día de la sesión.
-- -------------------------------------------------------------------------
DELIMITER //
CREATE OR REPLACE TRIGGER tFechaAcude BEFORE INSERT ON Participaciones
FOR EACH ROW
BEGIN

   DECLARE fechaSesion DATE;
   SET fechaSesion = (SELECT DATE(fechaHoraInicio) FROM SesionesEntrenamiento WHERE id=new.sesionId);

    IF (new.fechaAcude <> fechaSesion) THEN
    	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
	'R09: La fecha de asistencia debe coincidir con el día de la sesión.';
    END IF;
END //
DELIMITER ;


-- -------------------------------------------------------------------------
-- TRIGGER tFechaAcudeB   (R09, R.I.06)
-- No permitir modificar una participación para que su fecha de asistencia no sea el día de la sesión.
-- -------------------------------------------------------------------------
DELIMITER //
CREATE OR REPLACE TRIGGER tFechaAcudeB BEFORE UPDATE ON Participaciones
FOR EACH ROW
BEGIN

   DECLARE fechaSesion DATE;
   SET fechaSesion = (SELECT DATE(fechaHoraInicio) FROM SesionesEntrenamiento WHERE id=new.sesionId);

    IF (new.fechaAcude <> fechaSesion) THEN
    	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
	'R09: La fecha de asistencia debe coincidir con el día de la sesión.';
    END IF;
END //
DELIMITER ;


-- -------------------------------------------------------------------------
-- TRIGGER tJugadorDelEquipo   (R03, R.N.04)
-- No permitir registrar la participación de un jugador en una sesión de un equipo al que no pertenece.
-- -------------------------------------------------------------------------
DELIMITER //
CREATE OR REPLACE TRIGGER tJugadorDelEquipo BEFORE INSERT ON Participaciones
FOR EACH ROW
BEGIN

   DECLARE equipoSesion INT;
   DECLARE numPertenencias INT;
   SET equipoSesion = (SELECT equipoId FROM SesionesEntrenamiento WHERE id=new.sesionId);
   SET numPertenencias = (SELECT COUNT(*) FROM Pertenencias WHERE jugadorId=new.jugadorId AND equipoId=equipoSesion);

    IF (numPertenencias = 0) THEN
    	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
	'R03: El jugador no pertenece al equipo de esta sesión de entrenamiento.';
    END IF;
END //
DELIMITER ;


-- -------------------------------------------------------------------------
-- TRIGGER tJugadorDelEquipoB   (R03, R.N.04)
-- No permitir modificar una participación para que el jugador quede en una sesión de un equipo al que no pertenece.
-- -------------------------------------------------------------------------
DELIMITER //
CREATE OR REPLACE TRIGGER tJugadorDelEquipoB BEFORE UPDATE ON Participaciones
FOR EACH ROW
BEGIN

   DECLARE equipoSesion INT;
   DECLARE numPertenencias INT;
   SET equipoSesion = (SELECT equipoId FROM SesionesEntrenamiento WHERE id=new.sesionId);
   SET numPertenencias = (SELECT COUNT(*) FROM Pertenencias WHERE jugadorId=new.jugadorId AND equipoId=equipoSesion);

    IF (numPertenencias = 0) THEN
    	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
	'R03: El jugador no pertenece al equipo de esta sesión de entrenamiento.';
    END IF;
END //
DELIMITER ;


-- -------------------------------------------------------------------------
-- TRIGGER tPagoDelMes   (R01, R.N.01, R.N.03)
-- No permitir registrar la participación de un jugador que no tiene ningún pago en el mes de la sesión.
-- -------------------------------------------------------------------------
DELIMITER //
CREATE OR REPLACE TRIGGER tPagoDelMes BEFORE INSERT ON Participaciones
FOR EACH ROW
BEGIN

   DECLARE fechaSesion DATE;
   SET fechaSesion = (SELECT DATE(fechaHoraInicio) FROM SesionesEntrenamiento WHERE id=new.sesionId);

    IF (FN_TIENE_PAGO_CORRIENTE(new.jugadorId, fechaSesion) = 0) THEN
    	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
	'R01: El jugador no tiene pagado el mes de la sesión.';
    END IF;
END //
DELIMITER ;


-- -------------------------------------------------------------------------
-- TRIGGER tPagoDelMesB   (R01, R.N.01, R.N.03)
-- No permitir modificar una participación para que quede en una sesión de un mes que el jugador no tiene pagado.
-- -------------------------------------------------------------------------
DELIMITER //
CREATE OR REPLACE TRIGGER tPagoDelMesB BEFORE UPDATE ON Participaciones
FOR EACH ROW
BEGIN

   DECLARE fechaSesion DATE;
   SET fechaSesion = (SELECT DATE(fechaHoraInicio) FROM SesionesEntrenamiento WHERE id=new.sesionId);

    IF (FN_TIENE_PAGO_CORRIENTE(new.jugadorId, fechaSesion) = 0) THEN
    	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
	'R01: El jugador no tiene pagado el mes de la sesión.';
    END IF;
END //
DELIMITER ;
