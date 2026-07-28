/* ============================================================
   OBLIGATORIO BASE DE DATOS 1 — Sistema de venta de pasajes (Buses)
   Universidad ORT Uruguay
   Autores: Facundo Dide, Richard Osorio

   Script corregido y consolidado. Cambios respecto a la entrega
   original (ver README para el detalle de cada corrección):
     - Destino.terminal_Origen / terminal_Destino ahora referencian
       Terminal (antes referenciaban Turista por error).
     - Orden de creación de tablas corregido (Terminal se crea antes
       que Destino, ya que Destino depende de ella).
     - Eliminadas las comas colgantes antes del paréntesis de cierre
       en Usuario, Destino y Pasaje (error de sintaxis).
     - Asiento ahora tiene clave primaria compuesta (idB, numero_Fila,
       Letra), como especifica el modelo relacional de la letra
       (antes idB solo era PK, lo que impedía tener más de un asiento
       por bus).
     - Agregadas las restricciones no estructurales documentadas en
       la letra (RNE1, RNE2, RNE3, RNE5) como CHECK constraints.
     - Datos de ejemplo consolidados en un único set consistente
       (sin ids duplicados ni referencias a filas inexistentes).
     - Corregida la codificación de caracteres (ñ, tildes).
     - Fechas escritas en formato ISO (YYYY-MM-DD), que es la única
       forma de fecha que SQL Server interpreta siempre igual sin
       depender de la configuración regional de la sesión.
   ============================================================ */

-- Nos paramos en master primero: si la ventana de consulta quedó
-- conectada a Buses de una corrida anterior, no se puede borrar la
-- base a la que la propia sesión está conectada.
USE master;
GO

-- Permite volver a correr el script sin errores si la base ya existe
-- de un intento anterior (por ejemplo, si quedó a medio poblar).
IF EXISTS (SELECT name FROM sys.databases WHERE name = 'Buses')
BEGIN
    ALTER DATABASE Buses SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE Buses;
END
GO

CREATE DATABASE Buses;
GO
USE Buses;
GO

-- ------------------------------------------------------------
-- DDL — Data Definition Language
-- ------------------------------------------------------------

CREATE TABLE Turista (
    Id                  NUMERIC(8)   NOT NULL,
    fecha_Nacimiento    DATE         NOT NULL,
    correoElectronico   VARCHAR(50),
    nombre              VARCHAR(20),
    numero_Documento    NUMERIC(8),
    tipo_Documento      VARCHAR(20),
    primer_Apellido     VARCHAR(20),
    segundo_Apellido    VARCHAR(20),
    nombre_Usuario      VARCHAR(20),
    CONSTRAINT PK_Turista PRIMARY KEY (Id),
    -- RNE5: la fecha de nacimiento debe ser anterior a la fecha actual
    CONSTRAINT CK_Turista_FechaNacimiento CHECK (fecha_Nacimiento < GETDATE())
);
GO

CREATE TABLE Usuario (
    idT         NUMERIC(8)   NOT NULL,
    contrasenia VARCHAR(50)  NOT NULL,
    CONSTRAINT PK_Usuario PRIMARY KEY (idT),
    CONSTRAINT FK_Usuario_Turista FOREIGN KEY (idT) REFERENCES Turista (Id),
    -- RNE1: la contraseña debe tener como mínimo 8 caracteres
    CONSTRAINT CK_Usuario_Contrasenia CHECK (LEN(contrasenia) >= 8)
);
GO

CREATE TABLE Telefono (
    idT      NUMERIC(8) NOT NULL,
    telefono CHAR(9)    NOT NULL,
    CONSTRAINT PK_Telefono PRIMARY KEY (idT, telefono),
    CONSTRAINT FK_Telefono_Turista FOREIGN KEY (idT) REFERENCES Turista (Id)
);
GO

CREATE TABLE Categoria (
    nombre     VARCHAR(20) NOT NULL,
    beneficios VARCHAR(50),
    CONSTRAINT PK_Categoria PRIMARY KEY (nombre)
);
GO

CREATE TABLE Departamento (
    id     NUMERIC(8)  NOT NULL,
    nombre VARCHAR(20),
    CONSTRAINT PK_Departamento PRIMARY KEY (id)
);
GO

CREATE TABLE Terminal (
    id     NUMERIC(8)  NOT NULL,
    nombre VARCHAR(20),
    CONSTRAINT PK_Terminal PRIMARY KEY (id)
);
GO

CREATE TABLE Bus (
    id                 NUMERIC(8)  NOT NULL,
    marca              VARCHAR(20),
    tipo               VARCHAR(20),
    cantidad_Asientos  NUMERIC(2),
    CONSTRAINT PK_Bus PRIMARY KEY (id)
);
GO

-- Destino depende de Terminal, por eso se crea después
CREATE TABLE Destino (
    id                     NUMERIC(8)  NOT NULL,
    terminal_Origen        NUMERIC(8)  NOT NULL,
    terminal_Destino       NUMERIC(8)  NOT NULL,
    importe_Viaje          NUMERIC(7,2),
    fecha_Salida           DATE,
    Hora_Salida            NUMERIC(5),
    duracion_Aproximada    NUMERIC(5),
    informacion_General    VARCHAR(80),
    CONSTRAINT PK_Destino PRIMARY KEY (id),
    CONSTRAINT FK_Destino_TerminalOrigen FOREIGN KEY (terminal_Origen) REFERENCES Terminal (id),
    CONSTRAINT FK_Destino_TerminalDestino FOREIGN KEY (terminal_Destino) REFERENCES Terminal (id),
    -- RNE2 / RNE3: la terminal de origen debe ser distinta a la de destino
    CONSTRAINT CK_Destino_TerminalesDistintas CHECK (terminal_Origen <> terminal_Destino)
);
GO

-- Clave primaria compuesta, tal como especifica el modelo relacional
-- de la letra (Asiento: PK idBus, fila, letra). Antes idB era PK por
-- sí solo, lo que impedía cargar más de un asiento por bus.
CREATE TABLE Asiento (
    idB          NUMERIC(8) NOT NULL,
    numero_Fila  NUMERIC(2) NOT NULL,
    Letra        CHAR(1)    NOT NULL,
    CONSTRAINT PK_Asiento PRIMARY KEY (idB, numero_Fila, Letra),
    CONSTRAINT FK_Asiento_Bus FOREIGN KEY (idB) REFERENCES Bus (id),
    CONSTRAINT UQ_Asiento_FilaLetra UNIQUE (numero_Fila, Letra)
);
GO

CREATE TABLE Pasaje (
    id           NUMERIC(8) NOT NULL,
    utilizado    CHAR(2)    NOT NULL,
    destino      VARCHAR(60),
    fecha_Compra DATE,
    CONSTRAINT PK_Pasaje PRIMARY KEY (id),
    -- RNE4: utilizado solo puede ser 'Si' o 'No'
    CONSTRAINT CK_Pasaje_Utilizado CHECK (utilizado IN ('Si', 'No'))
);
GO

CREATE TABLE Contiene (
    nombre     VARCHAR(20) NOT NULL,
    idTurista  NUMERIC(8)  NOT NULL,
    CONSTRAINT PK_Contiene PRIMARY KEY (nombre, idTurista),
    CONSTRAINT FK_Contiene_Categoria FOREIGN KEY (nombre) REFERENCES Categoria (nombre),
    CONSTRAINT FK_Contiene_Turista FOREIGN KEY (idTurista) REFERENCES Turista (Id)
);
GO

CREATE TABLE Compra (
    idPasaje  NUMERIC(8) NOT NULL,
    idTurista NUMERIC(8) NOT NULL,
    CONSTRAINT PK_Compra PRIMARY KEY (idPasaje, idTurista),
    CONSTRAINT FK_Compra_Pasaje FOREIGN KEY (idPasaje) REFERENCES Pasaje (id),
    CONSTRAINT FK_Compra_Turista FOREIGN KEY (idTurista) REFERENCES Turista (Id)
);
GO

CREATE TABLE Tiene (
    idPasaje  NUMERIC(8) NOT NULL,
    idDestino NUMERIC(8) NOT NULL,
    CONSTRAINT PK_Tiene PRIMARY KEY (idPasaje, idDestino),
    CONSTRAINT FK_Tiene_Pasaje FOREIGN KEY (idPasaje) REFERENCES Pasaje (id),
    CONSTRAINT FK_Tiene_Destino FOREIGN KEY (idDestino) REFERENCES Destino (id)
);
GO

CREATE TABLE Incluye (
    idTerminal NUMERIC(8) NOT NULL,
    idDestino  NUMERIC(8) NOT NULL,
    CONSTRAINT PK_Incluye PRIMARY KEY (idTerminal, idDestino),
    CONSTRAINT FK_Incluye_Terminal FOREIGN KEY (idTerminal) REFERENCES Terminal (id),
    CONSTRAINT FK_Incluye_Destino FOREIGN KEY (idDestino) REFERENCES Destino (id)
);
GO

CREATE TABLE Pertenece (
    idDepto    NUMERIC(8) NOT NULL,
    idTerminal NUMERIC(8) NOT NULL,
    CONSTRAINT PK_Pertenece PRIMARY KEY (idDepto, idTerminal),
    CONSTRAINT FK_Pertenece_Departamento FOREIGN KEY (idDepto) REFERENCES Departamento (id),
    CONSTRAINT FK_Pertenece_Terminal FOREIGN KEY (idTerminal) REFERENCES Terminal (id)
);
GO

CREATE TABLE Transporta (
    idDestino NUMERIC(8) NOT NULL,
    idBus     NUMERIC(8) NOT NULL,
    CONSTRAINT PK_Transporta PRIMARY KEY (idDestino, idBus),
    CONSTRAINT FK_Transporta_Destino FOREIGN KEY (idDestino) REFERENCES Destino (id),
    CONSTRAINT FK_Transporta_Bus FOREIGN KEY (idBus) REFERENCES Bus (id)
);
GO

-- NOTA: al igual que en el diseño original, Asigna identifica el
-- asiento por (numero_Fila, Letra) sin incluir idB. Esto funciona
-- porque UQ_Asiento_FilaLetra obliga a que cada combinación fila+letra
-- sea única en todo el sistema (es decir, dos buses no pueden compartir
-- el mismo asiento "1A"). Es una limitación heredada del modelo de la
-- letra: si se quisiera permitir que cada bus tenga su propio asiento
-- "1A", habría que agregar idB a Asigna y a la referencia. Se deja
-- documentado por si se quiere extender más adelante.
CREATE TABLE Asigna (
    idPasaje    NUMERIC(8) NOT NULL,
    numero_Fila NUMERIC(2) NOT NULL,
    Letra       CHAR(1)    NOT NULL,
    CONSTRAINT PK_Asigna PRIMARY KEY (idPasaje),
    CONSTRAINT FK_Asigna_Pasaje FOREIGN KEY (idPasaje) REFERENCES Pasaje (id),
    CONSTRAINT FK_Asigna_Asiento FOREIGN KEY (numero_Fila, Letra) REFERENCES Asiento (numero_Fila, Letra)
);
GO

-- ------------------------------------------------------------
-- DML — Data Manipulation Language (datos de ejemplo consistentes)
-- ------------------------------------------------------------

INSERT INTO Turista (Id, fecha_Nacimiento, correoElectronico, nombre, numero_Documento, tipo_Documento, primer_Apellido, segundo_Apellido, nombre_Usuario) VALUES
(1, '1990-05-15', 'juan.perez@example.com', 'Juan', 12345678, 'DNI', 'Perez', 'Gomez', 'jperez'),
(2, '1985-08-20', 'ana.lopez@example.com', 'Ana', 87654321, 'Pasaporte', 'Lopez', 'Martinez', 'alopez'),
(3, '2000-12-01', 'carlos.mendez@example.com', 'Carlos', 12398745, 'DNI', 'Mendez', 'Torres', 'cmendez'),
(4, '1995-07-10', 'maria.garcia@example.com', 'Maria', 87612390, 'Pasaporte', 'Garcia', 'Fernandez', 'mgarcia');
GO

INSERT INTO Usuario (idT, contrasenia) VALUES
(1, 'contrasenia123'),
(2, 'claveSegura456'),
(3, 'clave789segura'),
(4, 'passSeguro001');
GO

INSERT INTO Telefono (idT, telefono) VALUES
(1, '123456789'),
(1, '987654321'),
(2, '111222333'),
(3, '112233445'),
(4, '556677889');
GO

INSERT INTO Categoria (nombre, beneficios) VALUES
('Mercosur', 'Descuento del 20% en pasajes'),
('VIP', 'Acceso a servicios premium en terminales'),
('Premium', 'Acceso prioritario'),
('Estandar', 'Incluye agua gratis');
GO

INSERT INTO Departamento (id, nombre) VALUES
(1, 'Montevideo'),
(2, 'Buenos Aires');
GO

INSERT INTO Terminal (id, nombre) VALUES
(101, 'Terminal Tres Cruces'),
(102, 'Terminal Retiro'),
(103, 'Terminal Central'),
(104, 'Terminal Este');
GO

INSERT INTO Bus (id, marca, tipo, cantidad_Asientos) VALUES
(1, 'Mercedes', 'Minibus', 25),
(2, 'Volvo', 'Bus de lujo', 40);
GO

-- Ahora sí es posible cargar varios asientos por bus, gracias a la
-- clave primaria compuesta
INSERT INTO Asiento (idB, numero_Fila, Letra) VALUES
(1, 1, 'A'),
(1, 2, 'B'),
(2, 1, 'C'),
(2, 2, 'D');
GO

INSERT INTO Destino (id, terminal_Origen, terminal_Destino, importe_Viaje, fecha_Salida, Hora_Salida, duracion_Aproximada, informacion_General) VALUES
(1, 101, 102, 250.00, '2024-11-25', 1400, 120, 'Tour guiado por las montañas'),
(2, 103, 104, 300.00, '2024-12-01', 900, 180, 'Recorrido histórico por la ciudad');
GO

INSERT INTO Pasaje (id, utilizado, destino, fecha_Compra) VALUES
(1, 'No', 'Tour guiado por las montañas', '2024-11-20'),
(2, 'Si', 'Recorrido histórico por la ciudad', '2024-11-15');
GO

INSERT INTO Contiene (nombre, idTurista) VALUES
('Mercosur', 1),
('VIP', 2);
GO

INSERT INTO Compra (idPasaje, idTurista) VALUES
(1, 1),
(2, 2);
GO

INSERT INTO Tiene (idPasaje, idDestino) VALUES
(1, 1),
(2, 2);
GO

INSERT INTO Incluye (idTerminal, idDestino) VALUES
(101, 1),
(103, 2);
GO

INSERT INTO Pertenece (idDepto, idTerminal) VALUES
(1, 101),
(1, 103),
(2, 102),
(2, 104);
GO

INSERT INTO Transporta (idDestino, idBus) VALUES
(1, 1),
(2, 2);
GO

INSERT INTO Asigna (idPasaje, numero_Fila, Letra) VALUES
(1, 1, 'A'),
(2, 2, 'D');
GO

-- ------------------------------------------------------------
-- Consultas SQL
-- ------------------------------------------------------------

-- Consulta 1: cantidad de pasajes comprados por cada turista
SELECT t.nombre, COUNT(c.idPasaje) AS cantidad_pasajes
FROM Turista t
JOIN Compra c ON t.Id = c.idTurista
GROUP BY t.nombre
ORDER BY cantidad_pasajes DESC;
GO

-- Consulta 2: buses con más de 35 asientos que no viajan mañana
SELECT DISTINCT b.*
FROM Bus b
LEFT JOIN Transporta t ON b.id = t.idBus
LEFT JOIN Destino d ON t.idDestino = d.id
WHERE b.cantidad_Asientos > 35
  AND (d.fecha_Salida IS NULL OR d.fecha_Salida <> DATEADD(DAY, 1, CAST(GETDATE() AS DATE)));
GO

-- Consulta 3: turistas que compraron más de 5 pasajes
SELECT t.*
FROM Turista t
INNER JOIN Compra c ON t.Id = c.idTurista
GROUP BY t.Id, t.nombre, t.primer_Apellido, t.segundo_Apellido, t.fecha_Nacimiento,
         t.correoElectronico, t.numero_Documento, t.tipo_Documento, t.nombre_Usuario
HAVING COUNT(c.idPasaje) > 5;
GO

-- Consulta 4: pasajeros y su asiento asignado para el destino con id = 1
SELECT
    t.Id AS idPasajero,
    t.nombre,
    t.primer_Apellido,
    t.segundo_Apellido,
    a.idB AS idAsiento,
    a.numero_Fila AS fila
FROM Pasaje p
INNER JOIN Compra c ON c.idPasaje = p.id
INNER JOIN Turista t ON c.idTurista = t.Id
INNER JOIN Asigna asg ON p.id = asg.idPasaje
INNER JOIN Asiento a ON asg.numero_Fila = a.numero_Fila AND asg.Letra = a.Letra
INNER JOIN Tiene te ON p.id = te.idPasaje
INNER JOIN Destino d ON te.idDestino = d.id
WHERE d.id = 1;
GO

-- Consulta 5: cantidad de pasajes por viaje, comprados por un turista puntual en un rango de fechas
SELECT
    d.id AS idViaje,
    COUNT(p.id) AS cantidadPasajes
FROM Pasaje p
INNER JOIN Compra c ON p.id = c.idPasaje
INNER JOIN Turista t ON c.idTurista = t.Id
INNER JOIN Tiene te ON p.id = te.idPasaje
INNER JOIN Destino d ON te.idDestino = d.id
WHERE t.correoElectronico = 'juan.perez@example.com'
  AND p.fecha_Compra BETWEEN '2024-11-01' AND '2024-11-30'
GROUP BY d.id
ORDER BY d.id ASC;
GO
