using Microsoft.EntityFrameworkCore;

namespace Banquillo.Api;

/// Quién hace la petición: su rol, su club y su usuario, ya leídos de la base.
public record Caller(string Role, Guid? Club, Guid User);

/// Consultas reutilizables sobre el esquema, en LINQ. Reciben datos simples
/// (no el HttpContext) para poder pasar a otra capa sin cambios.
public static class Queries
{
    /// Qué equipos puede ver quien pregunta: el administrador todos, el
    /// coordinador y el administrador de club los de su club y el entrenador los
    /// que tiene asignados. `filter` solo sirve para acotar a un club, nunca
    /// amplía el acceso.
    public static IQueryable<Team> VisibleTeams(this Schema db, Caller who, Guid? filter = null)
    {
        var club = who.Club;
        var user = who.User;
        IQueryable<Team> teams = who.Role switch
        {
            "admin" => db.Teams,
            "coordinator" or "club_admin" => db.Teams.Where(t => t.ClubId == club),
            _ => db.Teams.Where(t => t.ClubId == club
                && db.TeamTrainers.Any(a => a.TeamId == t.Id && a.UserId == user)),
        };
        return filter is { } only ? teams.Where(t => t.ClubId == only) : teams;
    }

    /// Qué cuentas puede tocar quien pregunta. Con `mine` (el club del
    /// administrador de club) solo entrenadores y coordinadores de ese club: ni
    /// la suya, ni otros administradores de club.
    public static IQueryable<Account> ManageableUsers(this Schema db, Guid? mine)
    {
        var users = db.Accounts.Where(u => u.Role != "admin");
        return mine is { } club
            ? users.Where(u => u.ClubId == club && (u.Role == "trainer" || u.Role == "coordinator"))
            : users;
    }

    /// ¿Es `who` entrenador de ese equipo (de su club)?
    public static Task<bool> Trains(this Schema db, Caller who, Guid team)
    {
        var club = who.Club;
        var user = who.User;
        return db.TeamTrainers.AnyAsync(a => a.TeamId == team && a.UserId == user && a.ClubId == club);
    }

    /// Cuentas con el nombre y el estado de su club (el administrador general no tiene club).
    public static IQueryable<User> UsersWithClub(this Schema db) =>
        from u in db.Accounts
        join c in db.Clubs on u.ClubId equals (Guid?)c.Id into clubs
        from c in clubs.DefaultIfEmpty()
        select new User
        {
            Id = u.Id,
            ClubId = u.ClubId,
            Email = u.Email,
            ClubName = c.Name ?? "",
            Role = u.Role,
            FullName = u.FullName,
            PasswordHash = u.PasswordHash,
            ClubStatus = c.Status ?? "active",
        };
}
