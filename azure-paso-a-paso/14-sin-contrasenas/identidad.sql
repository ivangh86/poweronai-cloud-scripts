-- Deja entrar a tu web en Azure SQL con su identidad administrada, sin contraseña.
-- Se pega en el editor de consultas de la base, con el administrador de Microsoft Entra. Cambia TU-WEB por el nombre de tu App Service.
-- Antes: App Service > Configuración > Identidad > Asignado por el sistema > Activado.

CREATE USER [TU-WEB] FROM EXTERNAL PROVIDER;
ALTER ROLE db_datareader ADD MEMBER [TU-WEB];   -- leer
ALTER ROLE db_datawriter ADD MEMBER [TU-WEB];   -- escribir

-- Comprueba que ha entrado: authentication_type_desc dice EXTERNAL.
SELECT name, type_desc, authentication_type_desc
FROM sys.database_principals
WHERE name = 'TU-WEB';
