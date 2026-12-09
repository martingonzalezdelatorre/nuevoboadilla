using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;

namespace Banquillo.Api;

/// dotnet run -- migrate
///
/// Crea o actualiza la base de ConnectionStrings:Banquillo. Necesita un usuario
/// que pueda crear tablas; la API en marcha, solo leer y escribir.
public static class Migrate
{
    public static async Task<int> RunAsync(string? connection)
    {
        var target = new SqlConnectionStringBuilder(connection);
        Console.WriteLine($"Base de datos: {target.InitialCatalog} en {target.DataSource}");

        await using var db = new Schema(Schema.Options(connection));
        if (!await AdoptAsync(db)) return 1;

        var pending = (await db.Database.GetPendingMigrationsAsync()).ToList();
        await db.Database.MigrateAsync();
        Console.WriteLine(pending.Count == 0
            ? "Ya estaba al día."
            : $"Aplicado: {string.Join(", ", pending)}");
        return 0;
    }

    /// Las bases creadas con el antiguo schema.sql ya tienen las tablas pero no
    /// el historial de migraciones: se anota lo que ya existe para no repetirlo.
    static async Task<bool> AdoptAsync(Schema db)
    {
        if (!await db.Database.CanConnectAsync()) return true; // La crea MigrateAsync.
        if ((await db.Database.GetAppliedMigrationsAsync()).Any()) return true;

        // Consultas al catálogo del sistema (no a las tablas de la app): no se
        // pueden escribir en LINQ.
        var tables = await db.Database.SqlQueryRaw<int>(
            """
            SELECT COUNT(*) AS [Value] FROM sys.tables
            WHERE schema_id = SCHEMA_ID(N'dbo') AND name IN (N'clubs', N'users',
              N'refresh_tokens', N'teams', N'team_trainers', N'matches', N'lineup_players')
            """).SingleAsync();
        if (tables == 0) return true;
        if (tables < 7)
        {
            Console.Error.WriteLine(
                "La base tiene solo algunas tablas con estos nombres. No se ha cambiado nada.");
            return false;
        }

        var existing = db.Database.GetMigrations().Take(1).ToList(); // Inicial
        var registration = await db.Database.SqlQueryRaw<int>(
            "SELECT ISNULL(COL_LENGTH(N'dbo.clubs', N'status'), 0) AS [Value]").SingleAsync();
        if (registration > 0) existing = db.Database.GetMigrations().Take(2).ToList();

        var history = db.GetService<IHistoryRepository>();
        await db.Database.ExecuteSqlRawAsync(history.GetCreateIfNotExistsScript());
        foreach (var id in existing)
        {
            await db.Database.ExecuteSqlRawAsync(
                history.GetInsertScript(new HistoryRow(id, ProductInfo.GetVersion())));
        }
        Console.WriteLine($"Tablas ya existentes, anotadas como: {string.Join(", ", existing)}");
        return true;
    }
}
