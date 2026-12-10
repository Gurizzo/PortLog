/*
  PortLog: base de demostración con datos inventados.

  Crea la base PortLog con el mismo esquema que "creacion de tablas.sql"
  y la carga con empresas, productos e importaciones ficticias.
  Ningún dato es real.

  Pensado para SQL Server LocalDB:
    sqlcmd -S "(localdb)\MSSQLLocalDB" -i docs\demo-db\portlog-demo.sql

  Usuarios de prueba (inventados):
    Rol admin:   cédula 1111111, contraseña Admin123
    Rol almacen: cédula 2222222, contraseña Almacen123

  Las fechas de las importaciones se calculan a partir del día en que se
  corre el script, para que la demo siempre tenga importaciones vigentes.
*/

SET NOCOUNT ON;
USE master;
GO
IF DB_ID('PortLog') IS NOT NULL
BEGIN
    ALTER DATABASE PortLog SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE PortLog;
END
GO
CREATE DATABASE PortLog;
GO
USE PortLog;
GO

/* Esquema: igual que "creacion de tablas.sql" */
CREATE TABLE PAIS(
Id int IDENTITY(1,1) NOT NULL PRIMARY KEY,
CodPais varchar(2) NOT NULL unique,
NombrePais varchar(100) NOT NULL
);

CREATE TABLE USUARIO(
Id int IDENTITY(1,1) NOT NULL PRIMARY KEY,
CI VARCHAR(8)NOT NULL UNIQUE,
PASS VARCHAR(60)NOT NULL,
ROL VARCHAR(20)NOT NULL
);

CREATE TABLE CLIENTE(
Id int IDENTITY(1,1) NOT NULL PRIMARY KEY,
RUT VARCHAR(60)NOT NULL UNIQUE,
NOMBRE VARCHAR(60)NOT NULL,
ANTIGUEDAD DATE NOT NULL
);

CREATE TABLE DESCUENTO(
ANIOS INT NOT NULL ,
DESCUENTO DECIMAL NOT NULL,
GANANCIA DECIMAL NOT NULL
);

CREATE TABLE PRODUCTO(
Id int IDENTITY(1,1) NOT NULL PRIMARY KEY,
CODIGO INT NOT NULL UNIQUE,
NOMBRE VARCHAR(60)NOT NULL,
PRECIO DECIMAL NOT NULL,
PESO DECIMAL NOT NULL,
CLIENTEID INT NOT NULL
FOREIGN KEY(CLIENTEID) REFERENCES CLIENTE(ID));

CREATE TABLE IMPORTACION(
Id int IDENTITY(1,1) NOT NULL PRIMARY KEY,
FCHINGRESO DATETIME NOT NULL,
FCHSALIDA DATETIME NOT NULL,
PRODUCTOID INT NOT NULL,
PRECIO DECIMAL NOT NULL,
CANTIDAD INT NOT NULL,
PAISID INT NOT NULL,
ALMACENADO BIT NOT NULL,
FOREIGN KEY (PAISID) REFERENCES Pais(Id),
FOREIGN KEY (PRODUCTOID) REFERENCES PRODUCTO(Id)
);
GO

/* Países de destino */
INSERT INTO PAIS VALUES ('AR', 'Argentina');
INSERT INTO PAIS VALUES ('BR', 'Brasil');
INSERT INTO PAIS VALUES ('CL', 'Chile');
INSERT INTO PAIS VALUES ('CN', 'China');
INSERT INTO PAIS VALUES ('ES', 'España');
INSERT INTO PAIS VALUES ('US', 'Estados Unidos');
INSERT INTO PAIS VALUES ('MX', 'México');
INSERT INTO PAIS VALUES ('PY', 'Paraguay');
INSERT INTO PAIS VALUES ('PE', 'Perú');
INSERT INTO PAIS VALUES ('UY', 'Uruguay');

/* Usuarios de prueba (inventados) */
INSERT INTO USUARIO VALUES ('1111111', 'Admin123', 'admin');
INSERT INTO USUARIO VALUES ('2222222', 'Almacen123', 'almacen');

/* Clientes: empresas ficticias. Las de más de 5 años de antigüedad tienen descuento. */
INSERT INTO CLIENTE VALUES ('210000000011', 'Importadora Ejemplo S.A.',   '20120315');
INSERT INTO CLIENTE VALUES ('210000000022', 'Comercial del Puerto S.R.L.', '20180701');
INSERT INTO CLIENTE VALUES ('210000000033', 'Distribuidora Modelo Ltda.',  '20230110');
INSERT INTO CLIENTE VALUES ('210000000044', 'Logística Demo S.A.',         '20250520');

/* Regla de descuento: 5 años de antigüedad, 10 % de descuento, 2 % de ganancia */
INSERT INTO DESCUENTO VALUES (5, 10, 2);

/* Productos ficticios (precio en $U por día de depósito, peso en kg) */
INSERT INTO PRODUCTO VALUES (100101, 'Café en grano (bolsa 30 kg)',  120, 30, 1);
INSERT INTO PRODUCTO VALUES (100102, 'Aceite de oliva (caja x 12)',   90, 14, 1);
INSERT INTO PRODUCTO VALUES (100201, 'Neumáticos rodado 15',         150, 9, 2);
INSERT INTO PRODUCTO VALUES (100202, 'Repuestos de motor (caja)',    200, 25, 2);
INSERT INTO PRODUCTO VALUES (100301, 'Lana peinada (fardo)',          80, 40, 3);
INSERT INTO PRODUCTO VALUES (100302, 'Vino tinto (caja x 6)',         60, 8, 3);
INSERT INTO PRODUCTO VALUES (100401, 'Paneles solares',              300, 20, 4);
INSERT INTO PRODUCTO VALUES (100402, 'Muebles de oficina (pallet)',  110, 50, 4);

/* Importaciones: ALMACENADO = 1 significa que la mercadería está en el depósito */
DECLARE @hoy DATE = CAST(GETDATE() AS DATE);
INSERT INTO IMPORTACION VALUES (DATEADD(DAY, -40, @hoy), DATEADD(DAY,  50, @hoy), 1, 120, 200, 6, 1);
INSERT INTO IMPORTACION VALUES (DATEADD(DAY, -20, @hoy), DATEADD(DAY,  70, @hoy), 2,  90, 150, 5, 1);
INSERT INTO IMPORTACION VALUES (DATEADD(DAY, -30, @hoy), DATEADD(DAY,  30, @hoy), 3, 150, 400, 2, 1);
INSERT INTO IMPORTACION VALUES (DATEADD(DAY, -10, @hoy), DATEADD(DAY,  80, @hoy), 4, 200,  60, 1, 1);
INSERT INTO IMPORTACION VALUES (DATEADD(DAY, -15, @hoy), DATEADD(DAY,  45, @hoy), 5,  80, 120, 4, 1);
INSERT INTO IMPORTACION VALUES (DATEADD(DAY, -90, @hoy), DATEADD(DAY, -30, @hoy), 6,  60, 300, 8, 0);
INSERT INTO IMPORTACION VALUES (DATEADD(DAY,  -5, @hoy), DATEADD(DAY,  60, @hoy), 6,  60, 250, 3, 1);
INSERT INTO IMPORTACION VALUES (DATEADD(DAY, -25, @hoy), DATEADD(DAY,  35, @hoy), 7, 300,  80, 7, 1);
INSERT INTO IMPORTACION VALUES (DATEADD(DAY, -12, @hoy), DATEADD(DAY,  40, @hoy), 8, 110,  40, 9, 1);
GO
