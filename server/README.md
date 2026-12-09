# Banquillo · API

ASP.NET Core 10 sobre SQL Server. Sustituye a Supabase: inicio de sesión,
permisos por club y rol, y los datos que usan la app y el panel.

## Roles y privacidad

| Rol | Ve | Puede cambiar |
|---|---|---|
| `admin` (sin club) | todos los clubes | clubes, usuarios y equipos de cada entrenador |
| `club_admin` | todo su club | equipos, entrenadores y coordinadores de su club |
| `coordinator` | todo su club | nada |
| `trainer` | solo sus equipos | solo sus equipos, partidos y alineaciones |

- Un club que se registra solo queda **pendiente**: no puede entrar hasta que el
  administrador lo aprueba en el panel.
- Cada cuenta (correo) pertenece a un único club.
- El equipo que un entrenador sube por primera vez queda asignado a él. El
  administrador puede asignar o quitar equipos desde el panel.
- El rol y el club se leen de la base en cada petición: una baja o un cambio de
  rol tienen efecto al momento.

## 1. Configuración

No guardes secretos en `appsettings.json`. Usa variables de entorno:

```bash
export ConnectionStrings__Banquillo='Server=tu-servidor,1433;Database=banquillo;User Id=banquillo_api;Password=...;Encrypt=True'
```

```bash
export Jwt__Key="$(openssl rand -base64 48)"
```

La clave firma las sesiones: genérala una vez y consérvala. En producción
define también `Cors__Origins__0=https://tu-panel`.

Si el servidor usa un certificado propio, instálalo como de confianza o añade
`TrustServerCertificate=True` solo en una red de confianza.

## 2. Base de datos (code first)

El esquema está en `Banquillo.Api/Schema.cs` y se aplica con migraciones de
EF Core. Desde `Banquillo.Api/`:

```bash
dotnet run -- migrate
```

Muestra la base de destino, la crea si no existe (con permiso para ello) y
aplica lo pendiente. Una base creada con el antiguo `schema.sql` se adopta sin
perder datos.

Para migrar hace falta un usuario que pueda crear tablas. Para ejecutar la API
basta con leer y escribir (`db_datareader` y `db_datawriter`).

Después de cambiar `Schema.cs`, crea la migración desde `server/` y revísala:

```bash
dotnet tool restore
```

```bash
dotnet dotnet-ef migrations add NombreDelCambio --project Banquillo.Api
```

## 3. Primer administrador

Desde `Banquillo.Api/`. Pide la contraseña:

```bash
dotnet run -- create-admin admin@ejemplo.com "Nombre"
```

Los clubes y sus usuarios se crean después en el panel (**Administración**).

Para cambiar la contraseña de una cuenta (también la del administrador):

```bash
dotnet run -- set-password admin@ejemplo.com
```

## 4. Arrancar

```bash
ASPNETCORE_ENVIRONMENT=Development dotnet run --urls http://localhost:5080
```

Detrás de un proxy en otra máquina, indica su IP en `Proxy__Known__0`; si no,
todos los visitantes compartirían el mismo límite de intentos.

En desarrollo se acepta el panel desde cualquier puerto de `localhost`. Para los
móviles, publica la API con HTTPS (`dotnet publish -c Release`, detrás de IIS,
nginx o Azure App Service).

## Documentación

Con la API en desarrollo: **http://localhost:5080/scalar** (documento OpenAPI en
`/openapi/v1.json`). Para probar peticiones, llama a `/auth/login` y pega el
`access_token` en «Authentication». Fuera de desarrollo está desactivada; se
activa con `Docs__Enabled=true`.

## Endpoints

| Método | Ruta | Quién |
|---|---|---|
| POST | `/auth/login`, `/auth/refresh`, `/auth/logout` | cualquiera |
| POST | `/auth/register-club` (5 por hora e IP) | cualquiera |
| GET | `/api/me`, `/api/teams`, `/api/matches`, `/api/matches/{id}/lineup` | según el rol |
| PUT | `/api/teams/{id}` | entrenador del equipo, club_admin |
| PUT | `/api/matches/{id}` (con alineación) | entrenador del equipo |
| GET | `/api/teams/{id}/players` | según el rol |
| GET | `/api/categories` (nombre y fútbol 7 u 11) | cualquiera con sesión |
| PUT, DELETE | `/api/admin/categories/{id}` | admin |
| POST, PUT, DELETE | `/api/teams/{id}/players`, `/api/players/{id}` | entrenador del equipo, club_admin |
| POST | `/api/federation-page` (solo webs de `Import:Hosts`, por defecto `rffm.es`) | entrenador, club_admin |
| GET, POST | `/api/admin/clubs` | admin |
| POST, DELETE | `/api/admin/clubs/{id}/approve`, `/api/admin/clubs/{id}` (rechazar) | admin |
| GET, POST | `/api/admin/users` | admin, club_admin |
| PUT, DELETE | `/api/admin/users/{id}`, `/api/admin/users/{id}/teams` | admin, club_admin |

## Comprobar la privacidad

Con la API en marcha sobre una base de **pruebas** y un administrador creado:

```bash
API_URL=http://localhost:5080 ADMIN_EMAIL=admin@ejemplo.com python3 tests/check_privacy.py
```
