using System.Security.Claims;
using Microsoft.EntityFrameworkCore;

namespace Banquillo.Api;

/// Plantillas. Las cambia el administrador del club o un entrenador del equipo.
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

        api.MapPut("/players/{id:guid}", (Guid id, PlayerInput body, ClaimsPrincipal me, Schema db) =>
        {
            if (!Valid(body)) return Task.FromResult(Results.BadRequest());
            return Endpoints.Write(db, async () =>
            {
                if (await db.Players.FirstOrDefaultAsync(p => p.Id == id) is not { } player)
                    return Results.NotFound();
                if (!await CanEdit(db, me.Who(), player.TeamId)) return Endpoints.Forbidden;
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

    static bool Valid(PlayerInput p) =>
        p.FirstName?.Trim().Length is > 0 and <= 80
        && (p.LastName?.Trim().Length ?? 0) <= 120
        && (p.Position?.Length ?? 0) <= 100
        && p.Number is >= 0 and <= 99;

    static async Task<bool> CanEdit(Schema db, Caller who, Guid team)
    {
        if (who.Role != "club_admin") return await db.Trains(who, team);
        var club = who.Club;
        return await db.Teams.AnyAsync(t => t.Id == team && t.ClubId == club);
    }
}
