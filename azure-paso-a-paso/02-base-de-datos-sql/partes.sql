-- Partes de ejemplo para Azure SQL Database.
-- Pégalo en el editor de consultas del portal y ejecuta cada bloque por separado.

-- 1. Crear la tabla
CREATE TABLE dbo.Partes (
    Numero    varchar(10)  NOT NULL PRIMARY KEY,
    Cliente   nvarchar(60) NOT NULL,
    Provincia nvarchar(30) NOT NULL,
    Tipo      nvarchar(20) NOT NULL,
    Estado    nvarchar(10) NOT NULL
);

-- 2. Cargar diez partes
INSERT INTO dbo.Partes (Numero, Cliente, Provincia, Tipo, Estado) VALUES
    ('P-1001', N'Panadería El Molino',   N'Sevilla',  N'Comercio', N'Abierto'),
    ('P-1002', N'Talleres Ribera',       N'Zaragoza', N'Auto',     N'Cerrado'),
    ('P-1003', N'Comunidad Los Olmos',   N'Madrid',   N'Hogar',    N'Abierto'),
    ('P-1004', N'Librería Atenea',       N'Madrid',   N'Comercio', N'Abierto'),
    ('P-1005', N'Autoescuela Norte',     N'Valencia', N'Auto',     N'Abierto'),
    ('P-1006', N'Floristería Azahar',    N'Valencia', N'Comercio', N'Cerrado'),
    ('P-1007', N'Comunidad Las Acacias', N'Sevilla',  N'Hogar',    N'Abierto'),
    ('P-1008', N'Transportes Duero',     N'Madrid',   N'Auto',     N'Abierto'),
    ('P-1009', N'Cafetería La Plaza',    N'Zaragoza', N'Comercio', N'Abierto'),
    ('P-1010', N'Comunidad El Pinar',    N'Madrid',   N'Hogar',    N'Cerrado');

-- 3. ¿Dónde hay más partes abiertos?
SELECT Provincia, COUNT(*) AS Abiertos
FROM dbo.Partes
WHERE Estado = N'Abierto'
GROUP BY Provincia
ORDER BY Abiertos DESC, Provincia;
