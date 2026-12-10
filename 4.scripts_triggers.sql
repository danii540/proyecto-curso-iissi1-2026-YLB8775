-- =========================================================================
-- 4. Triggers (MariaDB)
-- =========================================================================

DELIMITER //

-- -------------------------------------------------------------------------
-- TRIGGER TRG_TIPO_USUARIO_UPD   (R07, R.I.01)
-- ENUNCIADO: No permitir cambiar el tipo (JUGADOR o GESTOR) de un usuario
-- que ya está registrado.
-- -------------------------------------------------------------------------
CREATE OR REPLACE TRIGGER TRG_TIPO_USUARIO_UPD
BEFORE UPDATE ON Usuarios
FOR EACH ROW
BEGIN
    IF NEW.tipo_usuario <> OLD.tipo_usuario THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R07: No se puede cambiar el tipo de un usuario.';
    END IF;
END//

-- -------------------------------------------------------------------------
-- TRIGGER TRG_DISJUNCION_JUGADOR_INS   (R07, R.I.01)
-- ENUNCIADO: No permitir añadir a la tabla Jugadores un usuario que no sea de
-- tipo JUGADOR.
-- -------------------------------------------------------------------------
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

-- -------------------------------------------------------------------------
-- TRIGGER TRG_DISJUNCION_JUGADOR_UPD   (R07, R.I.01)
-- ENUNCIADO: No permitir modificar una fila de Jugadores para que apunte a un
-- usuario que no sea de tipo JUGADOR.
-- -------------------------------------------------------------------------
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

-- -------------------------------------------------------------------------
-- TRIGGER TRG_DISJUNCION_GESTOR_INS   (R07, R.I.01)
-- ENUNCIADO: No permitir añadir a la tabla Gestores un usuario que no sea de
-- tipo GESTOR.
-- -------------------------------------------------------------------------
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

-- -------------------------------------------------------------------------
-- TRIGGER TRG_DISJUNCION_GESTOR_UPD   (R07, R.I.01)
-- ENUNCIADO: No permitir modificar una fila de Gestores para que apunte a un
-- usuario que no sea de tipo GESTOR.
-- -------------------------------------------------------------------------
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

-- -------------------------------------------------------------------------
-- TRIGGER TRG_MAX_JUGADORES_EQUIPO_INS   (R04, R.I.04, R.F.02)
-- ENUNCIADO: No permitir añadir un jugador a un equipo que ya tiene 25
-- jugadores.
-- -------------------------------------------------------------------------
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

-- -------------------------------------------------------------------------
-- TRIGGER TRG_MAX_JUGADORES_EQUIPO_UPD   (R04, R.I.04, R.F.02)
-- ENUNCIADO: No permitir mover a un jugador desde otro equipo a un equipo que
-- ya tiene 25 jugadores.
-- -------------------------------------------------------------------------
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

-- -------------------------------------------------------------------------
-- TRIGGER TRG_SESION_INS   (R05, R.I.08, R.F.04)
-- ENUNCIADO: No permitir programar una sesión de entrenamiento en un campo
-- que esté inactivo.
-- -------------------------------------------------------------------------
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

-- -------------------------------------------------------------------------
-- TRIGGER TRG_SESION_UPD   (R05; protege R01, R03 y R09)
-- ENUNCIADO: Al modificar una sesión, no permitir cambiarla a un campo
-- inactivo, ni cambiar su equipo o su día si ya tiene participaciones.
-- -------------------------------------------------------------------------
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

    -- Cambiar el equipo o el día de una sesión con participaciones podría dejar
    -- participaciones que incumplen R01, R03 o R09.
    IF NEW.id_equipo <> OLD.id_equipo
       OR DATE(NEW.fecha_hora_inicio) <> DATE(OLD.fecha_hora_inicio) THEN
        SET v_num_part = (SELECT COUNT(*) FROM Participaciones WHERE id_sesion = NEW.id_sesion);
        IF v_num_part > 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede cambiar el equipo o el día de una sesión con participaciones registradas.';
        END IF;
    END IF;
END//

-- -------------------------------------------------------------------------
-- TRIGGER TRG_VALIDAR_PARTICIPACION_INS   (R01, R03, R09; R.N.01, R.N.03, R.N.04)
-- ENUNCIADO: No permitir registrar una participación si la fecha de asistencia
-- no es el día de la sesión, si el jugador no pertenece al equipo de la sesión
-- o si no tiene pagado el mes de la sesión.
-- -------------------------------------------------------------------------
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

    -- R03 (R.N.04): el jugador pertenece al equipo de la sesión
    SET v_pertenece = (SELECT COUNT(*) FROM Pertenece_Equipo
                       WHERE id_jugador = NEW.id_jugador AND id_equipo = v_id_equipo);
    IF v_pertenece = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R03: El jugador no pertenece al equipo de esta sesión de entrenamiento.';
    END IF;

    -- R01 (R.N.01 y R.N.03): el jugador tiene pagado el mes de la sesión
    IF FN_TIENE_PAGO_CORRIENTE(NEW.id_jugador, v_fecha_sesion) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R01: El jugador no tiene pagado el mes de la sesión.';
    END IF;
END//

-- -------------------------------------------------------------------------
-- TRIGGER TRG_VALIDAR_PARTICIPACION_UPD   (R01, R03, R09; R.N.01, R.N.03, R.N.04)
-- ENUNCIADO: Al modificar una participación, comprobar de nuevo que la fecha
-- de asistencia es el día de la sesión, que el jugador es del equipo de la
-- sesión y que tiene pagado el mes de la sesión.
-- -------------------------------------------------------------------------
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

DELIMITER ;
