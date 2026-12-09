-- Trigger 1 y 2: Garantizar especialización disjunta en Jugadores y Gestores (R07)
CREATE OR REPLACE TRIGGER TRG_DISJUNCION_JUGADOR
BEFORE INSERT OR UPDATE ON Jugadores
FOR EACH ROW
DECLARE
    v_tipo VARCHAR2(10);
BEGIN
    SELECT tipo_usuario INTO v_tipo FROM Usuarios WHERE id_usuario = :NEW.id_usuario;
    IF v_tipo <> 'JUGADOR' THEN
        RAISE_APPLICATION_ERROR(-20001, 'R07: El usuario debe tener tipo_usuario = JUGADOR.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_DISJUNCION_GESTOR
BEFORE INSERT OR UPDATE ON Gestores
FOR EACH ROW
DECLARE
    v_tipo VARCHAR2(10);
BEGIN
    SELECT tipo_usuario INTO v_tipo FROM Usuarios WHERE id_usuario = :NEW.id_usuario;
    IF v_tipo <> 'GESTOR' THEN
        RAISE_APPLICATION_ERROR(-20002, 'R07: El usuario debe tener tipo_usuario = GESTOR.');
    END IF;
END;
/

-- Trigger 3: Máximo 25 jugadores por equipo (R05)
CREATE OR REPLACE TRIGGER TRG_MAX_JUGADORES_EQUIPO
BEFORE INSERT ON Pertenece_Equipo
FOR EACH ROW
DECLARE
    v_total NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_total
    FROM Pertenece_Equipo
    WHERE id_equipo = :NEW.id_equipo;

    IF v_total >= 25 THEN
        RAISE_APPLICATION_ERROR(-20003, 'R05: El equipo ya ha alcanzado el límite máximo de 25 jugadores.');
    END IF;
END;
/

-- Trigger 4: Validar que el campo esté ACTIVO al crear/modificar sesión
CREATE OR REPLACE TRIGGER TRG_CAMPO_ACTIVO
BEFORE INSERT OR UPDATE OF id_campo ON Sesiones_Entrenamiento
FOR EACH ROW
DECLARE
    v_estado VARCHAR2(10);
BEGIN
    SELECT estado INTO v_estado FROM Campos WHERE id_campo = :NEW.id_campo;
    IF v_estado <> 'ACTIVO' THEN
        RAISE_APPLICATION_ERROR(-20004, 'No se puede programar una sesión en un campo INACTIVO.');
    END IF;
END;
/

-- Trigger 5: Validar R01, R03 (pago mensual corriente) y R04 (pertenencia al equipo)
CREATE OR REPLACE TRIGGER TRG_VALIDAR_PARTICIPACION
BEFORE INSERT OR UPDATE ON Participaciones
FOR EACH ROW
DECLARE
    v_id_equipo NUMBER;
    v_fecha_sesion DATE;
    v_pertenece NUMBER;
BEGIN
    -- Obtener equipo y fecha de la sesión
    SELECT id_equipo, TRUNC(fecha_hora_inicio)
    INTO v_id_equipo, v_fecha_sesion
    FROM Sesiones_Entrenamiento
    WHERE id_sesion = :NEW.id_sesion;

    -- Comprobar R04: El jugador pertenece al equipo de la sesión
    SELECT COUNT(*) INTO v_pertenece
    FROM Pertenece_Equipo
    WHERE id_jugador = :NEW.id_jugador
      AND id_equipo = v_id_equipo;

    IF v_pertenece = 0 THEN
        RAISE_APPLICATION_ERROR(-20005, 'R04: El jugador no pertenece al equipo de esta sesión de entrenamiento.');
    END IF;

    -- Comprobar R01 y R03: Pago corriente en el mes de asistencia/sesión
    IF FN_TIENE_PAGO_CORRIENTE(:NEW.id_jugador, :NEW.fecha_acude) = 0 OR
       FN_TIENE_PAGO_CORRIENTE(:NEW.id_jugador, v_fecha_sesion) = 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'R01/R03: El jugador no tiene el pago mensual corriente para participar.');
    END IF;
END;
/
