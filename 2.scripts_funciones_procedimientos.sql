-- =========================================================================
-- 2. Funciones y procedimientos (MariaDB)
-- Academia de Fútbol "Gol & Formación"
-- =========================================================================

DELIMITER //

-- -------------------------------------------------------------------------
-- FUNCIÓN FN_TIENE_PAGO_CORRIENTE   (R01, R.N.01, R.N.03, R.F.01)
-- ENUNCIADO: Dado un jugador y una fecha, devolver 1 si el jugador tiene algún
-- pago en el mismo mes y año de esa fecha, y 0 si no lo tiene.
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
    WHERE id_jugador = p_id_jugador
      AND MONTH(fecha) = MONTH(p_fecha)
      AND YEAR(fecha) = YEAR(p_fecha);

    IF v_count > 0 THEN
        RETURN 1;
    END IF;
    RETURN 0;
END//

-- -------------------------------------------------------------------------
-- FUNCIÓN FN_RENDIMIENTO_MEDIO   (R.F.03, R.I.06)
-- ENUNCIADO: Dado un jugador, devolver la media del rendimiento de todas sus
-- participaciones, o 0 si todavía no ha participado en ninguna sesión.
-- -------------------------------------------------------------------------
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

-- -------------------------------------------------------------------------
-- PROCEDIMIENTO PR_REGISTRAR_JUGADOR   (R07, R.I.01, R.I.02, R.N.F. 01)
-- ENUNCIADO: Dar de alta a un jugador con sus datos de usuario y su fecha de
-- nacimiento, creándolo a la vez como Usuario y como Jugador (o no creando
-- nada si algo falla) y guardando su contraseña cifrada.
-- -------------------------------------------------------------------------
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

-- -------------------------------------------------------------------------
-- PROCEDIMIENTO PR_REGISTRAR_GESTOR   (R07, R.I.01, R.I.03, R.N.F. 01)
-- ENUNCIADO: Dar de alta a un gestor con sus datos de usuario, creándolo a la
-- vez como Usuario y como Gestor (o no creando nada si algo falla) y
-- guardando su contraseña cifrada.
-- -------------------------------------------------------------------------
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

-- -------------------------------------------------------------------------
-- PROCEDIMIENTO PR_REGISTRAR_PARTICIPACION   (R.F.03, R.I.06)
-- ENUNCIADO: Registrar que un jugador acude a una sesión de entrenamiento en
-- una fecha y con un rendimiento. Las reglas R01, R03 y R09 las comprueba el
-- trigger de Participaciones y R02, el CHECK de la tabla.
-- -------------------------------------------------------------------------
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

DELIMITER ;
