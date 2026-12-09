using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using Dapper;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Identity;
using Microsoft.IdentityModel.Tokens;

namespace Banquillo.Api;

public static class Auth
{
    public const string Issuer = "banquillo";
    static readonly PasswordHasher<string> Hasher = new();
    // Para tardar lo mismo cuando el correo no existe.
    static readonly string DummyHash = Hasher.HashPassword("", Guid.NewGuid().ToString());

    const string SelectUser = """
        SELECT u.id, u.club_id, COALESCE(c.name, N'') AS club_name, u.role, u.full_name,
               u.password_hash, COALESCE(c.status, N'active') AS club_status
        FROM dbo.users u LEFT JOIN dbo.clubs c ON c.id = u.club_id
        """;

    public static SymmetricSecurityKey Key(IConfiguration config)
    {
        var key = config["Jwt:Key"] ?? "";
        if (Encoding.UTF8.GetByteCount(key) < 32)
            throw new InvalidOperationException("Configura Jwt:Key con al menos 32 caracteres.");
        return new SymmetricSecurityKey(Encoding.UTF8.GetBytes(key));
    }

    public static string HashPassword(string password) => Hasher.HashPassword("", password);

    public static Guid UserId(this ClaimsPrincipal p) => Guid.Parse(p.FindFirstValue("sub")!);
    public static Guid? ClubId(this ClaimsPrincipal p) =>
        Guid.TryParse(p.FindFirstValue("club_id"), out var id) ? id : null;
    public static string Role(this ClaimsPrincipal p) => p.FindFirstValue("role") ?? "";

    /// El token solo dice quién es. El rol y el club se leen de la base en cada
    /// petición, así un cambio o una baja tienen efecto al momento.
    public static async Task LoadCaller(TokenValidatedContext context)
    {
        var db = context.HttpContext.RequestServices.GetRequiredService<Db>();
        await using var c = await db.OpenAsync();
        var user = await FindUser(c, context.Principal!.UserId());
        if (user is null)
        {
            context.Fail("El usuario ya no existe.");
            return;
        }
        var identity = (ClaimsIdentity)context.Principal!.Identity!;
        identity.AddClaim(new Claim("role", user.Role));
        if (user.ClubId is { } club) identity.AddClaim(new Claim("club_id", club.ToString()));
    }

    public static Task<User?> FindUser(System.Data.IDbConnection c, Guid id) =>
        c.QuerySingleOrDefaultAsync<User>($"{SelectUser} WHERE u.id = @id", new { id });

    public static void MapAuth(this WebApplication app)
    {
        var auth = app.MapGroup("/auth").WithTags("Sesión").RequireRateLimiting("auth");

        auth.MapPost("/login", async (LoginRequest body, Db db, IConfiguration config) =>
        {
            await using var c = await db.OpenAsync();
            var user = await c.QuerySingleOrDefaultAsync<User>(
                $"{SelectUser} WHERE u.email = @email",
                new { email = (body.Email ?? "").Trim() });
            var result = Hasher.VerifyHashedPassword(
                "", user?.PasswordHash ?? DummyHash, body.Password ?? "");
            if (user is null || result == PasswordVerificationResult.Failed)
                return Results.Unauthorized();
            // Solo se dice a quien conoce la contraseña.
            if (user.ClubStatus == "pending") return Results.StatusCode(StatusCodes.Status403Forbidden);
            return Results.Ok(await Session(c, user, config));
        })
            .WithSummary("Iniciar sesión").Produces<SessionResponse>().Produces(401).Produces(403);

        // Alta pública de un club. No inicia sesión: antes lo aprueba el administrador.
        auth.MapPost("/register-club", (RegisterClubInput body, Db db) =>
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
            return Endpoints.Write(db, async (c, tx) =>
            {
                var clubId = await c.QuerySingleAsync<Guid>(
                    """
                    INSERT INTO dbo.clubs (name, status, privacy_accepted_at)
                    OUTPUT inserted.id VALUES (@club, N'pending', SYSDATETIMEOFFSET())
                    """,
                    new { club }, tx);
                await c.ExecuteAsync(
                    """
                    INSERT INTO dbo.users (club_id, email, password_hash, role, full_name)
                    VALUES (@clubId, @email, @hash, N'club_admin', @name)
                    """,
                    new { clubId, email, name, hash = HashPassword(password) }, tx);
                return Results.Accepted();
            });
        })
            .RequireRateLimiting("register")
            .WithSummary("Registrar un club (queda pendiente de aprobación)")
            .Produces(202).Produces(400).Produces(409).Produces(429);

        // El token de refresco es de un solo uso: se cambia en cada renovación.
        auth.MapPost("/refresh", async (RefreshRequest body, Db db, IConfiguration config) =>
        {
            await using var c = await db.OpenAsync();
            var userId = await c.QuerySingleOrDefaultAsync<Guid?>(
                """
                DELETE FROM dbo.refresh_tokens OUTPUT deleted.user_id
                WHERE token_hash = @hash AND expires_at > SYSDATETIMEOFFSET()
                """,
                new { hash = Sha(body.RefreshToken) });
            var user = userId is null ? null : await FindUser(c, userId.Value);
            return user is null ? Results.Unauthorized() : Results.Ok(await Session(c, user, config));
        })
            .WithSummary("Renovar la sesión").Produces<SessionResponse>().Produces(401);

        auth.MapPost("/logout", async (RefreshRequest body, Db db) =>
        {
            await using var c = await db.OpenAsync();
            await c.ExecuteAsync("DELETE FROM dbo.refresh_tokens WHERE token_hash = @hash",
                new { hash = Sha(body.RefreshToken) });
            return Results.NoContent();
        })
            .WithSummary("Cerrar la sesión").Produces(204);
    }

    static byte[] Sha(string? value) => SHA256.HashData(Encoding.UTF8.GetBytes(value ?? ""));

    static async Task<SessionResponse> Session(System.Data.IDbConnection c, User user, IConfiguration config)
    {
        var expires = DateTime.UtcNow.AddHours(1);
        var jwt = new JwtSecurityToken(
            Issuer, Issuer,
            [new Claim("sub", user.Id.ToString())],
            expires: expires,
            signingCredentials: new SigningCredentials(Key(config), SecurityAlgorithms.HmacSha256));

        var refresh = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
        await c.ExecuteAsync(
            """
            DELETE FROM dbo.refresh_tokens
            WHERE user_id = @userId AND expires_at <= SYSDATETIMEOFFSET();
            INSERT INTO dbo.refresh_tokens (token_hash, user_id, expires_at)
            VALUES (@hash, @userId, @until);
            """,
            new { userId = user.Id, hash = Sha(refresh), until = DateTimeOffset.UtcNow.AddDays(60) });

        return new SessionResponse(
            new JwtSecurityTokenHandler().WriteToken(jwt),
            refresh,
            new DateTimeOffset(expires).ToUnixTimeSeconds(),
            user.Profile());
    }
}
