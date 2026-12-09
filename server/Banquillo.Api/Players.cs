using System.Data;
using System.Security.Claims;
using Dapper;

namespace Banquillo.Api;

/// Plantillas. Las cambia el administrador del club o un entrenador del equipo.
public static class Players
{
    public static void MapPlayers(this WebApplication app)
    {
        var api = app.MapGroup("/api").WithTags("Plantillas").RequireAuthorization();

        api.MapGet("/teams/{team:guid}/players", async (Guid team, ClaimsPrincipal me, Db db) =>
        {
            await using var c = await db.OpenAsync();
            return await c.QueryAsync<PlayerRow>(
                $"""
                SELECT p.id, p.first_name, p.last_name, p.number, p.position
                FROM dbo.players p JOIN dbo.teams t ON t.id = p.team_id
                WHERE p.team_id = @id AND {Endpoints.Visible}
                ORDER BY p.number, p.first_name
                """,
                Endpoints.Scope(me, id: team));
        })
            .WithSummary("Plantilla de un equipo").Produces<PlayerRow[]>();

        // Alta de uno o de una lista entera (importación): todos o ninguno.
        api.MapPost("/teams/{team:guid}/players",
            (Guid team, List<PlayerInput> body, ClaimsPrincipal me, Db db) =>
            {
                if (body.Count is 0 or > 100 || !body.All(Valid))
                    return Task.FromResult(Results.BadRequest());
                return Endpoints.Write(db, async (c, tx) =>
                {
                    if (!await CanEdit(c, tx, me, team)) return Endpoints.Forbidden;
                    await c.ExecuteAsync(
                        """
                        INSERT INTO dbo.players (club_id, team_id, first_name, last_name, number, position)
                        VALUES (@club, @team, @first, @last, @number, @position)
                        """,
                        body.Select(p => new
                        {
                            club = me.ClubId(), team, first = p.FirstName!.Trim(),
                            last = (p.LastName ?? "").Trim(), number = p.Number, position = p.Position,
                        }),
                        tx);
                    return Results.NoContent();
                });
            })
            .RequireAuthorization("teams")
            .WithSummary("Dar de alta jugadores").Produces(204).Produces(400).Produces(403);

        api.MapPut("/players/{id:guid}", (Guid id, PlayerInput body, ClaimsPrincipal me, Db db) =>
        {
            if (!Valid(body)) return Task.FromResult(Results.BadRequest());
            return Endpoints.Write(db, async (c, tx) =>
            {
                if (await TeamOf(c, tx, id) is not { } team) return Results.NotFound();
                if (!await CanEdit(c, tx, me, team)) return Endpoints.Forbidden;
                await c.ExecuteAsync(
                    """
                    UPDATE dbo.players
                    SET first_name = @first, last_name = @last, number = @number, position = @position
                    WHERE id = @id
                    """,
                    new
                    {
                        id, first = body.FirstName!.Trim(), last = (body.LastName ?? "").Trim(),
                        number = body.Number, position = body.Position,
                    },
                    tx);
                return Results.NoContent();
            });
        })
            .RequireAuthorization("teams")
            .WithSummary("Cambiar un jugador").Produces(204).Produces(400).Produces(403).Produces(404);

        api.MapDelete("/players/{id:guid}", (Guid id, ClaimsPrincipal me, Db db) =>
            Endpoints.Write(db, async (c, tx) =>
            {
                if (await TeamOf(c, tx, id) is not { } team) return Results.NotFound();
                if (!await CanEdit(c, tx, me, team)) return Endpoints.Forbidden;
                await c.ExecuteAsync("DELETE FROM dbo.players WHERE id = @id", new { id }, tx);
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

    static Task<Guid?> TeamOf(IDbConnection c, IDbTransaction tx, Guid player) =>
        c.QuerySingleOrDefaultAsync<Guid?>(
            "SELECT team_id FROM dbo.players WHERE id = @player", new { player }, tx);

    static async Task<bool> CanEdit(IDbConnection c, IDbTransaction tx, ClaimsPrincipal me, Guid team) =>
        me.Role() == "club_admin"
            ? await c.ExecuteScalarAsync<int>(
                "SELECT COUNT(*) FROM dbo.teams WHERE id = @team AND club_id = @club",
                new { team, club = me.ClubId() }, tx) > 0
            : await Endpoints.Trains(c, tx, me, team);
}
