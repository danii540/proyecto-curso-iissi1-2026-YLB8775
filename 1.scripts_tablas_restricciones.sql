-- =========================================================================
-- 1. Creación de tablas y restricciones (MariaDB)
-- =========================================================================

DROP TABLE IF EXISTS Participaciones;
DROP TABLE IF EXISTS SesionesEntrenamiento;
DROP TABLE IF EXISTS Pagos;
DROP TABLE IF EXISTS Pertenencias;
DROP TABLE IF EXISTS Equipos;
DROP TABLE IF EXISTS Campos;
DROP TABLE IF EXISTS Gestores;
DROP TABLE IF EXISTS Jugadores;
DROP TABLE IF EXISTS Usuarios;

-- Superclase de la jerarquía {completa, disjunta} (R07)
CREATE TABLE Usuarios (
	id INT PRIMARY KEY AUTO_INCREMENT,
	email VARCHAR(100) NOT NULL UNIQUE,
	contrasena VARCHAR(255) NOT NULL,
	nombre VARCHAR(100) NOT NULL,
	telefono VARCHAR(20) NOT NULL,
	tipoUsuario ENUM('JUGADOR', 'GESTOR') NOT NULL
);

-- Subclase Jugador
CREATE TABLE Jugadores (
	id INT PRIMARY KEY,
	fechaNacimiento DATE NOT NULL,
	FOREIGN KEY (id) REFERENCES Usuarios(id)
		ON DELETE CASCADE
		ON UPDATE CASCADE
);

-- Subclase Gestor
CREATE TABLE Gestores (
	id INT PRIMARY KEY,
	FOREIGN KEY (id) REFERENCES Usuarios(id)
		ON DELETE CASCADE
		ON UPDATE CASCADE
);

-- Asociación "alquila" (Gestor 1 - * Campo)
CREATE TABLE Campos (
	id INT PRIMARY KEY AUTO_INCREMENT,
	ubicacion VARCHAR(150) NOT NULL,
	estado ENUM('ACTIVO', 'INACTIVO') NOT NULL DEFAULT 'ACTIVO',
	gestorId INT NOT NULL,
	FOREIGN KEY (gestorId) REFERENCES Gestores(id)
		ON DELETE RESTRICT
		ON UPDATE CASCADE
);

CREATE TABLE Equipos (
	id INT PRIMARY KEY AUTO_INCREMENT,
	grupo VARCHAR(50) NOT NULL,
	temporada VARCHAR(20) NOT NULL,
	UNIQUE (grupo, temporada) -- R06
);

-- Asociación "juega en" (Jugador * - * Equipo)
CREATE TABLE Pertenencias (
	id INT PRIMARY KEY AUTO_INCREMENT,
	jugadorId INT NOT NULL,
	equipoId INT NOT NULL,
	UNIQUE (jugadorId, equipoId),
	FOREIGN KEY (jugadorId) REFERENCES Jugadores(id)
		ON DELETE CASCADE
		ON UPDATE CASCADE,
	FOREIGN KEY (equipoId) REFERENCES Equipos(id)
		ON DELETE CASCADE
		ON UPDATE CASCADE
);

-- Asociación "realiza" (Jugador 1 - * Pago)
CREATE TABLE Pagos (
	id INT PRIMARY KEY AUTO_INCREMENT,
	importe DECIMAL(8, 2) NOT NULL CHECK (importe > 0),
	fecha DATE NOT NULL,
	jugadorId INT NOT NULL,
	FOREIGN KEY (jugadorId) REFERENCES Jugadores(id)
		ON DELETE CASCADE
		ON UPDATE CASCADE
);

-- Composición "hace" (Equipo 1 - * SesionEntrenamiento) y asociación "se ubica en" (Campo 1 - *)
CREATE TABLE SesionesEntrenamiento (
	id INT PRIMARY KEY AUTO_INCREMENT,
	fechaHoraInicio DATETIME NOT NULL,
	fechaHoraFin DATETIME NOT NULL,
	equipoId INT NOT NULL,
	campoId INT NOT NULL,
	CHECK (fechaHoraFin > fechaHoraInicio), -- R08
	FOREIGN KEY (equipoId) REFERENCES Equipos(id)
		ON DELETE CASCADE
		ON UPDATE CASCADE,
	FOREIGN KEY (campoId) REFERENCES Campos(id)
		ON DELETE RESTRICT
		ON UPDATE CASCADE
);

-- Clase de asociación de "entrena" (Jugador * - * SesionEntrenamiento)
CREATE TABLE Participaciones (
	id INT PRIMARY KEY AUTO_INCREMENT,
	fechaAcude DATE NOT NULL,
	rendimiento INT NOT NULL CHECK (rendimiento >= 0 AND rendimiento <= 10), -- R02
	jugadorId INT NOT NULL,
	sesionId INT NOT NULL,
	UNIQUE (jugadorId, sesionId),
	FOREIGN KEY (jugadorId) REFERENCES Jugadores(id)
		ON DELETE CASCADE
		ON UPDATE CASCADE,
	FOREIGN KEY (sesionId) REFERENCES SesionesEntrenamiento(id)
		ON DELETE CASCADE
		ON UPDATE CASCADE
);
