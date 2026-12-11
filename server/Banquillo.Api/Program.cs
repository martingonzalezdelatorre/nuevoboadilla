using System.Net;
using System.Text.Json;
using System.Threading.RateLimiting;
using Banquillo.Api;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.HttpOverrides;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;

var builder = WebApplication.CreateBuilder(args);
var connection = builder.Configuration.GetConnectionString("Banquillo");
builder.Services.AddDbContext<Schema>(o => o.UseSqlServer(connection));
builder.Services.AddSingleton<Mailer>();

if (args is ["create-user" or "create-admin", ..])
{
    await using var db = new Schema(Schema.Options(connection));
    return await CreateUser.RunAsync(args, db);
}

if (args is ["set-password", ..])
{
    await using var db = new Schema(Schema.Options(connection));
    return await CreateUser.SetPasswordAsync(args, db);
}

if (args is ["migrate"])
{
    return await Migrate.RunAsync(connection);
}

var key = Auth.Key(builder.Configuration);
builder.Services.AddDocs();
builder.Services.ConfigureHttpJsonOptions(o =>
    o.SerializerOptions.PropertyNamingPolicy = JsonNamingPolicy.SnakeCaseLower);
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme).AddJwtBearer(o =>
{
    o.MapInboundClaims = false;
    o.Events = new JwtBearerEvents { OnTokenValidated = Auth.LoadCaller };
    o.TokenValidationParameters = new TokenValidationParameters
    {
        ValidIssuer = Auth.Issuer,
        ValidAudience = Auth.Issuer,
        IssuerSigningKey = key,
        RoleClaimType = "role",
    };
});
builder.Services.AddAuthorizationBuilder()
    .AddPolicy("trainer", p => p.RequireRole("trainer"))
    // Guardar partidos (también importar el calendario desde el panel).
    .AddPolicy("match_writers", p => p.RequireRole("trainer", "club_admin", "coordinator"))
    .AddPolicy("admin", p => p.RequireRole("admin"))
    .AddPolicy("manager", p => p.RequireRole("admin", "club_admin"))
    // Quién asigna entrenadores a equipos.
    .AddPolicy("assigners", p => p.RequireRole("admin", "club_admin", "coordinator"))
    // Crear y editar equipos: no los entrenadores.
    .AddPolicy("team_managers", p => p.RequireRole("club_admin", "coordinator"))
    // Plantillas (alta, importación, edición) y descarga de la federación.
    .AddPolicy("teams", p => p.RequireRole("trainer", "club_admin", "coordinator"));

// Detrás de un proxy, la IP del cliente llega en X-Forwarded-For. Solo se cree
// al proxy local y a los que se indiquen en Proxy:Known.
builder.Services.Configure<ForwardedHeadersOptions>(o =>
{
    o.ForwardedHeaders = ForwardedHeaders.XForwardedFor | ForwardedHeaders.XForwardedProto;
    foreach (var ip in builder.Configuration.GetSection("Proxy:Known").Get<string[]>() ?? [])
        o.KnownProxies.Add(IPAddress.Parse(ip));
});

// Freno a los intentos de adivinar contraseñas.
builder.Services.AddRateLimiter(o =>
{
    o.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    o.AddPolicy("auth", http => RateLimitPartition.GetFixedWindowLimiter(
        http.Connection.RemoteIpAddress?.ToString() ?? "",
        _ => new FixedWindowRateLimiterOptions { PermitLimit = 20, Window = TimeSpan.FromMinutes(1) }));
    // El registro es público y crea filas: mucho más estricto.
    o.AddPolicy("register", http => RateLimitPartition.GetFixedWindowLimiter(
        http.Connection.RemoteIpAddress?.ToString() ?? "",
        _ => new FixedWindowRateLimiterOptions { PermitLimit = 5, Window = TimeSpan.FromHours(1) }));
});

// El panel web se sirve desde otro origen. En desarrollo vale cualquier localhost.
var origins = builder.Configuration.GetSection("Cors:Origins").Get<string[]>() ?? [];
var development = builder.Environment.IsDevelopment();
builder.Services.AddCors(o => o.AddDefaultPolicy(p => p
    .SetIsOriginAllowed(origin => origins.Contains(origin)
        || (development && new Uri(origin).IsLoopback))
    .AllowAnyHeader()
    .AllowAnyMethod()));

var app = builder.Build();
app.UseForwardedHeaders();
app.UseCors();
app.UseRateLimiter();
app.UseAuthentication();
app.UseAuthorization();
app.MapAuth();
app.MapData();
app.MapAdmin();
app.MapPlayers();
app.MapFederation();
// La documentación se publica en desarrollo; fuera, solo con Docs:Enabled=true.
if (development || app.Configuration.GetValue<bool>("Docs:Enabled")) app.MapDocs();
await app.RunAsync();
return 0;
