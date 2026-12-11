using System.Security.Claims;
using Microsoft.EntityFrameworkCore;

namespace Banquillo.Api;

/// Gestión de clubes y usuarios. Los clubes son cosa del administrador general;
/// cada administrador de club gestiona los entrenadores y coordinadores del suyo.
/// Desde aquí no se pueden crear, cambiar ni borrar administradores generales
/// (solo con create-admin).
public static class Admin
{
    /// `null` para el administrador general, que no está limitado a un club.
    static Guid? OwnClub(ClaimsPrincipal me) => me.Role() == "admin" ? null : me.ClubId()!.Value;

    public static void MapAdmin(this WebApplication app)
    {
        // El grupo admite también al coordinador (asigna entrenadores); lo demás exige "manager".
        var admin = app.MapGroup("/api/admin").WithTags("Administración").RequireAuthorization("assigners");

        admin.MapGet("/clubs", async (Schema db) =>
            await db.Clubs
                .OrderBy(c => c.Name)
                .Select(c => new ClubRow
                {
                    Id = c.Id,
                    Name = c.Name,
                    Status = c.Status,
                    // Quién lo gestiona, para saber a quién se aprueba.
                    ContactName = db.Accounts.Where(u => u.ClubId == c.Id && u.Role == "club_admin")
                        .OrderBy(u => u.Email).Select(u => u.FullName).FirstOrDefault() ?? "",
                    ContactEmail = db.Accounts.Where(u => u.ClubId == c.Id && u.Role == "club_admin")
                        .OrderBy(u => u.Email).Select(u => u.Email).FirstOrDefault() ?? "",
                })
                .AsNoTracking()
                .ToListAsync())
            .RequireAuthorization("admin")
            .WithSummary("Clubes").Produces<ClubRow[]>();

        // El catálogo es común a todos los clubes: solo el administrador general.
        admin.MapPut("/categories/{id:guid}", (Guid id, CategoryInput body, Schema db) =>
        {
            var name = (body.Name ?? "").Trim();
            var football = body.Football;
            if (name.Length is 0 or > 100 || football is not (7 or 11))
                return Task.FromResult(Results.BadRequest());
            return Endpoints.Write(db, async () =>
            {
                var old = await db.Categories.Where(c => c.Id == id)
                    .Select(c => c.Name).FirstOrDefaultAsync();
                if (old is null)
                {
                    db.Categories.Add(new Category { Id = id, Name = name, Football = football });
                    await db.SaveChangesAsync();
                }
                else
                {
                    await db.Categories.Where(c => c.Id == id).ExecuteUpdateAsync(s => s
                        .SetProperty(c => c.Name, name)
                        .SetProperty(c => c.Football, football));
                    // Los equipos guardan el nombre: se renombra con la categoría.
                    if (old != name)
                    {
                        var now = DateTimeOffset.UtcNow;
                        await db.Teams.Where(t => t.Category == old).ExecuteUpdateAsync(s => s
                            .SetProperty(t => t.Category, name)
                            .SetProperty(t => t.UpdatedAt, now));
                    }
                }
                return Results.NoContent();
            });
        })
            .RequireAuthorization("admin")
            .WithSummary("Crear o cambiar una categoría").Produces(204).Produces(400).Produces(409);

        // No se borra una categoría con equipos.
        admin.MapDelete("/categories/{id:guid}", (Guid id, Schema db) =>
            Endpoints.Write(db, async () =>
            {
                var used = await (
                    from t in db.Teams
                    join k in db.Categories on t.Category equals k.Name
                    where k.Id == id
                    select t.Id).AnyAsync();
                if (used) return Results.Conflict();
                await db.Categories.Where(c => c.Id == id).ExecuteDeleteAsync();
                return Results.NoContent();
            }))
            .RequireAuthorization("admin")
            .WithSummary("Borrar una categoría sin equipos").Produces(204).Produces(409);

        admin.MapPost("/clubs", (ClubInput body, Schema db) =>
        {
            var name = (body.Name ?? "").Trim();
            if (name.Length == 0) return Task.FromResult(Results.BadRequest());
            return Endpoints.Write(db, async () =>
            {
                db.Clubs.Add(new Club { Name = name, Status = "active" });
                await db.SaveChangesAsync();
                return Results.NoContent();
            });
        })
            .RequireAuthorization("admin")
            .WithSummary("Crear un club").Produces(204).Produces(400).Produces(409);

        admin.MapPost("/clubs/{id:guid}/approve", (Guid id, Schema db) =>
            Endpoints.Write(db, async () =>
            {
                var approved = await db.Clubs.Where(c => c.Id == id && c.Status == "pending")
                    .ExecuteUpdateAsync(s => s.SetProperty(c => c.Status, "active"));
                return approved == 0 ? Results.NotFound() : Results.NoContent();
            }))
            .RequireAuthorization("admin")
            .WithSummary("Aprobar un club pendiente").Produces(204).Produces(404);

        // Rechazar borra la solicitud y su cuenta. Un club activo no se borra.
        admin.MapDelete("/clubs/{id:guid}", (Guid id, Schema db) =>
            Endpoints.Write(db, async () =>
            {
                var deleted = await db.Clubs.Where(c => c.Id == id && c.Status == "pending")
                    .ExecuteDeleteAsync();
                return deleted == 0 ? Results.NotFound() : Results.NoContent();
            }))
            .RequireAuthorization("admin")
            .WithSummary("Rechazar un club pendiente").Produces(204).Produces(404);

        admin.MapGet("/users", async (Guid? club_id, ClaimsPrincipal me, Schema db) =>
        {
            // El administrador de club solo ve el suyo, pida lo que pida.
            if (OwnClub(me) is { } own) club_id = own;
            if (club_id is not { } club) return Results.BadRequest();
            // El coordinador solo necesita ver entrenadores para asignarlos.
            var onlyTrainers = me.Role() == "coordinator";
            var users = (await db.Accounts
                .Where(u => u.ClubId == club && (!onlyTrainers || u.Role == "trainer"))
                .OrderBy(u => u.Email)
                .Select(u => new UserRow
                {
                    Id = u.Id,
                    ClubId = club,
                    Email = u.Email,
                    FullName = u.FullName,
                    Role = u.Role,
                })
                .AsNoTracking()
                .ToListAsync()).ToDictionary(u => u.Id);
            var assigned = await db.TeamTrainers
                .Where(a => a.ClubId == club)
                .Select(a => new { a.UserId, a.TeamId })
                .AsNoTracking()
                .ToListAsync();
            foreach (var a in assigned.Where(a => users.ContainsKey(a.UserId)))
                users[a.UserId].TeamIds.Add(a.TeamId);
            return Results.Ok(users.Values);
        })
            .WithSummary("Usuarios de un club").Produces<UserRow[]>();

        admin.MapPost("/users", (NewUserInput body, ClaimsPrincipal me, Schema db) =>
        {
            var email = (body.Email ?? "").Trim();
            if (!email.Contains('@') || !CanGive(me, body.Role) || (body.Password?.Length ?? 0) < 8)
                return Task.FromResult(Results.BadRequest());
            return Endpoints.Write(db, async () =>
            {
                db.Accounts.Add(new Account
                {
                    ClubId = OwnClub(me) ?? body.ClubId, Email = email, Role = body.Role!,
                    PasswordHash = Auth.HashPassword(body.Password!), FullName = body.FullName ?? "",
                });
                await db.SaveChangesAsync();
                return Results.NoContent();
            });
        })
            .RequireAuthorization("manager")
            .WithSummary("Crear un usuario").Produces(204).Produces(400).Produces(409);

        // Cambiar la contraseña cierra las sesiones abiertas de esa cuenta.
        admin.MapPut("/users/{id:guid}", (Guid id, UserChanges body, ClaimsPrincipal me, Schema db) =>
        {
            var password = string.IsNullOrEmpty(body.Password) ? null : body.Password;
            if (!CanGive(me, body.Role) || password is { Length: < 8 })
                return Task.FromResult(Results.BadRequest());
            return Endpoints.Write(db, async () =>
            {
                var role = body.Role!;
                var name = body.FullName ?? "";
                var hash = password is null ? null : Auth.HashPassword(password);
                var changed = await db.ManageableUsers(OwnClub(me)).Where(u => u.Id == id)
                    .ExecuteUpdateAsync(s => s
                        .SetProperty(u => u.Role, role)
                        .SetProperty(u => u.FullName, name)
                        .SetProperty(u => u.PasswordHash, u => hash ?? u.PasswordHash));
                if (changed == 0) return Results.NotFound();
                if (role != "trainer")
                    await db.TeamTrainers.Where(a => a.UserId == id).ExecuteDeleteAsync();
                if (password is not null)
                    await db.RefreshTokens.Where(t => t.UserId == id).ExecuteDeleteAsync();
                return Results.NoContent();
            });
        })
            .RequireAuthorization("manager")
            .WithSummary("Cambiar un usuario").Produces(204).Produces(400).Produces(404);

        admin.MapDelete("/users/{id:guid}", (Guid id, ClaimsPrincipal me, Schema db) =>
            Endpoints.Write(db, async () =>
            {
                // Si la cuenta no se puede borrar, la transacción se deshace entera.
                await db.TeamTrainers.Where(a => a.UserId == id).ExecuteDeleteAsync();
                var deleted = await db.ManageableUsers(OwnClub(me)).Where(u => u.Id == id)
                    .ExecuteDeleteAsync();
                return deleted == 0 ? Results.NotFound() : Results.NoContent();
            }))
            .RequireAuthorization("manager")
            .WithSummary("Eliminar un usuario").Produces(204).Produces(404);

        // Sustituye los equipos de un entrenador. La clave compuesta impide
        // asignarle un equipo de otro club.
        admin.MapPut("/users/{id:guid}/teams", (Guid id, AssignedTeams body, ClaimsPrincipal me, Schema db) =>
            Endpoints.Write(db, async () =>
            {
                var club = await db.ManageableUsers(OwnClub(me))
                    .Where(u => u.Id == id && u.Role == "trainer")
                    .Select(u => u.ClubId).FirstOrDefaultAsync();
                if (club is null) return Results.NotFound();
                var wanted = (body.TeamIds ?? []).Distinct().ToList();
                // Todos los equipos deben existir y ser del club del entrenador.
                var own = await db.Teams.Where(t => t.ClubId == club && wanted.Contains(t.Id))
                    .CountAsync();
                if (own != wanted.Count) return Results.BadRequest();
                await db.TeamTrainers.Where(a => a.UserId == id).ExecuteDeleteAsync();
                db.TeamTrainers.AddRange(wanted.Select(team =>
                    new TeamTrainer { ClubId = club.Value, TeamId = team, UserId = id }));
                await db.SaveChangesAsync();
                return Results.NoContent();
            }))
            .WithSummary("Asignar equipos a un entrenador").Produces(204).Produces(400).Produces(404).Produces(409);
    }

    // Solo el administrador general nombra administradores de club.
    static bool CanGive(ClaimsPrincipal me, string? role) =>
        role is "coordinator" or "trainer" || (role == "club_admin" && me.Role() == "admin");
}
