SET SERVEROUTPUT ON;

-- Consulta 1: Listado de jugadores con su equipo, total pagado y rendimiento medio
SELECT u.nombre AS jugador,
       e.grupo,
       e.temporada,
       NVL((SELECT SUM(p.importe) FROM Pagos p WHERE p.id_jugador = j.id_usuario), 0) AS total_pagado,
       FN_RENDIMIENTO_MEDIO(j.id_usuario) AS rendimiento_medio
FROM Usuarios u
JOIN Jugadores j ON u.id_usuario = j.id_usuario
LEFT JOIN Pertenece_Equipo pe ON j.id_usuario = pe.id_jugador
LEFT JOIN Equipos e ON pe.id_equipo = e.id_equipo
ORDER BY e.temporada DESC, e.grupo, u.nombre;

-- Consulta 2: Sesiones programadas por campo y gestor responsable
SELECT c.ubicacion AS campo,
       c.estado,
       ug.nombre AS gestor_responsable,
       e.grupo AS equipo,
       s.fecha_hora_inicio,
       s.fecha_hora_fin
FROM Sesiones_Entrenamiento s
JOIN Campos c ON s.id_campo = c.id_campo
JOIN Usuarios ug ON c.id_gestor = ug.id_usuario
JOIN Equipos e ON s.id_equipo = e.id_equipo
ORDER BY s.fecha_hora_inicio;

-- Bloque con Cursor explícito: Informe de morosidad del mes actual
DECLARE
    CURSOR c_morosos IS
        SELECT u.id_usuario, u.nombre, u.telefono, e.grupo
        FROM Usuarios u
        JOIN Jugadores j ON u.id_usuario = j.id_usuario
        JOIN Pertenece_Equipo pe ON j.id_usuario = pe.id_jugador
        JOIN Equipos e ON pe.id_equipo = e.id_equipo
        WHERE FN_TIENE_PAGO_CORRIENTE(j.id_usuario, SYSDATE) = 0;
        
    v_reg c_morosos%ROWTYPE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== INFORME DE JUGADORES SIN PAGO EN EL MES ACTUAL ===');
    OPEN c_morosos;
    LOOP
        FETCH c_morosos INTO v_reg;
        EXIT WHEN c_morosos%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE('Jugador: ' || v_reg.nombre || ' | Equipo: ' || v_reg.grupo || ' | Tel: ' || v_reg.telefono);
    END LOOP;
    CLOSE c_morosos;
END;
/
