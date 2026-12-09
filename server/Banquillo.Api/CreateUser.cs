using System.Text;
using Microsoft.EntityFrameworkCore;

namespace Banquillo.Api;

/// dotnet run -- create-admin correo@ejemplo.com ["Nombre"]
/// dotnet run -- create-user "Club" correo@ejemplo.com club_admin|coordinator|trainer ["Nombre"]
public static class CreateUser
{
    public static async Task<int> RunAsync(string[] args, Schema db)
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

        Guid? clubId = null;
        if (club is not null)
        {
            // El club se crea la primera vez que se nombra.
            clubId = await db.Clubs.Where(c => c.Name == club).Select(c => (Guid?)c.Id).FirstOrDefaultAsync();
            if (clubId is null)
            {
                var created = new Club { Name = club, Status = "active" };
                db.Clubs.Add(created);
                await db.SaveChangesAsync();
                clubId = created.Id;
            }
        }
        db.Accounts.Add(new Account
        {
            ClubId = clubId, Email = email, PasswordHash = Auth.HashPassword(password),
            Role = role, FullName = name,
        });
        await db.SaveChangesAsync();
        Console.WriteLine($"Usuario creado con rol {role}.");
        return 0;
    }

    /// dotnet run -- set-password correo@ejemplo.com
    /// Cambia la contraseña de cualquier cuenta y cierra sus sesiones abiertas.
    public static async Task<int> SetPasswordAsync(string[] args, Schema db)
    {
        if (args.Length != 2)
        {
            Console.Error.WriteLine("Uso: dotnet run -- set-password correo");
            return 1;
        }
        var email = args[1].Trim();
        // Antes de pedir la contraseña, para no teclearla en balde.
        var id = await db.Accounts.Where(u => u.Email == email).Select(u => (Guid?)u.Id).FirstOrDefaultAsync();
        if (id is null)
        {
            Console.Error.WriteLine($"No hay ninguna cuenta con el correo {email}.");
            var admins = await db.Accounts.Where(u => u.Role == "admin").OrderBy(u => u.Email)
                .Select(u => u.Email).ToListAsync();
            Console.Error.WriteLine($"Administradores: {string.Join(", ", admins)}");
            return 1;
        }
        var password = ReadPassword();
        if (password.Length < 8)
        {
            Console.Error.WriteLine("La contraseña necesita al menos 8 caracteres.");
            return 1;
        }
        var hash = Auth.HashPassword(password);
        await using var tx = await db.Database.BeginTransactionAsync();
        await db.Accounts.Where(u => u.Id == id).ExecuteUpdateAsync(s => s.SetProperty(u => u.PasswordHash, hash));
        await db.RefreshTokens.Where(t => t.UserId == id).ExecuteDeleteAsync();
        await tx.CommitAsync();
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
