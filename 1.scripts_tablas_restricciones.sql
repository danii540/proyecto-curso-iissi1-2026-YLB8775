-- =========================================================================
-- 1. Creación de tablas y restricciones (MariaDB)
-- =========================================================================

-- Borrado previo ordenado (tablas hijas primero) para poder re-ejecutar el script
DROP TABLE IF EXISTS Participaciones;
DROP TABLE IF EXISTS Sesiones_Entrenamiento;
DROP TABLE IF EXISTS Pagos;
DROP TABLE IF EXISTS Pertenece_Equipo;
DROP TABLE IF EXISTS Equipos;
DROP TABLE IF EXISTS Campos;
DROP TABLE IF EXISTS Gestores;
DROP TABLE IF EXISTS Jugadores;
DROP TABLE IF EXISTS Usuarios;

-- Usuarios: superclase de la jerarquía {completa, disjunta} (R07, R.I.01)
CREATE TABLE Usuarios (
    id_usuario INT NOT NULL AUTO_INCREMENT,
    email VARCHAR(100) NOT NULL,
    password VARCHAR(255) NOT NULL,          -- hash SHA-256 de la contraseña (R.N.F. 01)
    nombre VARCHAR(100) NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    tipo_usuario VARCHAR(10) NOT NULL,       -- discriminante de la jerarquía (R07)
    CONSTRAINT PK_USUARIOS PRIMARY KEY (id_usuario),
    CONSTRAINT UQ_USUARIO_EMAIL UNIQUE (email),                              -- R.I.01
    CONSTRAINT CHK_TIPO_USUARIO CHECK (tipo_usuario IN ('JUGADOR', 'GESTOR')) -- R07
);

-- Jugadores: subclase de Usuario (R.I.02)
CREATE TABLE Jugadores (
    id_usuario INT NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    CONSTRAINT PK_JUGADORES PRIMARY KEY (id_usuario),
    CONSTRAINT FK_JUGADOR_USUARIO FOREIGN KEY (id_usuario)
        REFERENCES Usuarios(id_usuario) ON DELETE CASCADE
);

-- Gestores: subclase de Usuario (R.I.03)
CREATE TABLE Gestores (
    id_usuario INT NOT NULL,
    CONSTRAINT PK_GESTORES PRIMARY KEY (id_usuario),
    CONSTRAINT FK_GESTOR_USUARIO FOREIGN KEY (id_usuario)
        REFERENCES Usuarios(id_usuario) ON DELETE CASCADE
);

-- Campos: asociación "alquila" 1:N con Gestor; enumerado Estado (R.I.08)
CREATE TABLE Campos (
    id_campo INT NOT NULL AUTO_INCREMENT,
    ubicacion VARCHAR(150) NOT NULL,
    estado VARCHAR(10) NOT NULL,
    id_gestor INT NOT NULL,
    CONSTRAINT PK_CAMPOS PRIMARY KEY (id_campo),
    CONSTRAINT CHK_ESTADO_CAMPO CHECK (estado IN ('ACTIVO', 'INACTIVO')),
    CONSTRAINT FK_CAMPO_GESTOR FOREIGN KEY (id_gestor)
        REFERENCES Gestores(id_usuario)
);

-- Equipos (R.I.04)
CREATE TABLE Equipos (
    id_equipo INT NOT NULL AUTO_INCREMENT,
    grupo VARCHAR(50) NOT NULL,
    temporada VARCHAR(20) NOT NULL,
    CONSTRAINT PK_EQUIPOS PRIMARY KEY (id_equipo),
    CONSTRAINT UQ_EQUIPO_GRUPO_TEMP UNIQUE (grupo, temporada) -- R06
);

-- Pertenece_Equipo: asociación N:M "juega en" entre Jugador y Equipo (R.I.04)
CREATE TABLE Pertenece_Equipo (
    id_jugador INT NOT NULL,
    id_equipo INT NOT NULL,
    CONSTRAINT PK_PERTENECE_EQUIPO PRIMARY KEY (id_jugador, id_equipo),
    CONSTRAINT FK_PERT_JUGADOR FOREIGN KEY (id_jugador)
        REFERENCES Jugadores(id_usuario) ON DELETE CASCADE,
    CONSTRAINT FK_PERT_EQUIPO FOREIGN KEY (id_equipo)
        REFERENCES Equipos(id_equipo) ON DELETE CASCADE
);

-- Pagos: asociación "realiza" 1:N con Jugador (R.I.07)
CREATE TABLE Pagos (
    id_pago INT NOT NULL AUTO_INCREMENT,
    importe DECIMAL(8, 2) NOT NULL,
    fecha DATE NOT NULL,
    id_jugador INT NOT NULL,
    CONSTRAINT PK_PAGOS PRIMARY KEY (id_pago),
    CONSTRAINT CHK_IMPORTE_PAGO CHECK (importe > 0),
    CONSTRAINT FK_PAGO_JUGADOR FOREIGN KEY (id_jugador)
        REFERENCES Jugadores(id_usuario) ON DELETE CASCADE
);

-- Sesiones_Entrenamiento (R.I.05)
-- Composición "hace" con Equipo: al borrar el equipo se borran sus sesiones.
-- Asociación "se ubica en" 1:N con Campo.
CREATE TABLE Sesiones_Entrenamiento (
    id_sesion INT NOT NULL AUTO_INCREMENT,
    fecha_hora_inicio DATETIME NOT NULL,
    fecha_hora_fin DATETIME NOT NULL,
    id_equipo INT NOT NULL,
    id_campo INT NOT NULL,
    CONSTRAINT PK_SESIONES PRIMARY KEY (id_sesion),
    CONSTRAINT CHK_FECHAS_SESION CHECK (fecha_hora_fin > fecha_hora_inicio), -- R08
    CONSTRAINT FK_SESION_EQUIPO FOREIGN KEY (id_equipo)
        REFERENCES Equipos(id_equipo) ON DELETE CASCADE,
    CONSTRAINT FK_SESION_CAMPO FOREIGN KEY (id_campo)
        REFERENCES Campos(id_campo)
);

-- Participaciones: clase de asociación de "entrena" entre Jugador y SesionEntrenamiento (R.I.06)
CREATE TABLE Participaciones (
    id_jugador INT NOT NULL,
    id_sesion INT NOT NULL,
    fecha_acude DATE NOT NULL,
    rendimiento INT NOT NULL,
    CONSTRAINT PK_PARTICIPACIONES PRIMARY KEY (id_jugador, id_sesion),
    CONSTRAINT CHK_RENDIMIENTO CHECK (rendimiento BETWEEN 0 AND 10), -- R02 (R.N.02)
    CONSTRAINT FK_PART_JUGADOR FOREIGN KEY (id_jugador)
        REFERENCES Jugadores(id_usuario) ON DELETE CASCADE,
    CONSTRAINT FK_PART_SESION FOREIGN KEY (id_sesion)
        REFERENCES Sesiones_Entrenamiento(id_sesion) ON DELETE CASCADE
);
