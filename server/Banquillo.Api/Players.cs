using System.Globalization;
using System.Security.Claims;
using System.Text;
using Microsoft.EntityFrameworkCore;

namespace Banquillo.Api;

/// Plantillas. Las cambia el administrador del club, el coordinador o un entrenador del equipo.
/// Un jugador (nombre y apellidos) solo puede estar en un equipo del club.
public static class Players
{
    public static void MapPlayers(this WebApplication app)
    {
        var api = app.MapGroup("/api").WithTags("Plantillas").RequireAuthorization();

        api.MapGet("/teams/{team:guid}/players", async (Guid team, ClaimsPrincipal me, Schema db) =>
        {
            var teams = db.VisibleTeams(me.Who());
            return await (
                from p in db.Players
                join t in teams on p.TeamId equals t.Id
                where p.TeamId == team
                orderby p.Number, p.FirstName
                select new PlayerRow
                {
                    Id = p.Id,
                    FirstName = p.FirstName,
                    LastName = p.LastName,
                    Number = p.Number,
                    Position = p.Position,
                }).AsNoTracking().ToListAsync();
        })
            .WithSummary("Plantilla de un equipo").Produces<PlayerRow[]>();

        // Alta de uno o de una lista entera (importación): todos o ninguno.
        api.MapPost("/teams/{team:guid}/players",
            (Guid team, List<PlayerInput> body, ClaimsPrincipal me, Schema db) =>
            {
                if (body.Count is 0 or > 100 || !body.All(Valid))
                    return Task.FromResult(Results.BadRequest());
                return Endpoints.Write(db, async () =>
                {
                    var who = me.Who();
                    if (!await CanEdit(db, who, team)) return Endpoints.Forbidden;
                    if (await Duplicate(db, who.Club!.Value, team, null, body) is { } dup) return dup;
                    db.Players.AddRange(body.Select(p => new Player
                    {
                        ClubId = who.Club!.Value, TeamId = team, FirstName = p.FirstName!.Trim(),
                        LastName = (p.LastName ?? "").Trim(), Number = p.Number, Position = p.Position,
                    }));
                    await db.SaveChangesAsync();
                    return Results.NoContent();
                });
            })
            .RequireAuthorization("teams")
            .WithSummary("Dar de alta jugadores").Produces(204).Produces(400).Produces(403);

        api.MapGet("/teams/{team:guid}/staff", async (Guid team, ClaimsPrincipal me, Schema db) =>
        {
            var teams = db.VisibleTeams(me.Who());
            return await (
                from s in db.Staff
                join t in teams on s.TeamId equals t.Id
                where s.TeamId == team
                orderby s.Role == "coach" ? 0 : s.Role == "assistant" ? 1 : 2, s.Name
                select new StaffRow { Id = s.Id, Name = s.Name, Role = s.Role })
                .AsNoTracking().ToListAsync();
        })
            .WithSummary("Cuerpo técnico de un equipo").Produces<StaffRow[]>();

        // Sustituye el cuerpo técnico entero (lo usa la importación de la federación).
        api.MapPut("/teams/{team:guid}/staff",
            (Guid team, List<StaffInput> body, ClaimsPrincipal me, Schema db) =>
            {
                if (body.Count > 50 || !body.All(ValidStaff))
                    return Task.FromResult(Results.BadRequest());
                return Endpoints.Write(db, async () =>
                {
                    var who = me.Who();
                    if (!await CanEdit(db, who, team)) return Endpoints.Forbidden;
                    var club = who.Club!.Value;
                    await db.Staff.Where(s => s.ClubId == club && s.TeamId == team).ExecuteDeleteAsync();
                    db.Staff.AddRange(body
                        .Select(s => (Name: s.Name!.Trim(), s.Role))
                        .DistinctBy(s => (Norm(s.Name, null), s.Role))
                        .Select(s => new StaffMember
                        {
                            ClubId = club, TeamId = team, Name = s.Name, Role = s.Role!,
                        }));
                    await db.SaveChangesAsync();
                    return Results.NoContent();
                });
            })
            .RequireAuthorization("teams")
            .WithSummary("Guardar el cuerpo técnico de un equipo").Produces(204).Produces(400).Produces(403);

        api.MapPut("/players/{id:guid}", (Guid id, PlayerInput body, ClaimsPrincipal me, Schema db) =>
        {
            if (!Valid(body)) return Task.FromResult(Results.BadRequest());
            return Endpoints.Write(db, async () =>
            {
                if (await db.Players.FirstOrDefaultAsync(p => p.Id == id) is not { } player)
                    return Results.NotFound();
                var who = me.Who();
                if (!await CanEdit(db, who, player.TeamId)) return Endpoints.Forbidden;
                if (await Duplicate(db, player.ClubId, player.TeamId, id, [body]) is { } dup) return dup;
                player.FirstName = body.FirstName!.Trim();
                player.LastName = (body.LastName ?? "").Trim();
                player.Number = body.Number;
                player.Position = body.Position;
                await db.SaveChangesAsync();
                return Results.NoContent();
            });
        })
            .RequireAuthorization("teams")
            .WithSummary("Cambiar un jugador").Produces(204).Produces(400).Produces(403).Produces(404);

        api.MapDelete("/players/{id:guid}", (Guid id, ClaimsPrincipal me, Schema db) =>
            Endpoints.Write(db, async () =>
            {
                var team = await db.Players.Where(p => p.Id == id)
                    .Select(p => (Guid?)p.TeamId).FirstOrDefaultAsync();
                if (team is null) return Results.NotFound();
                if (!await CanEdit(db, me.Who(), team.Value)) return Endpoints.Forbidden;
                await db.Players.Where(p => p.Id == id).ExecuteDeleteAsync();
                return Results.NoContent();
            }))
            .RequireAuthorization("teams")
            .WithSummary("Dar de baja un jugador").Produces(204).Produces(403).Produces(404);
    }

    static bool ValidStaff(StaffInput s) =>
        s.Name?.Trim().Length is > 0 and <= 200
        && s.Role is "coach" or "assistant" or "delegate";

    static bool Valid(PlayerInput p) =>
        p.FirstName?.Trim().Length is > 0 and <= 80
        && (p.LastName?.Trim().Length ?? 0) <= 120
        && (p.Position?.Length ?? 0) <= 100
        && p.Number is >= 0 and <= 99;

    /// Nombre y apellidos comparables: sin espacios de más, sin tildes y en minúsculas.
    public static string Norm(string? first, string? last)
    {
        var text = $"{first} {last}".Normalize(NormalizationForm.FormD);
        var plain = new string(text.Where(c =>
            CharUnicodeInfo.GetUnicodeCategory(c) != UnicodeCategory.NonSpacingMark).ToArray());
        return string.Join(' ', plain.ToLowerInvariant()
            .Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries));
    }

    /// Un jugador solo puede estar dado de alta en un equipo del club. Devuelve el 409
    /// si alguno de `incoming` ya existe (en cualquier equipo del club, salvo el
    /// registro `except`) o se repite dentro de la propia lista.
    static async Task<IResult?> Duplicate(Schema db, Guid club, Guid team, Guid? except,
        List<PlayerInput> incoming)
    {
        static IResult Conflict(string team, string player) =>
            Results.Conflict(new { error = "player_exists", team, player });

        var teamName = await db.Teams.Where(t => t.Id == team).Select(t => t.Name).FirstOrDefaultAsync() ?? "";
        var seen = new HashSet<string>();
        foreach (var p in incoming)
            if (!seen.Add(Norm(p.FirstName, p.LastName)))
                return Conflict(teamName, $"{p.FirstName!.Trim()} {(p.LastName ?? "").Trim()}".Trim());

        var existing = await (
            from p in db.Players
            join t in db.Teams on p.TeamId equals t.Id
            where p.ClubId == club && p.Id != except
            select new { p.FirstName, p.LastName, Team = t.Name }).AsNoTracking().ToListAsync();
        foreach (var e in existing)
            if (seen.Contains(Norm(e.FirstName, e.LastName)))
                return Conflict(e.Team, $"{e.FirstName.Trim()} {e.LastName.Trim()}".Trim());
        return null;
    }

    internal static async Task<bool> CanEdit(Schema db, Caller who, Guid team)
    {
        if (who.Role is not ("club_admin" or "coordinator")) return await db.Trains(who, team);
        var club = who.Club;
        return await db.Teams.AnyAsync(t => t.Id == team && t.ClubId == club);
    }
}
