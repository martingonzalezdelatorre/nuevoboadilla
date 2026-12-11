using System.Security.Claims;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;

namespace Banquillo.Api;

public static class Endpoints
{
    public static void MapData(this WebApplication app)
    {
        // Todo se filtra por el club del token, nunca por lo que mande el cliente.
        var api = app.MapGroup("/api").WithTags("Datos").RequireAuthorization();

        api.MapGet("/me", async (ClaimsPrincipal me, Schema db) =>
        {
            var user = await Auth.FindUser(db, me.UserId());
            return user is null ? Results.NotFound() : Results.Ok(user.Profile());
        })
            .WithSummary("Mi perfil").Produces<ProfileResponse>();

        api.MapPut("/me", async (ProfileChanges body, ClaimsPrincipal me, Schema db) =>
        {
            var name = (body.FullName ?? "").Trim();
            if (name.Length is 0 or > 200) return Results.BadRequest();
            var id = me.UserId();
            var changed = await db.Accounts.Where(a => a.Id == id)
                .ExecuteUpdateAsync(s => s.SetProperty(a => a.FullName, name));
            return changed == 0 ? Results.NotFound() : Results.NoContent();
        })
            .WithSummary("Cambiar mi nombre").Produces(204).Produces(400).Produces(404);

        // Pide la contraseña actual. Cierra las demás sesiones de la cuenta y
        // conserva la del dispositivo que la cambia.
        api.MapPost("/me/password", async (PasswordChange body, ClaimsPrincipal me, Schema db) =>
        {
            if ((body.NewPassword?.Length ?? 0) is < 8 or > 128) return Results.BadRequest();
            var id = me.UserId();
            var user = await Auth.FindUser(db, id);
            if (user is null) return Results.NotFound();
            if (!Auth.VerifyPassword(user.PasswordHash, body.CurrentPassword ?? ""))
                return Results.StatusCode(StatusCodes.Status403Forbidden);
            var hash = Auth.HashPassword(body.NewPassword!);
            await db.Accounts.Where(a => a.Id == id)
                .ExecuteUpdateAsync(s => s.SetProperty(a => a.PasswordHash, hash));
            var keep = Auth.Sha(body.RefreshToken);
            await db.RefreshTokens.Where(t => t.UserId == id && t.TokenHash != keep).ExecuteDeleteAsync();
            return Results.NoContent();
        })
            .WithSummary("Cambiar mi contraseña").Produces(204).Produces(400).Produces(403);

        api.MapGet("/teams", async (Guid? club_id, ClaimsPrincipal me, Schema db) =>
            await db.VisibleTeams(me.Who(), club_id)
                .OrderBy(t => t.Name)
                .Select(t => new TeamRow
                {
                    Id = t.Id,
                    Name = t.Name,
                    Category = t.Category,
                    Division = t.Division,
                    Football = db.Categories.Where(k => k.Name == t.Category)
                        .Select(k => (int?)k.Football).FirstOrDefault(),
                })
                .AsNoTracking()
                .ToListAsync())
            .WithSummary("Equipos que puedo ver").Produces<TeamRow[]>();

        api.MapGet("/categories", async (Schema db) =>
            await db.Categories
                .OrderBy(k => k.Football).ThenBy(k => k.Name)
                .Select(k => new CategoryRow { Id = k.Id, Name = k.Name, Football = k.Football })
                .AsNoTracking()
                .ToListAsync())
            .WithSummary("Categorías y su tipo de fútbol").Produces<CategoryRow[]>();

        api.MapGet("/matches", async (Guid? club_id, ClaimsPrincipal me, Schema db) =>
        {
            var teams = db.VisibleTeams(me.Who(), club_id);
            return await (
                from m in db.Matches
                join t in teams on m.TeamId equals t.Id
                orderby m.Date
                select new MatchRow
                {
                    Id = m.Id,
                    TeamId = m.TeamId,
                    Opponent = m.Opponent,
                    Date = m.Date,
                    IsHome = m.IsHome,
                    Competition = m.Competition,
                    Status = m.Status,
                    Period = m.Period,
                    OurScore = m.OurScore,
                    RivalScore = m.RivalScore,
                    ClockSeconds = m.ClockSeconds,
                    Paused = m.Paused,
                    UpdatedAt = m.UpdatedAt,
                }).AsNoTracking().ToListAsync();
        })
            .WithSummary("Partidos que puedo ver").Produces<MatchRow[]>();

        api.MapGet("/matches/{id:guid}/lineup", async (Guid id, ClaimsPrincipal me, Schema db) =>
        {
            var teams = db.VisibleTeams(me.Who());
            return await (
                from p in db.LineupPlayers
                join m in db.Matches on p.MatchId equals m.Id
                join t in teams on m.TeamId equals t.Id
                where p.MatchId == id
                orderby p.Number
                select new LineupRow
                {
                    Id = p.Id,
                    MatchId = p.MatchId,
                    Number = p.Number,
                    Name = p.Name,
                    Position = p.Position,
                    Role = p.Role,
                    OnField = p.OnField,
                    SentOff = p.SentOff,
                }).AsNoTracking().ToListAsync();
        })
            .WithSummary("Alineación de un partido").Produces<LineupRow[]>();

        // Un equipo nuevo queda asignado al entrenador que lo sube; si lo crea el
        // administrador del club, queda sin entrenador hasta que lo asigne.
        api.MapPut("/teams/{id:guid}", (Guid id, TeamInput body, ClaimsPrincipal me, Schema db) =>
            Write(db, async () =>
            {
                var who = me.Who();
                var club = who.Club!.Value;
                var name = body.Name ?? "";
                var category = body.Category ?? "";
                var division = (body.Division ?? "").Trim();
                if (division.Length > 100) return Results.BadRequest();
                var team = await db.Teams.FirstOrDefaultAsync(t => t.Id == id);
                if (team is null)
                {
                    db.Teams.Add(new Team { Id = id, ClubId = club, Name = name, Category = category,
                        Division = division });
                    if (who.Role == "trainer")
                        db.TeamTrainers.Add(new TeamTrainer { ClubId = club, TeamId = id, UserId = who.User });
                }
                else
                {
                    // El administrador de club cambia cualquier equipo del suyo.
                    var allowed = who.Role == "club_admin"
                        ? team.ClubId == club
                        : await db.Trains(who, id);
                    if (!allowed) return Forbidden;
                    team.Name = name;
                    team.Category = category;
                    team.Division = division;
                    team.UpdatedAt = DateTimeOffset.UtcNow;
                }
                await db.SaveChangesAsync();
                return Results.NoContent();
            })).RequireAuthorization("teams")
            .WithSummary("Crear o actualizar un equipo (entrenador o administrador de club)").Produces(204).Produces(400).Produces(403).Produces(409);

        // Guarda el partido y sustituye su alineación en una sola transacción.
        api.MapPut("/matches/{id:guid}", (Guid id, MatchInput body, ClaimsPrincipal me, Schema db) =>
            Write(db, async () =>
            {
                var who = me.Who();
                var club = who.Club!.Value;
                var match = await db.Matches.FirstOrDefaultAsync(m => m.Id == id);
                // Hay que entrenar el equipo de destino y, si el partido ya existe,
                // también el equipo al que pertenece ahora.
                if (!await db.Trains(who, body.TeamId)) return Forbidden;
                if (match is not null && !await db.Trains(who, match.TeamId)) return Forbidden;
                if (match is null)
                {
                    match = new Match { Id = id, ClubId = club };
                    db.Matches.Add(match);
                }
                match.TeamId = body.TeamId;
                match.Opponent = body.Opponent ?? "";
                match.Date = body.Date;
                match.IsHome = body.IsHome;
                match.Competition = body.Competition;
                match.Status = body.Status ?? "scheduled";
                match.Period = body.Period;
                match.OurScore = body.OurScore;
                match.RivalScore = body.RivalScore;
                match.ClockSeconds = body.ClockSeconds;
                match.Paused = body.Paused;
                match.UpdatedAt = body.UpdatedAt;

                await db.LineupPlayers.Where(p => p.ClubId == club && p.MatchId == id).ExecuteDeleteAsync();
                db.LineupPlayers.AddRange((body.Lineup ?? []).Select(p => new LineupPlayer
                {
                    ClubId = club, MatchId = id, Number = p.Number, Name = p.Name ?? "",
                    Position = p.Position, Role = p.Role ?? "substitute",
                    OnField = p.OnField, SentOff = p.SentOff,
                }));
                await db.SaveChangesAsync();
                return Results.NoContent();
            })).RequireAuthorization("trainer")
            .WithSummary("Guardar partido y alineación (entrenador)").Produces(204).Produces(403).Produces(409);
    }

    public static IResult Forbidden => Results.StatusCode(StatusCodes.Status403Forbidden);

    /// Ejecuta [work] en una transacción; solo se confirma si responde con éxito.
    public static async Task<IResult> Write(Schema db, Func<Task<IResult>> work)
    {
        await using var tx = await db.Database.BeginTransactionAsync();
        try
        {
            var result = await work();
            if (result is IStatusCodeHttpResult { StatusCode: < 300 }) await tx.CommitAsync();
            return result;
        }
        // Duplicado (2601, 2627) o referencia a algo de otro club o inexistente (547).
        catch (Exception e) when ((e as SqlException ?? e.InnerException as SqlException)
            is { Number: 2601 or 2627 or 547 })
        {
            return Results.Conflict();
        }
    }
}
