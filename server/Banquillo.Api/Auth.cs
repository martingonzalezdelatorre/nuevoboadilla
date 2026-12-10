using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;

namespace Banquillo.Api;

public static class Auth
{
    public const string Issuer = "banquillo";
    static readonly PasswordHasher<string> Hasher = new();
    // Para tardar lo mismo cuando el correo no existe.
    static readonly string DummyHash = Hasher.HashPassword("", Guid.NewGuid().ToString());

    public static SymmetricSecurityKey Key(IConfiguration config)
    {
        var key = config["Jwt:Key"] ?? "";
        if (Encoding.UTF8.GetByteCount(key) < 32)
            throw new InvalidOperationException("Configura Jwt:Key con al menos 32 caracteres.");
        return new SymmetricSecurityKey(Encoding.UTF8.GetBytes(key));
    }

    public static string HashPassword(string password) => Hasher.HashPassword("", password);

    public static bool VerifyPassword(string hash, string password) =>
        Hasher.VerifyHashedPassword("", hash, password) != PasswordVerificationResult.Failed;

    public static Guid UserId(this ClaimsPrincipal p) => Guid.Parse(p.FindFirstValue("sub")!);
    public static Guid? ClubId(this ClaimsPrincipal p) =>
        Guid.TryParse(p.FindFirstValue("club_id"), out var id) ? id : null;
    public static string Role(this ClaimsPrincipal p) => p.FindFirstValue("role") ?? "";
    public static Caller Who(this ClaimsPrincipal p) => new(p.Role(), p.ClubId(), p.UserId());

    /// El token solo dice quién es. El rol y el club se leen de la base en cada
    /// petición, así un cambio o una baja tienen efecto al momento.
    public static async Task LoadCaller(TokenValidatedContext context)
    {
        var db = context.HttpContext.RequestServices.GetRequiredService<Schema>();
        var user = await FindUser(db, context.Principal!.UserId());
        if (user is null)
        {
            context.Fail("El usuario ya no existe.");
            return;
        }
        var identity = (ClaimsIdentity)context.Principal!.Identity!;
        identity.AddClaim(new Claim("role", user.Role));
        if (user.ClubId is { } club) identity.AddClaim(new Claim("club_id", club.ToString()));
    }

    public static Task<User?> FindUser(Schema db, Guid id) =>
        db.UsersWithClub().Where(u => u.Id == id).FirstOrDefaultAsync();

    public static void MapAuth(this WebApplication app)
    {
        var auth = app.MapGroup("/auth").WithTags("Sesión").RequireRateLimiting("auth");

        auth.MapPost("/login", async (LoginRequest body, Schema db, IConfiguration config) =>
        {
            var email = (body.Email ?? "").Trim();
            var user = await db.UsersWithClub().Where(u => u.Email == email).FirstOrDefaultAsync();
            var result = Hasher.VerifyHashedPassword(
                "", user?.PasswordHash ?? DummyHash, body.Password ?? "");
            if (user is null || result == PasswordVerificationResult.Failed)
                return Results.Unauthorized();
            // Solo se dice a quien conoce la contraseña.
            if (user.ClubStatus == "pending") return Results.StatusCode(StatusCodes.Status403Forbidden);
            return Results.Ok(await Session(db, user, config));
        })
            .WithSummary("Iniciar sesión").Produces<SessionResponse>().Produces(401).Produces(403);

        // Alta pública de un club. No inicia sesión: antes lo aprueba el administrador.
        auth.MapPost("/register-club", (RegisterClubInput body, Schema db) =>
        {
            var club = (body.ClubName ?? "").Trim();
            var name = (body.FullName ?? "").Trim();
            var email = (body.Email ?? "").Trim();
            var password = body.Password ?? "";
            if (!body.AcceptPrivacy
                || club.Length is 0 or > 200 || name.Length is 0 or > 200
                || email.Length > 256 || !email.Contains('@')
                || password.Length is < 8 or > 128)
                return Task.FromResult(Results.BadRequest());
            return Endpoints.Write(db, async () =>
            {
                var clubId = Guid.NewGuid();
                db.Clubs.Add(new Club
                {
                    Id = clubId, Name = club, Status = "pending",
                    PrivacyAcceptedAt = DateTimeOffset.UtcNow,
                });
                db.Accounts.Add(new Account
                {
                    ClubId = clubId, Email = email, PasswordHash = HashPassword(password),
                    Role = "club_admin", FullName = name,
                });
                await db.SaveChangesAsync();
                return Results.Accepted();
            });
        })
            .RequireRateLimiting("register")
            .WithSummary("Registrar un club (queda pendiente de aprobación)")
            .Produces(202).Produces(400).Produces(409).Produces(429);

        // El token de refresco es de un solo uso: se cambia en cada renovación.
        // Si dos peticiones llegan a la vez con el mismo, solo una consigue borrarlo.
        auth.MapPost("/refresh", async (RefreshRequest body, Schema db, IConfiguration config) =>
        {
            var hash = Sha(body.RefreshToken);
            var now = DateTimeOffset.UtcNow;
            var valid = db.RefreshTokens.Where(t => t.TokenHash == hash && t.ExpiresAt > now);
            var userId = await valid.Select(t => (Guid?)t.UserId).FirstOrDefaultAsync();
            if (userId is null || await valid.ExecuteDeleteAsync() == 0) return Results.Unauthorized();
            var user = await FindUser(db, userId.Value);
            return user is null ? Results.Unauthorized() : Results.Ok(await Session(db, user, config));
        })
            .WithSummary("Renovar la sesión").Produces<SessionResponse>().Produces(401);

        // Siempre responde igual, exista o no el correo, para no revelar cuentas.
        auth.MapPost("/forgot-password", async (ForgotRequest body, Schema db, IConfiguration config, Mailer mail) =>
        {
            var email = (body.Email ?? "").Trim();
            if (email.Length is 0 or > 256 || !email.Contains('@')) return Results.Accepted();
            var user = await db.UsersWithClub().Where(u => u.Email == email).FirstOrDefaultAsync();
            if (user is not null && user.ClubStatus != "pending")
            {
                var link = (config["App:ResetUrl"] ?? "http://localhost:5090/#/restablecer")
                    + "?token=" + Uri.EscapeDataString(ResetToken(user, config));
                await mail.SendAsync(email, "Restablece tu contraseña de Banquillo",
                    $"Hola {user.FullName},\n\nPulsa el enlace para elegir una contraseña nueva " +
                    $"(caduca en 1 hora y sirve una sola vez):\n\n{link}\n\n" +
                    "Si no lo has pedido tú, ignora este correo.");
            }
            return Results.Accepted();
        })
            .RequireRateLimiting("register")
            .WithSummary("Pedir el correo de recuperación de la contraseña").Produces(202).Produces(429);

        auth.MapPost("/reset-password", async (ResetRequest body, Schema db, IConfiguration config) =>
        {
            var password = body.Password ?? "";
            if (password.Length is < 8 or > 128 || !ReadResetToken(body.Token, config, out var id, out var mark))
                return Results.BadRequest();
            var user = await FindUser(db, id);
            // Con la contraseña cambiada, la huella ya no coincide: el enlace sirve una vez.
            if (user is null || Mark(user.PasswordHash) != mark) return Results.BadRequest();
            var hash = HashPassword(password);
            await db.Accounts.Where(a => a.Id == id)
                .ExecuteUpdateAsync(s => s.SetProperty(a => a.PasswordHash, hash));
            await db.RefreshTokens.Where(t => t.UserId == id).ExecuteDeleteAsync();
            return Results.NoContent();
        })
            .WithSummary("Elegir una contraseña nueva con el enlace del correo")
            .Produces(204).Produces(400);

        auth.MapPost("/logout", async (RefreshRequest body, Schema db) =>
        {
            var hash = Sha(body.RefreshToken);
            await db.RefreshTokens.Where(t => t.TokenHash == hash).ExecuteDeleteAsync();
            return Results.NoContent();
        })
            .WithSummary("Cerrar la sesión").Produces(204);
    }

    const string ResetAudience = "banquillo-reset";

    static string Mark(string passwordHash) =>
        Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(passwordHash)))[..16];

    /// Token firmado de un solo uso (lleva la huella de la contraseña actual) y
    /// una hora de vida. Con otra audiencia, no vale como token de sesión.
    static string ResetToken(User user, IConfiguration config) =>
        new JwtSecurityTokenHandler().WriteToken(new JwtSecurityToken(
            Issuer, ResetAudience,
            [new Claim("sub", user.Id.ToString()), new Claim("mark", Mark(user.PasswordHash))],
            expires: DateTime.UtcNow.AddHours(1),
            signingCredentials: new SigningCredentials(Key(config), SecurityAlgorithms.HmacSha256)));

    static bool ReadResetToken(string? token, IConfiguration config, out Guid id, out string mark)
    {
        id = Guid.Empty;
        mark = "";
        if (string.IsNullOrEmpty(token)) return false;
        try
        {
            var principal = new JwtSecurityTokenHandler { MapInboundClaims = false }.ValidateToken(token,
                new TokenValidationParameters
                {
                    ValidIssuer = Issuer, ValidAudience = ResetAudience,
                    IssuerSigningKey = Key(config), ClockSkew = TimeSpan.Zero,
                }, out _);
            mark = principal.FindFirstValue("mark") ?? "";
            return Guid.TryParse(principal.FindFirstValue("sub"), out id) && mark.Length > 0;
        }
        catch (Exception)
        {
            return false;
        }
    }

    public static byte[] Sha(string? value) => SHA256.HashData(Encoding.UTF8.GetBytes(value ?? ""));

    static async Task<SessionResponse> Session(Schema db, User user, IConfiguration config)
    {
        var expires = DateTime.UtcNow.AddHours(1);
        var jwt = new JwtSecurityToken(
            Issuer, Issuer,
            [new Claim("sub", user.Id.ToString())],
            expires: expires,
            signingCredentials: new SigningCredentials(Key(config), SecurityAlgorithms.HmacSha256));

        var refresh = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
        var now = DateTimeOffset.UtcNow;
        await db.RefreshTokens.Where(t => t.UserId == user.Id && t.ExpiresAt <= now).ExecuteDeleteAsync();
        db.RefreshTokens.Add(new RefreshToken
        {
            TokenHash = Sha(refresh), UserId = user.Id, ExpiresAt = now.AddDays(60),
        });
        await db.SaveChangesAsync();

        return new SessionResponse(
            new JwtSecurityTokenHandler().WriteToken(jwt),
            refresh,
            new DateTimeOffset(expires).ToUnixTimeSeconds(),
            user.Profile());
    }
}
