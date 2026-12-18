using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Design;
using Microsoft.EntityFrameworkCore.Metadata.Conventions;

namespace Banquillo.Api;

// Esquema de la base (code first) y acceso a datos: la API lo consulta con
// LINQ (EF Core), sin SQL escrito a mano. Las consultas compartidas están en
// Queries.cs.
//
// Tras cambiar algo aquí, desde server/:
//   dotnet dotnet-ef migrations add NombreDelCambio --project Banquillo.Api
//
// Los permisos (club y rol) los aplica la API: ni la app ni el panel se
// conectan nunca a la base de datos.

public class Club
{
    public Guid Id { get; set; }
    public string Name { get; set; } = "";
    public DateTimeOffset CreatedAt { get; set; }
    /// pending (registrado y sin aprobar) | active
    public string Status { get; set; } = "";
    public DateTimeOffset? PrivacyAcceptedAt { get; set; }
}

public class Account
{
    public Guid Id { get; set; }
    /// El administrador general no pertenece a ningún club; los demás, a uno.
    public Guid? ClubId { get; set; }
    public string Email { get; set; } = "";
    public string PasswordHash { get; set; } = "";
    public string Role { get; set; } = "";
    public string FullName { get; set; } = "";
}

public class RefreshToken
{
    public byte[] TokenHash { get; set; } = [];
    public Guid UserId { get; set; }
    public DateTimeOffset ExpiresAt { get; set; }
}

public class Team
{
    public Guid Id { get; set; }
    public Guid ClubId { get; set; }
    public string Name { get; set; } = "";
    public string Category { get; set; } = "";
    /// Competición dentro de la categoría («Preferente», «Primera división
    /// autonómica»…). Texto libre.
    public string Division { get; set; } = "";
    public DateTimeOffset UpdatedAt { get; set; }
}

/// Catálogo de categorías, común a todos los clubes. Dice si en cada una se
/// juega a fútbol 7 o a fútbol 11; los equipos guardan el nombre.
public class Category
{
    public Guid Id { get; set; }
    public string Name { get; set; } = "";
    /// 7 | 11
    public int Football { get; set; }
}

public class TeamTrainer
{
    public Guid ClubId { get; set; }
    public Guid TeamId { get; set; }
    public Guid UserId { get; set; }
}

/// Plantilla de un equipo. La app la descarga; las fotos se quedan en el móvil.
public class Player
{
    public Guid Id { get; set; }
    public Guid ClubId { get; set; }
    public Guid TeamId { get; set; }
    public string FirstName { get; set; } = "";
    public string LastName { get; set; } = "";
    public int Number { get; set; }
    public string? Position { get; set; }
}

/// Cuerpo técnico de un equipo según la federación: entrenador, segundos
/// entrenadores y delegados. No son cuentas de la app.
public class StaffMember
{
    public Guid Id { get; set; }
    public Guid ClubId { get; set; }
    public Guid TeamId { get; set; }
    public string Name { get; set; } = "";
    /// coach | assistant | delegate
    public string Role { get; set; } = "";
}

public class Match
{
    public Guid Id { get; set; }
    public Guid ClubId { get; set; }
    public Guid TeamId { get; set; }
    public string Opponent { get; set; } = "";
    public DateTimeOffset Date { get; set; }
    public bool IsHome { get; set; }
    public string? Competition { get; set; }
    /// scheduled | inProgress | finished
    public string Status { get; set; } = "";
    public int Period { get; set; }
    public int OurScore { get; set; }
    public int RivalScore { get; set; }
    /// Segundos de partido en el momento de UpdatedAt; el panel calcula el reloj
    /// sumando lo transcurrido si el partido está en juego y no en pausa.
    public int ClockSeconds { get; set; }
    public bool Paused { get; set; }
    public DateTimeOffset UpdatedAt { get; set; }
}

public class LineupPlayer
{
    public Guid Id { get; set; }
    public Guid ClubId { get; set; }
    public Guid MatchId { get; set; }
    public int Number { get; set; }
    public string Name { get; set; } = "";
    public string? Position { get; set; }
    /// starter | substitute
    public string Role { get; set; } = "";
    public bool OnField { get; set; }
    public bool SentOff { get; set; }
}

public class Schema(DbContextOptions<Schema> options) : DbContext(options)
{
    const string Now = "SYSDATETIMEOFFSET()";

    public DbSet<Club> Clubs => Set<Club>();
    public DbSet<Account> Accounts => Set<Account>();
    public DbSet<RefreshToken> RefreshTokens => Set<RefreshToken>();
    public DbSet<Team> Teams => Set<Team>();
    public DbSet<Category> Categories => Set<Category>();
    public DbSet<TeamTrainer> TeamTrainers => Set<TeamTrainer>();
    public DbSet<Player> Players => Set<Player>();
    public DbSet<StaffMember> Staff => Set<StaffMember>();
    public DbSet<Match> Matches => Set<Match>();
    public DbSet<LineupPlayer> LineupPlayers => Set<LineupPlayer>();

    public static DbContextOptions<Schema> Options(string? connection) =>
        new DbContextOptionsBuilder<Schema>().UseSqlServer(connection).Options;

    static Category Seed(int n, string name, int football) => new()
    {
        Id = new Guid($"c0000000-0000-0000-0000-{n:D12}"), Name = name, Football = football,
    };

    // Sin índices automáticos en las claves ajenas: solo los declarados abajo.
    protected override void ConfigureConventions(ModelConfigurationBuilder builder) =>
        builder.Conventions.Remove(typeof(ForeignKeyIndexConvention));

    protected override void OnModelCreating(ModelBuilder model)
    {
        model.Entity<Club>(e =>
        {
            e.ToTable("clubs", t => t.HasCheckConstraint("ck_clubs_status",
                "status IN (N'pending', N'active')"));
            e.HasKey(c => c.Id).HasName("pk_clubs");
            e.HasAlternateKey(c => c.Name).HasName("uq_clubs_name");
            e.Property(c => c.Id).HasColumnName("id").HasDefaultValueSql("NEWID()");
            e.Property(c => c.Name).HasColumnName("name").HasMaxLength(200);
            e.Property(c => c.CreatedAt).HasColumnName("created_at").HasPrecision(3)
                .HasDefaultValueSql(Now);
            // Los clubes que ya existían quedan activos.
            e.Property(c => c.Status).HasColumnName("status").HasMaxLength(20)
                .HasDefaultValue("active");
            e.Property(c => c.PrivacyAcceptedAt).HasColumnName("privacy_accepted_at")
                .HasPrecision(3);
        });

        // La migración inicial crea además, a mano, la clave única
        // uq_users_club (club_id, id) y la clave ajena fk_trainers_user que la
        // usa: EF no admite claves alternativas con columnas que aceptan NULL.
        model.Entity<Account>(e =>
        {
            e.ToTable("users", t =>
            {
                t.HasCheckConstraint("ck_users_role",
                    "role IN (N'admin', N'club_admin', N'coordinator', N'trainer')");
                t.HasCheckConstraint("ck_users_club",
                    "(role = N'admin' AND club_id IS NULL) OR (role <> N'admin' AND club_id IS NOT NULL)");
            });
            e.HasKey(u => u.Id).HasName("pk_users");
            e.HasAlternateKey(u => u.Email).HasName("uq_users_email");
            e.Property(u => u.Id).HasColumnName("id").HasDefaultValueSql("NEWID()");
            e.Property(u => u.ClubId).HasColumnName("club_id");
            e.Property(u => u.Email).HasColumnName("email").HasMaxLength(256);
            e.Property(u => u.PasswordHash).HasColumnName("password_hash").HasMaxLength(256);
            e.Property(u => u.Role).HasColumnName("role").HasMaxLength(20);
            e.Property(u => u.FullName).HasColumnName("full_name").HasMaxLength(200)
                .HasDefaultValue("");
            e.HasOne<Club>().WithMany().HasForeignKey(u => u.ClubId)
                .OnDelete(DeleteBehavior.Cascade).HasConstraintName("fk_users_club");
        });

        model.Entity<RefreshToken>(e =>
        {
            e.ToTable("refresh_tokens");
            e.HasKey(t => t.TokenHash).HasName("pk_refresh_tokens");
            e.Property(t => t.TokenHash).HasColumnName("token_hash").HasColumnType("binary(32)");
            e.Property(t => t.UserId).HasColumnName("user_id");
            e.Property(t => t.ExpiresAt).HasColumnName("expires_at").HasPrecision(3);
            e.HasOne<Account>().WithMany().HasForeignKey(t => t.UserId)
                .OnDelete(DeleteBehavior.Cascade).HasConstraintName("fk_refresh_user");
        });

        // Las claves compuestas (club_id, …) impiden mezclar datos de dos
        // clubes y dejan un solo camino de borrado en cascada, que es lo que
        // admite SQL Server.
        model.Entity<Team>(e =>
        {
            e.ToTable("teams");
            e.HasKey(t => t.Id).HasName("pk_teams");
            e.HasAlternateKey(t => new { t.ClubId, t.Id }).HasName("uq_teams_club");
            e.Property(t => t.Id).HasColumnName("id").ValueGeneratedNever();
            e.Property(t => t.ClubId).HasColumnName("club_id");
            e.Property(t => t.Name).HasColumnName("name").HasMaxLength(200);
            e.Property(t => t.Category).HasColumnName("category").HasMaxLength(100)
                .HasDefaultValue("");
            e.Property(t => t.Division).HasColumnName("division").HasMaxLength(100)
                .HasDefaultValue("");
            e.Property(t => t.UpdatedAt).HasColumnName("updated_at").HasPrecision(3)
                .HasDefaultValueSql(Now);
            e.HasOne<Club>().WithMany().HasForeignKey(t => t.ClubId)
                .OnDelete(DeleteBehavior.Cascade).HasConstraintName("fk_teams_club");
        });

        model.Entity<Category>(e =>
        {
            e.ToTable("categories", t => t.HasCheckConstraint("ck_categories_football",
                "football IN (7, 11)"));
            e.HasKey(c => c.Id).HasName("pk_categories");
            e.HasAlternateKey(c => c.Name).HasName("uq_categories_name");
            e.Property(c => c.Id).HasColumnName("id").HasDefaultValueSql("NEWID()");
            e.Property(c => c.Name).HasColumnName("name").HasMaxLength(100);
            e.Property(c => c.Football).HasColumnName("football");
            // Valores de partida; el administrador general los puede cambiar.
            e.HasData(
                Seed(1, "Chupetín", 7), Seed(2, "Prebenjamín", 7), Seed(3, "Benjamín", 7),
                Seed(4, "Alevín", 7), Seed(5, "Infantil", 11), Seed(6, "Cadete", 11),
                Seed(7, "Juvenil", 11));
        });

        // Equipos de cada entrenador. La clave de usuario no borra en cascada
        // (SQL Server no admite dos caminos): la API quita las filas antes.
        model.Entity<TeamTrainer>(e =>
        {
            e.ToTable("team_trainers");
            e.HasKey(t => new { t.TeamId, t.UserId }).HasName("pk_team_trainers");
            e.Property(t => t.ClubId).HasColumnName("club_id");
            e.Property(t => t.TeamId).HasColumnName("team_id");
            e.Property(t => t.UserId).HasColumnName("user_id");
            e.HasOne<Team>().WithMany().HasForeignKey(t => new { t.ClubId, t.TeamId })
                .HasPrincipalKey(t => new { t.ClubId, t.Id })
                .OnDelete(DeleteBehavior.Cascade).HasConstraintName("fk_trainers_team");
        });

        model.Entity<Player>(e =>
        {
            e.ToTable("players");
            e.HasKey(p => p.Id).HasName("pk_players");
            e.HasIndex(p => new { p.ClubId, p.TeamId }).HasDatabaseName("ix_players_team");
            e.Property(p => p.Id).HasColumnName("id").HasDefaultValueSql("NEWID()");
            e.Property(p => p.ClubId).HasColumnName("club_id");
            e.Property(p => p.TeamId).HasColumnName("team_id");
            e.Property(p => p.FirstName).HasColumnName("first_name").HasMaxLength(80);
            e.Property(p => p.LastName).HasColumnName("last_name").HasMaxLength(120)
                .HasDefaultValue("");
            e.Property(p => p.Number).HasColumnName("number");
            e.Property(p => p.Position).HasColumnName("position").HasMaxLength(100);
            e.HasOne<Team>().WithMany().HasForeignKey(p => new { p.ClubId, p.TeamId })
                .HasPrincipalKey(t => new { t.ClubId, t.Id })
                .OnDelete(DeleteBehavior.Cascade).HasConstraintName("fk_players_team");
        });

        model.Entity<StaffMember>(e =>
        {
            e.ToTable("team_staff", t => t.HasCheckConstraint("ck_team_staff_role",
                "role IN (N'coach', N'assistant', N'delegate')"));
            e.HasKey(s => s.Id).HasName("pk_team_staff");
            e.HasIndex(s => new { s.ClubId, s.TeamId }).HasDatabaseName("ix_team_staff_team");
            e.Property(s => s.Id).HasColumnName("id").HasDefaultValueSql("NEWID()");
            e.Property(s => s.ClubId).HasColumnName("club_id");
            e.Property(s => s.TeamId).HasColumnName("team_id");
            e.Property(s => s.Name).HasColumnName("name").HasMaxLength(200);
            e.Property(s => s.Role).HasColumnName("role").HasMaxLength(20);
            e.HasOne<Team>().WithMany().HasForeignKey(s => new { s.ClubId, s.TeamId })
                .HasPrincipalKey(t => new { t.ClubId, t.Id })
                .OnDelete(DeleteBehavior.Cascade).HasConstraintName("fk_team_staff_team");
        });

        model.Entity<Match>(e =>
        {
            e.ToTable("matches");
            e.HasKey(m => m.Id).HasName("pk_matches");
            e.HasAlternateKey(m => new { m.ClubId, m.Id }).HasName("uq_matches_club");
            e.HasIndex(m => new { m.ClubId, m.Date }).HasDatabaseName("ix_matches_club_date");
            e.Property(m => m.Id).HasColumnName("id").ValueGeneratedNever();
            e.Property(m => m.ClubId).HasColumnName("club_id");
            e.Property(m => m.TeamId).HasColumnName("team_id");
            e.Property(m => m.Opponent).HasColumnName("opponent").HasMaxLength(200);
            e.Property(m => m.Date).HasColumnName("date").HasPrecision(3);
            e.Property(m => m.IsHome).HasColumnName("is_home").HasDefaultValue(true)
                .ValueGeneratedNever();
            e.Property(m => m.Competition).HasColumnName("competition").HasMaxLength(200);
            e.Property(m => m.Status).HasColumnName("status").HasMaxLength(20)
                .HasDefaultValue("scheduled");
            e.Property(m => m.Period).HasColumnName("period").HasDefaultValue(0);
            e.Property(m => m.OurScore).HasColumnName("our_score").HasDefaultValue(0);
            e.Property(m => m.RivalScore).HasColumnName("rival_score").HasDefaultValue(0);
            e.Property(m => m.ClockSeconds).HasColumnName("clock_seconds").HasDefaultValue(0);
            e.Property(m => m.Paused).HasColumnName("paused").HasDefaultValue(false);
            e.Property(m => m.UpdatedAt).HasColumnName("updated_at").HasPrecision(3)
                .HasDefaultValueSql(Now);
            e.HasOne<Team>().WithMany().HasForeignKey(m => new { m.ClubId, m.TeamId })
                .HasPrincipalKey(t => new { t.ClubId, t.Id })
                .OnDelete(DeleteBehavior.Cascade).HasConstraintName("fk_matches_team");
        });

        model.Entity<LineupPlayer>(e =>
        {
            e.ToTable("lineup_players");
            e.HasKey(p => p.Id).HasName("pk_lineup");
            e.HasIndex(p => new { p.ClubId, p.MatchId }).HasDatabaseName("ix_lineup_match");
            e.Property(p => p.Id).HasColumnName("id").HasDefaultValueSql("NEWID()");
            e.Property(p => p.ClubId).HasColumnName("club_id");
            e.Property(p => p.MatchId).HasColumnName("match_id");
            e.Property(p => p.Number).HasColumnName("number");
            e.Property(p => p.Name).HasColumnName("name").HasMaxLength(200);
            e.Property(p => p.Position).HasColumnName("position").HasMaxLength(100);
            e.Property(p => p.Role).HasColumnName("role").HasMaxLength(20)
                .HasDefaultValue("substitute");
            e.Property(p => p.OnField).HasColumnName("on_field").HasDefaultValue(false);
            e.Property(p => p.SentOff).HasColumnName("sent_off").HasDefaultValue(false);
            e.HasOne<Match>().WithMany().HasForeignKey(p => new { p.ClubId, p.MatchId })
                .HasPrincipalKey(m => new { m.ClubId, m.Id })
                .OnDelete(DeleteBehavior.Cascade).HasConstraintName("fk_lineup_match");
        });
    }
}

/// Para que `dotnet ef` cree las migraciones sin arrancar la API.
public class SchemaFactory : IDesignTimeDbContextFactory<Schema>
{
    public Schema CreateDbContext(string[] args) => new(Schema.Options(
        Environment.GetEnvironmentVariable("ConnectionStrings__Banquillo")
        ?? "Server=localhost;Database=banquillo"));
}
