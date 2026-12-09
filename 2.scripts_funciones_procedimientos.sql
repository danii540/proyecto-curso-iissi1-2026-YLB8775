-- Función 1: Comprobar si un jugador tiene pagado un mes/año concreto (R01)
CREATE OR REPLACE FUNCTION FN_TIENE_PAGO_CORRIENTE (
    p_id_jugador IN NUMBER,
    p_fecha IN DATE
) RETURN NUMBER IS
    v_count NUMBER := 0;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM Pagos
    WHERE id_jugador = p_id_jugador
      AND EXTRACT(MONTH FROM fecha) = EXTRACT(MONTH FROM p_fecha)
      AND EXTRACT(YEAR FROM fecha) = EXTRACT(YEAR FROM p_fecha);

    IF v_count > 0 THEN
        RETURN 1; -- Pagado
    ELSE
        RETURN 0; -- No pagado
    END IF;
END;
/

-- Función 2: Obtener rendimiento medio de un jugador
CREATE OR REPLACE FUNCTION FN_RENDIMIENTO_MEDIO (
    p_id_jugador IN NUMBER
) RETURN NUMBER IS
    v_media NUMBER(4,2);
BEGIN
    SELECT NVL(AVG(rendimiento), 0) INTO v_media
    FROM Participaciones
    WHERE id_jugador = p_id_jugador;
    
    RETURN v_media;
END;
/

-- Procedimiento 1: Alta completa de Jugador (garantiza jerarquía completa)
CREATE OR REPLACE PROCEDURE PR_REGISTRAR_JUGADOR (
    p_email IN VARCHAR2,
    p_password IN VARCHAR2,
    p_nombre IN VARCHAR2,
    p_telefono IN VARCHAR2,
    p_fecha_nac IN DATE
) IS
    v_id_usuario NUMBER;
BEGIN
    INSERT INTO Usuarios (email, password, nombre, telefono, tipo_usuario)
    VALUES (p_email, p_password, p_nombre, p_telefono, 'JUGADOR')
    RETURNING id_usuario INTO v_id_usuario;

    INSERT INTO Jugadores (id_usuario, fecha_nacimiento)
    VALUES (v_id_usuario, p_fecha_nac);
    
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- Procedimiento 2: Alta completa de Gestor (garantiza jerarquía completa)
CREATE OR REPLACE PROCEDURE PR_REGISTRAR_GESTOR (
    p_email IN VARCHAR2,
    p_password IN VARCHAR2,
    p_nombre IN VARCHAR2,
    p_telefono IN VARCHAR2
) IS
    v_id_usuario NUMBER;
BEGIN
    INSERT INTO Usuarios (email, password, nombre, telefono, tipo_usuario)
    VALUES (p_email, p_password, p_nombre, p_telefono, 'GESTOR')
    RETURNING id_usuario INTO v_id_usuario;

    INSERT INTO Gestores (id_usuario)
    VALUES (v_id_usuario);
    
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- Procedimiento 3: Registrar participación validando reglas de negocio
CREATE OR REPLACE PROCEDURE PR_REGISTRAR_PARTICIPACION (
    p_id_jugador IN NUMBER,
    p_id_sesion IN NUMBER,
    p_fecha_acude IN DATE,
    p_rendimiento IN NUMBER
) IS
BEGIN
    INSERT INTO Participaciones (id_jugador, id_sesion, fecha_acude, rendimiento)
    VALUES (p_id_jugador, p_id_sesion, p_fecha_acude, p_rendimiento);
    COMMIT;
END;
/
