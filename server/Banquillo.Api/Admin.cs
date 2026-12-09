using System.Security.Claims;
using Dapper;

namespace Banquillo.Api;

/// Gestión de clubes y usuarios. Los clubes son cosa del administrador general;
/// cada administrador de club gestiona los entrenadores y coordinadores del suyo.
/// Desde aquí no se pueden crear, cambiar ni borrar administradores generales
/// (solo con create-admin).
public static class Admin
{
    // Qué cuentas puede tocar quien pregunta. Con @mine (el club del
    // administrador de club) solo entrenadores y coordinadores de ese club: ni
    // la suya, ni otros administradores de club.
    const string Manageable = """
        role <> N'admin' AND (@mine IS NULL
            OR (club_id = @mine AND role IN (N'trainer', N'coordinator')))
        """;

    /// `null` para el administrador general, que no está limitado a un club.
    static Guid? OwnClub(ClaimsPrincipal me) => me.Role() == "admin" ? null : me.ClubId()!.Value;

    public static void MapAdmin(this WebApplication app)
    {
        var admin = app.MapGroup("/api/admin").WithTags("Administración").RequireAuthorization("manager");

        admin.MapGet("/clubs", async (Db db) =>
        {
            await using var c = await db.OpenAsync();
            return await c.QueryAsync<ClubRow>(
                """
                SELECT c.id, c.name, c.status, COALESCE(a.full_name, N'') AS contact_name,
                       COALESCE(a.email, N'') AS contact_email
                FROM dbo.clubs c
                OUTER APPLY (SELECT TOP 1 u.full_name, u.email FROM dbo.users u
                             WHERE u.club_id = c.id AND u.role = N'club_admin'
                             ORDER BY u.email) a
                ORDER BY c.name
                """);
        })
            .RequireAuthorization("admin")
            .WithSummary("Clubes").Produces<ClubRow[]>();

        // El catálogo es común a todos los clubes: solo el administrador general.
        admin.MapPut("/categories/{id:guid}", (Guid id, CategoryInput body, Db db) =>
        {
            var name = (body.Name ?? "").Trim();
            if (name.Length is 0 or > 100 || body.Football is not (7 or 11))
                return Task.FromResult(Results.BadRequest());
            return Endpoints.Write(db, async (c, tx) =>
            {
                var args = new { id, name, football = body.Football };
                var old = await c.QuerySingleOrDefaultAsync<string?>(
                    "SELECT name FROM dbo.categories WITH (UPDLOCK, HOLDLOCK) WHERE id = @id", args, tx);
                if (old is null)
                {
                    await c.ExecuteAsync(
                        "INSERT INTO dbo.categories (id, name, football) VALUES (@id, @name, @football)",
                        args, tx);
                }
                else
                {
                    await c.ExecuteAsync(
                        "UPDATE dbo.categories SET name = @name, football = @football WHERE id = @id",
                        args, tx);
                    // Los equipos guardan el nombre: se renombra con la categoría.
                    await c.ExecuteAsync(
                        """
                        UPDATE dbo.teams SET category = @name, updated_at = SYSDATETIMEOFFSET()
                        WHERE category = @old AND @old <> @name
                        """,
                        new { name, old }, tx);
                }
                return Results.NoContent();
            });
        })
            .RequireAuthorization("admin")
            .WithSummary("Crear o cambiar una categoría").Produces(204).Produces(400).Produces(409);

        // No se borra una categoría con equipos.
        admin.MapDelete("/categories/{id:guid}", (Guid id, Db db) =>
            Endpoints.Write(db, async (c, tx) =>
            {
                var used = await c.ExecuteScalarAsync<int>(
                    """
                    SELECT COUNT(*) FROM dbo.teams t JOIN dbo.categories k ON k.name = t.category
                    WHERE k.id = @id
                    """,
                    new { id }, tx);
                if (used > 0) return Results.Conflict();
                await c.ExecuteAsync("DELETE FROM dbo.categories WHERE id = @id", new { id }, tx);
                return Results.NoContent();
            }))
            .RequireAuthorization("admin")
            .WithSummary("Borrar una categoría sin equipos").Produces(204).Produces(409);

        admin.MapPost("/clubs", (ClubInput body, Db db) =>
        {
            var name = (body.Name ?? "").Trim();
            if (name.Length == 0) return Task.FromResult(Results.BadRequest());
            return Endpoints.Write(db, async (c, tx) =>
            {
                await c.ExecuteAsync("INSERT INTO dbo.clubs (name) VALUES (@name)", new { name }, tx);
                return Results.NoContent();
            });
        })
            .RequireAuthorization("admin")
            .WithSummary("Crear un club").Produces(204).Produces(400).Produces(409);

        admin.MapPost("/clubs/{id:guid}/approve", (Guid id, Db db) =>
            Endpoints.Write(db, async (c, tx) =>
            {
                var approved = await c.ExecuteAsync(
                    "UPDATE dbo.clubs SET status = N'active' WHERE id = @id AND status = N'pending'",
                    new { id }, tx);
                return approved == 0 ? Results.NotFound() : Results.NoContent();
            }))
            .RequireAuthorization("admin")
            .WithSummary("Aprobar un club pendiente").Produces(204).Produces(404);

        // Rechazar borra la solicitud y su cuenta. Un club activo no se borra.
        admin.MapDelete("/clubs/{id:guid}", (Guid id, Db db) =>
            Endpoints.Write(db, async (c, tx) =>
            {
                var deleted = await c.ExecuteAsync(
                    "DELETE FROM dbo.clubs WHERE id = @id AND status = N'pending'", new { id }, tx);
                return deleted == 0 ? Results.NotFound() : Results.NoContent();
            }))
            .RequireAuthorization("admin")
            .WithSummary("Rechazar un club pendiente").Produces(204).Produces(404);

        admin.MapGet("/users", async (Guid? club_id, ClaimsPrincipal me, Db db) =>
        {
            // El administrador de club solo ve el suyo, pida lo que pida.
            if (OwnClub(me) is { } own) club_id = own;
            if (club_id is null) return Results.BadRequest();
            await using var c = await db.OpenAsync();
            var users = (await c.QueryAsync<UserRow>(
                """
                SELECT id, club_id, email, full_name, role FROM dbo.users
                WHERE club_id = @club_id ORDER BY email
                """,
                new { club_id })).ToDictionary(u => u.Id);
            foreach (var (user, team) in await c.QueryAsync<(Guid, Guid)>(
                "SELECT user_id, team_id FROM dbo.team_trainers WHERE club_id = @club_id",
                new { club_id }))
            {
                users[user].TeamIds.Add(team);
            }
            return Results.Ok(users.Values);
        })
            .WithSummary("Usuarios de un club").Produces<UserRow[]>();

        admin.MapPost("/users", (NewUserInput body, ClaimsPrincipal me, Db db) =>
        {
            var email = (body.Email ?? "").Trim();
            if (!email.Contains('@') || !CanGive(me, body.Role) || (body.Password?.Length ?? 0) < 8)
                return Task.FromResult(Results.BadRequest());
            return Endpoints.Write(db, async (c, tx) =>
            {
                await c.ExecuteAsync(
                    """
                    INSERT INTO dbo.users (club_id, email, password_hash, role, full_name)
                    VALUES (@club, @email, @hash, @role, @name)
                    """,
                    new
                    {
                        club = OwnClub(me) ?? body.ClubId, email, role = body.Role,
                        hash = Auth.HashPassword(body.Password!), name = body.FullName ?? "",
                    },
                    tx);
                return Results.NoContent();
            });
        })
            .WithSummary("Crear un usuario").Produces(204).Produces(400).Produces(409);

        // Cambiar la contraseña cierra las sesiones abiertas de esa cuenta.
        admin.MapPut("/users/{id:guid}", (Guid id, UserChanges body, ClaimsPrincipal me, Db db) =>
        {
            var password = string.IsNullOrEmpty(body.Password) ? null : body.Password;
            if (!CanGive(me, body.Role) || password is { Length: < 8 })
                return Task.FromResult(Results.BadRequest());
            return Endpoints.Write(db, async (c, tx) =>
            {
                var changed = await c.ExecuteAsync(
                    $"""
                    UPDATE dbo.users
                    SET role = @role, full_name = @name, password_hash = COALESCE(@hash, password_hash)
                    WHERE id = @id AND {Manageable}
                    """,
                    new
                    {
                        id, mine = OwnClub(me), role = body.Role, name = body.FullName ?? "",
                        hash = password is null ? null : Auth.HashPassword(password),
                    },
                    tx);
                if (changed == 0) return Results.NotFound();
                if (body.Role != "trainer")
                    await c.ExecuteAsync("DELETE FROM dbo.team_trainers WHERE user_id = @id", new { id }, tx);
                if (password is not null)
                    await c.ExecuteAsync("DELETE FROM dbo.refresh_tokens WHERE user_id = @id", new { id }, tx);
                return Results.NoContent();
            });
        })
            .WithSummary("Cambiar un usuario").Produces(204).Produces(400).Produces(404);

        admin.MapDelete("/users/{id:guid}", (Guid id, ClaimsPrincipal me, Db db) =>
            Endpoints.Write(db, async (c, tx) =>
            {
                // Si la cuenta no se puede borrar, la transacción se deshace entera.
                await c.ExecuteAsync("DELETE FROM dbo.team_trainers WHERE user_id = @id", new { id }, tx);
                var deleted = await c.ExecuteAsync(
                    $"DELETE FROM dbo.users WHERE id = @id AND {Manageable}",
                    new { id, mine = OwnClub(me) }, tx);
                return deleted == 0 ? Results.NotFound() : Results.NoContent();
            }))
            .WithSummary("Eliminar un usuario").Produces(204).Produces(404);

        // Sustituye los equipos de un entrenador. La clave compuesta impide
        // asignarle un equipo de otro club.
        admin.MapPut("/users/{id:guid}/teams", (Guid id, AssignedTeams body, ClaimsPrincipal me, Db db) =>
            Endpoints.Write(db, async (c, tx) =>
            {
                var club = await c.QuerySingleOrDefaultAsync<Guid?>(
                    $"SELECT club_id FROM dbo.users WHERE id = @id AND role = N'trainer' AND {Manageable}",
                    new { id, mine = OwnClub(me) }, tx);
                if (club is null) return Results.NotFound();
                await c.ExecuteAsync("DELETE FROM dbo.team_trainers WHERE user_id = @id", new { id }, tx);
                await c.ExecuteAsync(
                    "INSERT INTO dbo.team_trainers (club_id, team_id, user_id) VALUES (@club, @team, @id)",
                    (body.TeamIds ?? []).Distinct().Select(team => new { club, team, id }),
                    tx);
                return Results.NoContent();
            }))
            .WithSummary("Asignar equipos a un entrenador").Produces(204).Produces(404).Produces(409);
    }

    // Solo el administrador general nombra administradores de club.
    static bool CanGive(ClaimsPrincipal me, string? role) =>
        role is "coordinator" or "trainer" || (role == "club_admin" && me.Role() == "admin");
}
