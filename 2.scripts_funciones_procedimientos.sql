
DELIMITER //

-- Función 1: ¿tiene el jugador algún pago en el mes y año de una fecha? (R01)
-- Devuelve 1 si lo tiene y 0 si no.
CREATE OR REPLACE FUNCTION FN_TIENE_PAGO_CORRIENTE (
    p_id_jugador INT,
    p_fecha DATE
) RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_count INT DEFAULT 0;

    SELECT COUNT(*) INTO v_count
    FROM Pagos
    WHERE id_jugador = p_id_jugador
      AND MONTH(fecha) = MONTH(p_fecha)
      AND YEAR(fecha) = YEAR(p_fecha);

    IF v_count > 0 THEN
        RETURN 1;
    END IF;
    RETURN 0;
END//

-- Función 2: rendimiento medio de un jugador (RF-01, RF-04)
CREATE OR REPLACE FUNCTION FN_RENDIMIENTO_MEDIO (
    p_id_jugador INT
) RETURNS DECIMAL(4,2)
READS SQL DATA
BEGIN
    DECLARE v_media DECIMAL(4,2);

    SELECT IFNULL(AVG(rendimiento), 0) INTO v_media
    FROM Participaciones
    WHERE id_jugador = p_id_jugador;

    RETURN v_media;
END//

-- Procedimiento 1: alta de Jugador (superclase + subclase en una sola transacción, R07)
-- La contraseña se guarda como hash SHA-256 (RNF-01).
CREATE OR REPLACE PROCEDURE PR_REGISTRAR_JUGADOR (
    p_email VARCHAR(100),
    p_password VARCHAR(255),
    p_nombre VARCHAR(100),
    p_telefono VARCHAR(20),
    p_fecha_nac DATE
)
BEGIN
    DECLARE v_id_usuario INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    INSERT INTO Usuarios (email, password, nombre, telefono, tipo_usuario)
    VALUES (p_email, SHA2(p_password, 256), p_nombre, p_telefono, 'JUGADOR');

    SET v_id_usuario = LAST_INSERT_ID();

    INSERT INTO Jugadores (id_usuario, fecha_nacimiento)
    VALUES (v_id_usuario, p_fecha_nac);
    COMMIT;
END//

-- Procedimiento 2: alta de Gestor (superclase + subclase en una sola transacción, R07)
CREATE OR REPLACE PROCEDURE PR_REGISTRAR_GESTOR (
    p_email VARCHAR(100),
    p_password VARCHAR(255),
    p_nombre VARCHAR(100),
    p_telefono VARCHAR(20)
)
BEGIN
    DECLARE v_id_usuario INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    INSERT INTO Usuarios (email, password, nombre, telefono, tipo_usuario)
    VALUES (p_email, SHA2(p_password, 256), p_nombre, p_telefono, 'GESTOR');

    SET v_id_usuario = LAST_INSERT_ID();

    INSERT INTO Gestores (id_usuario)
    VALUES (v_id_usuario);
    COMMIT;
END//

-- Procedimiento 3: registrar la participación de un jugador en una sesión.
-- R01, R03 y R09 los valida el trigger de Participaciones; R02, el CHECK.
CREATE OR REPLACE PROCEDURE PR_REGISTRAR_PARTICIPACION (
    p_id_jugador INT,
    p_id_sesion INT,
    p_fecha_acude DATE,
    p_rendimiento INT
)
BEGIN
    INSERT INTO Participaciones (id_jugador, id_sesion, fecha_acude, rendimiento)
    VALUES (p_id_jugador, p_id_sesion, p_fecha_acude, p_rendimiento);
END//
