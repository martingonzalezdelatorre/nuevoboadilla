namespace Banquillo.Api;

// En JSON los nombres van en snake_case (club_id, is_home…), como las columnas.

public record LoginRequest(string? Email, string? Password);
public record RefreshRequest(string? RefreshToken);
public record ForgotRequest(string? Email);
public record ProfileChanges(string? FullName);
public record PasswordChange(string? CurrentPassword, string? NewPassword, string? RefreshToken);
public record ResetRequest(string? Token, string? Password);

public record ClubInput(string? Name);
public record RegisterClubInput(
    string? ClubName, string? FullName, string? Email, string? Password, bool AcceptPrivacy);
public record NewUserInput(Guid ClubId, string? Email, string? Password, string? Role, string? FullName);
public record UserChanges(string? Role, string? FullName, string? Password);
public record AssignedTeams(List<Guid>? TeamIds);

public record TeamInput(string? Name, string? Category, string? Division);
public record CategoryInput(string? Name, int Football);
public record CategoryRow
{
    public Guid Id { get; init; }
    public string Name { get; init; } = "";
    public int Football { get; init; }
}
public record PlayerInput(string? FirstName, string? LastName, int Number, string? Position);
public record FederationPage(string? Url);
public record StaffInput(string? Name, string? Role);
public record StaffRow
{
    public Guid Id { get; init; }
    public string Name { get; init; } = "";
    public string Role { get; init; } = "";
}

public record PlayerRow
{
    public Guid Id { get; init; }
    public string FirstName { get; init; } = "";
    public string LastName { get; init; } = "";
    public int Number { get; init; }
    public string? Position { get; init; }
}

public record MatchInput(
    Guid TeamId, string? Opponent, DateTimeOffset Date, bool IsHome, string? Competition,
    string? Status, int Period, int OurScore, int RivalScore, int ClockSeconds,
    bool Paused, DateTimeOffset UpdatedAt, List<LineupInput>? Lineup);

public record LineupInput(
    int Number, string? Name, string? Position, string? Role, bool OnField, bool SentOff);

public record User
{
    public Guid Id { get; init; }
    public Guid? ClubId { get; init; }
    public string Email { get; init; } = "";
    public string ClubName { get; init; } = "";
    public string Role { get; init; } = "";
    public string FullName { get; init; } = "";
    public string PasswordHash { get; init; } = "";
    public string ClubStatus { get; init; } = "";

    public ProfileResponse Profile() => new(FullName, Role, ClubId, ClubName);
}

public record ProfileResponse(string FullName, string Role, Guid? ClubId, string ClubName);
public record SessionResponse(
    string AccessToken, string RefreshToken, long ExpiresAt, ProfileResponse Profile);

public record TeamRow
{
    public Guid Id { get; init; }
    public string Name { get; init; } = "";
    public string Category { get; init; } = "";
    public string Division { get; init; } = "";
    /// 7 u 11 según su categoría; `null` si no está en el catálogo.
    public int? Football { get; init; }
}

public record MatchRow
{
    public Guid Id { get; init; }
    public Guid TeamId { get; init; }
    public string Opponent { get; init; } = "";
    public DateTimeOffset Date { get; init; }
    public bool IsHome { get; init; }
    public string? Competition { get; init; }
    public string Status { get; init; } = "";
    public int Period { get; init; }
    public int OurScore { get; init; }
    public int RivalScore { get; init; }
    public int ClockSeconds { get; init; }
    public bool Paused { get; init; }
    public DateTimeOffset UpdatedAt { get; init; }
}

public record LineupRow
{
    public Guid Id { get; init; }
    public Guid MatchId { get; init; }
    public int Number { get; init; }
    public string Name { get; init; } = "";
    public string? Position { get; init; }
    public string Role { get; init; } = "";
    public bool OnField { get; init; }
    public bool SentOff { get; init; }
}

public record ClubRow
{
    public Guid Id { get; init; }
    public string Name { get; init; } = "";
    public string Status { get; init; } = "";
    // Quién lo gestiona, para saber a quién se aprueba.
    public string ContactName { get; init; } = "";
    public string ContactEmail { get; init; } = "";
}

public record UserRow
{
    public Guid Id { get; init; }
    public Guid ClubId { get; init; }
    public string Email { get; init; } = "";
    public string FullName { get; init; } = "";
    public string Role { get; init; } = "";
    public List<Guid> TeamIds { get; init; } = [];
}
