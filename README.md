# PortLog

Aplicación web para una empresa ficticia de logística portuaria, **PortLog**, que almacena mercadería de sus clientes y da soporte a los procesos de importación. Permite iniciar sesión con distintos roles, dar de alta usuarios, ver el stock de productos, registrar importaciones, calcular una previsión de ganancia por cliente y exportar los datos a archivos de texto.

## Demo

Las dos demos hacen el mismo recorrido con datos inventados: el usuario de almacén entra, ve el stock y registra una importación, y después el admin ve la lista de clientes y la previsión de ganancia.

### Con IA (versión actual, `master`)

![Demo de PortLog, versión con IA](docs/demo.gif)

### Sin IA (código original de 2020)

![Demo de PortLog, versión sin IA](docs/demo-sin-ia.gif)

Las dos se ven y se usan igual: los cambios hechos con IA son actualizaciones de librerías y documentación, no de funcionalidad (ver [Código original (sin IA)](#código-original-sin-ia)).

### Descargar y probar

En [Releases](https://github.com/Gurizzo/PortLog/releases) hay un `.zip` por versión con el sitio ya compilado (web MVC y servicios WCF), el script de la base y un `LEEME.txt`:

- **`v1.0.0`**: la versión actual, con IA.
- **`sin-ia`**: el código original, sin IA.

### Levantarla con SQL Server LocalDB

Necesita Windows con IIS Express y SQL Server Express LocalDB (vienen con Visual Studio).

1. Crear la base con datos inventados ([`docs/demo-db/portlog-demo.sql`](docs/demo-db/portlog-demo.sql)):
   ```powershell
   sqlcmd -S "(localdb)\MSSQLLocalDB" -i docs\demo-db\portlog-demo.sql
   ```
2. Apuntar la cadena de conexión `con` de `MVC/Web.config` y `Servicio/Web.config` a LocalDB: `Data Source=(localdb)\MSSQLLocalDB; Initial Catalog=PortLog; Integrated Security=SSPI;`. En los `.zip` de los Releases ya viene así.
3. Levantar `Servicio` en el puerto 56442 y `MVC` en el 50663 (desde Visual Studio, o con IIS Express como explica el `LEEME.txt` del `.zip`).
4. Entrar a `http://localhost:50663/Login/Login` con un usuario de prueba:
   - admin: cédula `1111111`, contraseña `Admin123`
   - almacén: cédula `2222222`, contraseña `Almacen123`

## Contexto

Es la **primera entrega del obligatorio de Programación 3** de la Escuela de Tecnología de la Facultad de Ingeniería de la **Universidad ORT Uruguay**. Se hizo entre el 05/04/2020 y el 26/05/2020 (según la historia de git), con **ADO.NET** como acceso a datos. La segunda entrega, con Entity Framework, está en [PortLogV2](https://github.com/Gurizzo/PortLogV2).

El diagrama de clases UML está en [`Diagrama_obligatorio.asta`](Diagrama_obligatorio.asta) (se abre con Astah).

### Requisitos del análisis

El análisis del obligatorio definía siete requisitos funcionales, que son los que implementa la app:

1. Login con cédula y contraseña, entrando con un rol ya cargado.
2. Alta de usuarios (solo `admin`): cédula válida y contraseña de al menos 6 caracteres con una mayúscula, una minúscula y un número.
3. Listado de productos, para cualquier usuario con sesión iniciada.
4. Cierre de sesión.
5. Generación de archivos de texto delimitados con `#` (solo `admin`). Por eso la app no deja usar `#` en la cédula ni en la contraseña.
6. Previsión de ganancia (solo `admin`): se elige un cliente y se calcula la ganancia esperada con sus importaciones activas.
7. Ingreso de una importación (solo `almacen`): desde la lista de productos, con cantidad, fecha estimada de salida y país de destino.

### Qué hace la app

| Funcionalidad | Rol | Dónde se ve |
|---|---|---|
| Login con cédula y contraseña, y cierre de sesión | Todos | `MVC/Controllers/LoginController.cs` (`Login`, `LogOut`) |
| Alta de usuarios con validación de cédula y contraseña | Admin | `LoginController.Create`, `Dominio/Clases/Usuario.cs` (`Validar`) |
| Listado de productos con la cantidad en depósito | Usuario con sesión | `MVC/Controllers/ProductoController.cs` |
| Ingreso de una importación (cantidad, fecha de salida, país de destino) | Almacén | `MVC/Controllers/ImportacionController.cs` (`Create`) |
| Listado de clientes y previsión de ganancia de cada uno | Admin | `MVC/Controllers/ClienteController.cs`, `Servicio/ServicioCliente.svc.cs` (`CalcularGanancia`) |
| Exportar clientes, usuarios, productos e importaciones a archivos `.txt` separados por `#` | Admin | `LoginController.Archivos` |

## Temas que trabaja

- **Arquitectura en capas**: la web (`MVC`) no accede a la base. Llama a servicios WCF (`Servicio`), que usan los repositorios del dominio (`Dominio`).
- **ASP.NET MVC 5**: controladores, vistas Razor con un `_Layout` compartido, rutas (`MVC/App_Start/RouteConfig.cs`) y *bundles* de scripts y estilos (`MVC/App_Start/BundleConfig.cs`).
- **ViewModels y Data Annotations**: `MVC/ViewModels/*` usan `[Required]`, `[Display]` y `[DataType]` para las etiquetas, el formato de fechas y la validación.
- **Validación del lado cliente** con jQuery Validation y *unobtrusive validation* (`@Scripts.Render("~/bundles/jqueryval")` en `Views/Login/Login.cshtml`, `Views/Login/Create.cshtml` e `Views/Importacion/Create.cshtml`).
- **Validación del lado servidor y reglas de negocio**: expresión regular para la contraseña (al menos 6 caracteres, una mayúscula, una minúscula y un número) en `Usuario.Validar`, prohibición del carácter `#` en `LoginController.Create` y cálculo de días y antigüedad en `Importacion.CalcularDias` y `Cliente.Descuento`.
- **Sesiones y autorización por rol**: `Session["Rol"]` se guarda al iniciar sesión, y cada acción comprueba el rol (`ADMIN`, `ALMACEN`) antes de mostrar la página (`ClienteController`, `ImportacionController`, `ProductoController`). El menú de `Views/Shared/_Layout.cshtml` cambia según el rol.
- **Servicios WCF (SOAP)**: contratos `[ServiceContract]` / `[OperationContract]` en `Servicio/IServicio*.cs`, DTO con `[DataContract]` en `Servicio/DTO/`, y los proxies generados en `MVC/Connected Services/`.
- **ADO.NET**: la clase base `Dominio/Persistente.cs` arma la conexión con `ConfigurationManager` y ejecuta comandos con `SqlConnection`, `SqlCommand`, `SqlDataReader` y `SqlTransaction`.
- **Patrón Repositorio con interfaces genéricas**: `Dominio/Interfaces/IRepositorio.cs` (`IRepositorio<T>`) y sus implementaciones en `Dominio/Repositorio/`.
- **Consultas SQL parametrizadas** (`@CI`, `@PASSWORD`…) en `RepositorioUsuario.cs`, y consultas que cruzan varias tablas (incluido un `LEFT JOIN` con `GROUP BY` y `SUM` para el stock) en `RepositorioImportacion.cs` y `RepositorioProducto.cs`.
- **Modelo de datos relacional**: tablas, claves primarias, claves foráneas, restricciones `UNIQUE` y datos de prueba en [`creacion de tablas.sql`](creacion%20de%20tablas.sql).
- **Listas desplegables** con `SelectListItem` (países en `ImportacionController.Paises`, roles en `LoginController.Roles`).
- **Escritura de archivos** con `StreamWriter` y `Path.Combine` (`LoginController.crearArchivo*`).
- **Análisis y diseño**: requisitos funcionales (resumidos arriba) y diagrama de clases UML (`Diagrama_obligatorio.asta`).

## Stack

- C# con .NET Framework 4.6.1
- ASP.NET MVC 5.2 con Razor
- WCF (`basicHttpBinding`) para la capa de servicios
- ADO.NET con SQL Server Express
- Bootstrap 3 y jQuery (con jQuery Validation)
- Visual Studio

## Estructura

```
PortLog.sln
├── MVC/                    Web ASP.NET MVC: controladores, vistas, ViewModels y proxies WCF (Connected Services)
├── Servicio/               Servicios WCF (.svc) y DTO que expone a la web
├── Dominio/                Clases de negocio, interfaces de repositorio, repositorios ADO.NET y Persistente.cs
├── PortLog/                Proyecto de consola de la plantilla inicial (vacío)
├── creacion de tablas.sql  Crea la base PortLog, las tablas y carga datos de prueba
├── docs/                   GIF de las demos y docs/demo-db/portlog-demo.sql (base con datos inventados)
└── Diagrama_obligatorio.asta  Diagrama UML (Astah)
```

## Cómo correrla

Necesita **Windows**, **Visual Studio** con la carga de trabajo "Desarrollo web y ASP.NET" (con el Developer Pack de .NET Framework 4.6.1) y **SQL Server Express**.

1. Crear la base: abrir `creacion de tablas.sql` en SQL Server Management Studio y ejecutar la parte de creación y carga. El script crea la base `PortLog` y usuarios de prueba (rol `admin` y rol `almacen`). El archivo también tiene consultas de prueba sueltas que no hace falta correr.
2. Revisar la cadena de conexión `con` en `MVC/Web.config` y `Servicio/Web.config`. Apunta a una instancia local `(local)\SQLEXPRESS` con autenticación de Windows; si tu instancia tiene otro nombre, cambiala ahí (no subas tus credenciales).
3. En Visual Studio, configurar **varios proyectos de inicio**: `Servicio` y `MVC`. La web busca los servicios en `http://localhost:56442/`, el puerto que tiene configurado el proyecto `Servicio`.
4. Restaurar los paquetes NuGet, compilar y ejecutar. La web abre en `http://localhost:50663/`; el login está en `/Login/Login`.

### Limitaciones

- Para probarla sin SQL Server Express, se puede usar LocalDB (ver [Demo](#demo)).
- Sin base de datos y sin el proyecto `Servicio` corriendo, solo funcionan las páginas que no consultan datos (inicio y formulario de login con su validación).
- Es un trabajo de facultad de 2020: las contraseñas se guardan en texto plano, la autorización se resuelve a mano con `Session["Rol"]` y varias operaciones de los repositorios quedaron sin implementar (`NotImplementedException`). No está pensada para usarse en producción.
- Las fechas del script SQL usan formato `dd/mm/aaaa`, así que dependen del idioma configurado en SQL Server.

## Relación con PortLogV2

[PortLogV2](https://github.com/Gurizzo/PortLogV2) es la **segunda entrega** del mismo obligatorio: rehace el acceso a datos con **Entity Framework** y agrega una Web API. Este repo es la primera versión, con ADO.NET y WCF.

## Código original (sin IA)

La rama [`codigo-sin-ia-legacy`](https://github.com/Gurizzo/PortLog/tree/codigo-sin-ia-legacy) tiene el código **tal como lo escribí yo en 2020, sin IA**. Parte del commit `bdbd171`, el último hecho a mano, y después tiene un único commit que quita `Documentacion.pdf` por tener datos personales. Ese commit no toca código.

La rama por defecto (`master`) tiene cambios hechos **con ayuda de IA desde el 10/12/2026**:

- Actualización de dependencias por alertas de seguridad de Dependabot: Bootstrap 3.3.7 → 3.4.1, jQuery 3.3.1 → 3.7.1, jQuery Validation 1.17.0 → 1.21.0 y Newtonsoft.Json 11.0.1 → 13.0.4, sin cambios en las vistas.
- Este README, las demos en GIF y la base de demostración con datos inventados (`docs/`).
- Se quitó `Documentacion.pdf` por tener datos personales.

El código original está publicado como el Release **`sin-ia`**, y la versión actual como **`v1.0.0`**.

Para ver solo lo que hice yo, mirá esa rama o compará las dos: [`codigo-sin-ia-legacy...master`](https://github.com/Gurizzo/PortLog/compare/codigo-sin-ia-legacy...master).
