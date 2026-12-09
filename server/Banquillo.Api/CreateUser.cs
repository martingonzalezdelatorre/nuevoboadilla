using System.Text;
using Dapper;

namespace Banquillo.Api;

/// dotnet run -- create-admin correo@ejemplo.com ["Nombre"]
/// dotnet run -- create-user "Club" correo@ejemplo.com club_admin|coordinator|trainer ["Nombre"]
public static class CreateUser
{
    public static async Task<int> RunAsync(string[] args, Db db)
    {
        var admin = args[0] == "create-admin";
        if (admin ? args.Length < 2 : args.Length < 4 || args[3] is not ("club_admin" or "coordinator" or "trainer"))
        {
            Console.Error.WriteLine(
                """
                Uso: dotnet run -- create-admin correo ["Nombre"]
                     dotnet run -- create-user "Club" correo club_admin|coordinator|trainer ["Nombre"]
                """);
            return 1;
        }
        var club = admin ? null : args[1].Trim();
        var email = args[admin ? 1 : 2].Trim();
        var role = admin ? "admin" : args[3];
        var name = args.ElementAtOrDefault(admin ? 2 : 4) ?? "";
        var password = ReadPassword();
        if (password.Length < 8)
        {
            Console.Error.WriteLine("La contraseña necesita al menos 8 caracteres.");
            return 1;
        }

        await using var c = await db.OpenAsync();
        Guid? clubId = null;
        if (club is not null)
        {
            // El club se crea la primera vez que se nombra.
            clubId = await c.QueryFirstOrDefaultAsync<Guid?>(
                         "SELECT id FROM dbo.clubs WHERE name = @club", new { club })
                     ?? await c.QuerySingleAsync<Guid>(
                         "INSERT INTO dbo.clubs (name) OUTPUT inserted.id VALUES (@club)", new { club });
        }
        await c.ExecuteAsync(
            """
            INSERT INTO dbo.users (club_id, email, password_hash, role, full_name)
            VALUES (@clubId, @email, @hash, @role, @name)
            """,
            new { clubId, email, role, hash = Auth.HashPassword(password), name });
        Console.WriteLine($"Usuario creado con rol {role}.");
        return 0;
    }

    /// dotnet run -- set-password correo@ejemplo.com
    /// Cambia la contraseña de cualquier cuenta y cierra sus sesiones abiertas.
    public static async Task<int> SetPasswordAsync(string[] args, Db db)
    {
        if (args.Length != 2)
        {
            Console.Error.WriteLine("Uso: dotnet run -- set-password correo");
            return 1;
        }
        var email = args[1].Trim();
        await using var c = await db.OpenAsync();
        // Antes de pedir la contraseña, para no teclearla en balde.
        var id = await c.QuerySingleOrDefaultAsync<Guid?>(
            "SELECT id FROM dbo.users WHERE email = @email", new { email });
        if (id is null)
        {
            Console.Error.WriteLine($"No hay ninguna cuenta con el correo {email}.");
            var admins = await c.QueryAsync<string>(
                "SELECT email FROM dbo.users WHERE role = N'admin' ORDER BY email");
            Console.Error.WriteLine($"Administradores: {string.Join(", ", admins)}");
            return 1;
        }
        var password = ReadPassword();
        if (password.Length < 8)
        {
            Console.Error.WriteLine("La contraseña necesita al menos 8 caracteres.");
            return 1;
        }
        await c.ExecuteAsync(
            """
            UPDATE dbo.users SET password_hash = @hash WHERE id = @id;
            DELETE FROM dbo.refresh_tokens WHERE user_id = @id;
            """,
            new { id, hash = Auth.HashPassword(password) });
        Console.WriteLine("Contraseña cambiada.");
        return 0;
    }

    static string ReadPassword()
    {
        Console.Write("Contraseña: ");
        if (Console.IsInputRedirected) return Console.ReadLine() ?? "";
        var text = new StringBuilder();
        while (Console.ReadKey(intercept: true) is var key && key.Key != ConsoleKey.Enter)
        {
            if (key.Key != ConsoleKey.Backspace) text.Append(key.KeyChar);
            else if (text.Length > 0) text.Length--;
        }
        Console.WriteLine();
        return text.ToString();
    }
}
