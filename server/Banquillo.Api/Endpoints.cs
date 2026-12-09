using System.Data;
using System.Security.Claims;
using Dapper;
using Microsoft.Data.SqlClient;

namespace Banquillo.Api;

public static class Endpoints
{
    // Qué equipos (alias t) puede ver quien pregunta: el administrador todos,
    // el coordinador y el administrador de club los de su club y el entrenador
    // los que tiene asignados.
    // @filter solo sirve para acotar a un club, nunca amplía el acceso.
    public const string Visible = """
        (@role = N'admin' OR (t.club_id = @club AND (@role IN (N'coordinator', N'club_admin') OR EXISTS (
            SELECT 1 FROM dbo.team_trainers a WHERE a.team_id = t.id AND a.user_id = @user))))
        AND (@filter IS NULL OR t.club_id = @filter)
        """;

    public static object Scope(ClaimsPrincipal me, Guid? filter = null, Guid? id = null) =>
        new { role = me.Role(), club = me.ClubId(), user = me.UserId(), filter, id };

    public static void MapData(this WebApplication app)
    {
        // Todo se filtra por el club del token, nunca por lo que mande el cliente.
        var api = app.MapGroup("/api").WithTags("Datos").RequireAuthorization();

        api.MapGet("/me", async (ClaimsPrincipal me, Db db) =>
        {
            await using var c = await db.OpenAsync();
            var user = await Auth.FindUser(c, me.UserId());
            return user is null ? Results.NotFound() : Results.Ok(user.Profile());
        })
            .WithSummary("Mi perfil").Produces<ProfileResponse>();

        api.MapGet("/teams", async (Guid? club_id, ClaimsPrincipal me, Db db) =>
        {
            await using var c = await db.OpenAsync();
            return await c.QueryAsync<TeamRow>(
                $"""
                SELECT t.id, t.name, t.category, k.football
                FROM dbo.teams t LEFT JOIN dbo.categories k ON k.name = t.category
                WHERE {Visible} ORDER BY t.name
                """,
                Scope(me, club_id));
        })
            .WithSummary("Equipos que puedo ver").Produces<TeamRow[]>();

        api.MapGet("/categories", async (Db db) =>
        {
            await using var c = await db.OpenAsync();
            return await c.QueryAsync<CategoryRow>(
                "SELECT id, name, football FROM dbo.categories ORDER BY football, name");
        })
            .WithSummary("Categorías y su tipo de fútbol").Produces<CategoryRow[]>();

        api.MapGet("/matches", async (Guid? club_id, ClaimsPrincipal me, Db db) =>
        {
            await using var c = await db.OpenAsync();
            return await c.QueryAsync<MatchRow>(
                $"""
                SELECT m.id, m.team_id, m.opponent, m.[date], m.is_home, m.competition, m.status,
                       m.period, m.our_score, m.rival_score, m.clock_seconds, m.paused, m.updated_at
                FROM dbo.matches m JOIN dbo.teams t ON t.id = m.team_id
                WHERE {Visible} ORDER BY m.[date]
                """,
                Scope(me, club_id));
        })
            .WithSummary("Partidos que puedo ver").Produces<MatchRow[]>();

        api.MapGet("/matches/{id:guid}/lineup", async (Guid id, ClaimsPrincipal me, Db db) =>
        {
            await using var c = await db.OpenAsync();
            return await c.QueryAsync<LineupRow>(
                $"""
                SELECT p.id, p.match_id, p.number, p.name, p.position, p.role, p.on_field, p.sent_off
                FROM dbo.lineup_players p
                JOIN dbo.matches m ON m.id = p.match_id
                JOIN dbo.teams t ON t.id = m.team_id
                WHERE p.match_id = @id AND {Visible} ORDER BY p.number
                """,
                Scope(me, id: id));
        })
            .WithSummary("Alineación de un partido").Produces<LineupRow[]>();

        // Un equipo nuevo queda asignado al entrenador que lo sube; si lo crea el
        // administrador del club, queda sin entrenador hasta que lo asigne.
        api.MapPut("/teams/{id:guid}", (Guid id, TeamInput body, ClaimsPrincipal me, Db db) =>
            Write(db, async (c, tx) =>
            {
                var args = new
                {
                    id, club = me.ClubId(), user = me.UserId(),
                    name = body.Name ?? "", category = body.Category ?? "",
                };
                var owner = await c.QuerySingleOrDefaultAsync<Guid?>(
                    "SELECT club_id FROM dbo.teams WITH (UPDLOCK, HOLDLOCK) WHERE id = @id", args, tx);
                if (owner is null)
                {
                    await c.ExecuteAsync(
                        "INSERT INTO dbo.teams (id, club_id, name, category) VALUES (@id, @club, @name, @category)",
                        args, tx);
                    if (me.Role() == "trainer")
                        await c.ExecuteAsync(
                            "INSERT INTO dbo.team_trainers (club_id, team_id, user_id) VALUES (@club, @id, @user)",
                            args, tx);
                }
                else
                {
                    // El administrador de club cambia cualquier equipo del suyo.
                    var allowed = me.Role() == "club_admin"
                        ? owner == me.ClubId()
                        : await Trains(c, tx, me, id);
                    if (!allowed) return Forbidden;
                    await c.ExecuteAsync(
                        """
                        UPDATE dbo.teams
                        SET name = @name, category = @category, updated_at = SYSDATETIMEOFFSET()
                        WHERE id = @id AND club_id = @club
                        """,
                        args, tx);
                }
                return Results.NoContent();
            })).RequireAuthorization("teams")
            .WithSummary("Crear o actualizar un equipo (entrenador o administrador de club)").Produces(204).Produces(403).Produces(409);

        // Guarda el partido y sustituye su alineación en una sola transacción.
        api.MapPut("/matches/{id:guid}", (Guid id, MatchInput body, ClaimsPrincipal me, Db db) =>
            Write(db, async (c, tx) =>
            {
                var club = me.ClubId();
                // Hay que entrenar el equipo de destino y, si el partido ya existe,
                // también el equipo al que pertenece ahora.
                var current = await c.QuerySingleOrDefaultAsync<Guid?>(
                    "SELECT team_id FROM dbo.matches WITH (UPDLOCK, HOLDLOCK) WHERE id = @id",
                    new { id }, tx);
                if (!await Trains(c, tx, me, body.TeamId)) return Forbidden;
                if (current is { } team && !await Trains(c, tx, me, team)) return Forbidden;
                await c.ExecuteAsync(
                    """
                    UPDATE dbo.matches WITH (UPDLOCK, SERIALIZABLE)
                    SET team_id = @TeamId, opponent = @Opponent, [date] = @Date, is_home = @IsHome,
                        competition = @Competition, status = @Status, period = @Period,
                        our_score = @OurScore, rival_score = @RivalScore,
                        clock_seconds = @ClockSeconds, paused = @Paused, updated_at = @UpdatedAt
                    WHERE id = @id AND club_id = @club;
                    IF @@ROWCOUNT = 0
                      INSERT INTO dbo.matches (id, club_id, team_id, opponent, [date], is_home,
                        competition, status, period, our_score, rival_score, clock_seconds,
                        paused, updated_at)
                      VALUES (@id, @club, @TeamId, @Opponent, @Date, @IsHome, @Competition,
                        @Status, @Period, @OurScore, @RivalScore, @ClockSeconds, @Paused,
                        @UpdatedAt);
                    """,
                    new
                    {
                        id, club, body.TeamId, Opponent = body.Opponent ?? "", body.Date, body.IsHome,
                        body.Competition, Status = body.Status ?? "scheduled", body.Period,
                        body.OurScore, body.RivalScore, body.ClockSeconds, body.Paused, body.UpdatedAt,
                    },
                    tx);
                await c.ExecuteAsync(
                    "DELETE FROM dbo.lineup_players WHERE club_id = @club AND match_id = @id",
                    new { club, id }, tx);
                await c.ExecuteAsync(
                    """
                    INSERT INTO dbo.lineup_players
                      (club_id, match_id, number, name, position, role, on_field, sent_off)
                    VALUES (@club, @id, @Number, @Name, @Position, @Role, @OnField, @SentOff)
                    """,
                    (body.Lineup ?? []).Select(p => new
                    {
                        club, id, p.Number, Name = p.Name ?? "", p.Position,
                        Role = p.Role ?? "substitute", p.OnField, p.SentOff,
                    }),
                    tx);
                return Results.NoContent();
            })).RequireAuthorization("trainer")
            .WithSummary("Guardar partido y alineación (entrenador)").Produces(204).Produces(403).Produces(409);
    }

    public static IResult Forbidden => Results.StatusCode(StatusCodes.Status403Forbidden);

    public static async Task<bool> Trains(IDbConnection c, IDbTransaction tx, ClaimsPrincipal me, Guid team) =>
        await c.ExecuteScalarAsync<int>(
            """
            SELECT COUNT(*) FROM dbo.team_trainers
            WHERE team_id = @team AND user_id = @user AND club_id = @club
            """,
            new { team, user = me.UserId(), club = me.ClubId() }, tx) > 0;

    /// Ejecuta [work] en una transacción; solo se confirma si responde con éxito.
    public static async Task<IResult> Write(Db db, Func<IDbConnection, IDbTransaction, Task<IResult>> work)
    {
        await using var c = await db.OpenAsync();
        await using var tx = await c.BeginTransactionAsync();
        try
        {
            var result = await work(c, tx);
            if (result is IStatusCodeHttpResult { StatusCode: < 300 }) await tx.CommitAsync();
            return result;
        }
        // Duplicado (2601, 2627) o referencia a algo de otro club o inexistente (547).
        catch (SqlException e) when (e.Number is 2601 or 2627 or 547)
        {
            return Results.Conflict();
        }
    }
}
