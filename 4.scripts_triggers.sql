DELIMITER //

-- ---------------------------------------------------------------------
-- R07. Jerarquía Usuario {completa, disjunta}
-- ---------------------------------------------------------------------

-- Un usuario no puede cambiar de tipo (pasaría a estar en la subclase equivocada)
CREATE OR REPLACE TRIGGER TRG_TIPO_USUARIO_UPD
BEFORE UPDATE ON Usuarios
FOR EACH ROW
BEGIN
    IF NEW.tipo_usuario <> OLD.tipo_usuario THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R07: No se puede cambiar el tipo de un usuario.';
    END IF;
END//

-- Solo usuarios de tipo JUGADOR pueden estar en Jugadores
CREATE OR REPLACE TRIGGER TRG_DISJUNCION_JUGADOR_INS
BEFORE INSERT ON Jugadores
FOR EACH ROW
BEGIN
    DECLARE v_tipo VARCHAR(10);
    SET v_tipo = (SELECT tipo_usuario FROM Usuarios WHERE id_usuario = NEW.id_usuario);
    IF v_tipo <> 'JUGADOR' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R07: El usuario debe tener tipo_usuario = JUGADOR.';
    END IF;
END//

CREATE OR REPLACE TRIGGER TRG_DISJUNCION_JUGADOR_UPD
BEFORE UPDATE ON Jugadores
FOR EACH ROW
BEGIN
    DECLARE v_tipo VARCHAR(10);
    SET v_tipo = (SELECT tipo_usuario FROM Usuarios WHERE id_usuario = NEW.id_usuario);
    IF v_tipo <> 'JUGADOR' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R07: El usuario debe tener tipo_usuario = JUGADOR.';
    END IF;
END//

-- Solo usuarios de tipo GESTOR pueden estar en Gestores
CREATE OR REPLACE TRIGGER TRG_DISJUNCION_GESTOR_INS
BEFORE INSERT ON Gestores
FOR EACH ROW
BEGIN
    DECLARE v_tipo VARCHAR(10);
    SET v_tipo = (SELECT tipo_usuario FROM Usuarios WHERE id_usuario = NEW.id_usuario);
    IF v_tipo <> 'GESTOR' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R07: El usuario debe tener tipo_usuario = GESTOR.';
    END IF;
END//

CREATE OR REPLACE TRIGGER TRG_DISJUNCION_GESTOR_UPD
BEFORE UPDATE ON Gestores
FOR EACH ROW
BEGIN
    DECLARE v_tipo VARCHAR(10);
    SET v_tipo = (SELECT tipo_usuario FROM Usuarios WHERE id_usuario = NEW.id_usuario);
    IF v_tipo <> 'GESTOR' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R07: El usuario debe tener tipo_usuario = GESTOR.';
    END IF;
END//

-- ---------------------------------------------------------------------
-- R04. Máximo 25 jugadores por equipo (RN-04)
-- ---------------------------------------------------------------------
CREATE OR REPLACE TRIGGER TRG_MAX_JUGADORES_EQUIPO_INS
BEFORE INSERT ON Pertenece_Equipo
FOR EACH ROW
BEGIN
    DECLARE v_total INT;
    SET v_total = (SELECT COUNT(*) FROM Pertenece_Equipo WHERE id_equipo = NEW.id_equipo);
    IF v_total >= 25 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R04: El equipo ya tiene el máximo de 25 jugadores.';
    END IF;
END//

CREATE OR REPLACE TRIGGER TRG_MAX_JUGADORES_EQUIPO_UPD
BEFORE UPDATE ON Pertenece_Equipo
FOR EACH ROW
BEGIN
    DECLARE v_total INT;
    IF NEW.id_equipo <> OLD.id_equipo THEN
        SET v_total = (SELECT COUNT(*) FROM Pertenece_Equipo WHERE id_equipo = NEW.id_equipo);
        IF v_total >= 25 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R04: El equipo ya tiene el máximo de 25 jugadores.';
        END IF;
    END IF;
END//

-- ---------------------------------------------------------------------
-- Sesiones: R05 (campo activo, RN-05) y protección de R01/R03/R09
-- ---------------------------------------------------------------------
CREATE OR REPLACE TRIGGER TRG_SESION_INS
BEFORE INSERT ON Sesiones_Entrenamiento
FOR EACH ROW
BEGIN
    DECLARE v_estado VARCHAR(10);
    SET v_estado = (SELECT estado FROM Campos WHERE id_campo = NEW.id_campo);
    IF v_estado <> 'ACTIVO' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R05: No se puede programar una sesión en un campo INACTIVO.';
    END IF;
END//

CREATE OR REPLACE TRIGGER TRG_SESION_UPD
BEFORE UPDATE ON Sesiones_Entrenamiento
FOR EACH ROW
BEGIN
    DECLARE v_estado VARCHAR(10);
    DECLARE v_num_part INT;

    IF NEW.id_campo <> OLD.id_campo THEN
        SET v_estado = (SELECT estado FROM Campos WHERE id_campo = NEW.id_campo);
        IF v_estado <> 'ACTIVO' THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R05: No se puede programar una sesión en un campo INACTIVO.';
        END IF;
    END IF;

    -- Si la sesión ya tiene participaciones, cambiar su equipo o su día
    -- podría dejar participaciones que incumplen R01, R03 o R09.
    IF NEW.id_equipo <> OLD.id_equipo
       OR DATE(NEW.fecha_hora_inicio) <> DATE(OLD.fecha_hora_inicio) THEN
        SET v_num_part = (SELECT COUNT(*) FROM Participaciones WHERE id_sesion = NEW.id_sesion);
        IF v_num_part > 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede cambiar el equipo o el día de una sesión con participaciones registradas.';
        END IF;
    END IF;
END//

-- ---------------------------------------------------------------------
-- Participaciones: R09 (fecha de asistencia), R03 (pertenencia), R01 (pago)
-- ---------------------------------------------------------------------
CREATE OR REPLACE TRIGGER TRG_VALIDAR_PARTICIPACION_INS
BEFORE INSERT ON Participaciones
FOR EACH ROW
BEGIN
    DECLARE v_id_equipo INT;
    DECLARE v_fecha_sesion DATE;
    DECLARE v_pertenece INT;

    SELECT id_equipo, DATE(fecha_hora_inicio)
    INTO v_id_equipo, v_fecha_sesion
    FROM Sesiones_Entrenamiento
    WHERE id_sesion = NEW.id_sesion;

    -- R09: la fecha de asistencia es el día de la sesión
    IF NEW.fecha_acude <> v_fecha_sesion THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R09: La fecha de asistencia debe coincidir con el día de la sesión.';
    END IF;

    -- R03: el jugador pertenece al equipo de la sesión
    SET v_pertenece = (SELECT COUNT(*) FROM Pertenece_Equipo
                       WHERE id_jugador = NEW.id_jugador AND id_equipo = v_id_equipo);
    IF v_pertenece = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R03: El jugador no pertenece al equipo de esta sesión de entrenamiento.';
    END IF;

    -- R01: el jugador tiene pagado el mes de la sesión
    IF FN_TIENE_PAGO_CORRIENTE(NEW.id_jugador, v_fecha_sesion) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R01: El jugador no tiene pagado el mes de la sesión.';
    END IF;
END//

CREATE OR REPLACE TRIGGER TRG_VALIDAR_PARTICIPACION_UPD
BEFORE UPDATE ON Participaciones
FOR EACH ROW
BEGIN
    DECLARE v_id_equipo INT;
    DECLARE v_fecha_sesion DATE;
    DECLARE v_pertenece INT;

    SELECT id_equipo, DATE(fecha_hora_inicio)
    INTO v_id_equipo, v_fecha_sesion
    FROM Sesiones_Entrenamiento
    WHERE id_sesion = NEW.id_sesion;

    IF NEW.fecha_acude <> v_fecha_sesion THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R09: La fecha de asistencia debe coincidir con el día de la sesión.';
    END IF;

    SET v_pertenece = (SELECT COUNT(*) FROM Pertenece_Equipo
                       WHERE id_jugador = NEW.id_jugador AND id_equipo = v_id_equipo);
    IF v_pertenece = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R03: El jugador no pertenece al equipo de esta sesión de entrenamiento.';
    END IF;

    IF FN_TIENE_PAGO_CORRIENTE(NEW.id_jugador, v_fecha_sesion) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R01: El jugador no tiene pagado el mes de la sesión.';
    END IF;
END//
