using System.Globalization;
using Microsoft.Extensions.Logging.Abstractions;
using Npgsql;

namespace Fieldkey.Kernel.Data.Tests.Migrations;

/// <summary>
/// Applies the real db/migrations to a throwaway database. db lane: needs a real Postgres (locally the compose one via
/// `scripts/test-db`; in CI the `db` job's service container). Admin connection: FIELDKEY_TEST_ADMIN_DB (.env.example).
/// </summary>
[Trait("Lane", "db")]
public sealed class MigrationRunnerTests
{
    private static int _databases;

    [Fact]
    public async Task Apply_runs_every_migration_once_and_records_it()
    {
        var ct = TestContext.Current.CancellationToken;
        var admin = Environment.GetEnvironmentVariable("FIELDKEY_TEST_ADMIN_DB")
            ?? "Host=localhost;Port=5432;Database=postgres;Username=fieldkey;Password=fieldkey";
        var name = string.Create(CultureInfo.InvariantCulture, $"fk_migrations_{Environment.ProcessId}_{Interlocked.Increment(ref _databases)}");
        await Admin(admin, $"create database {name}", ct);
        try
        {
            var target = new NpgsqlConnectionStringBuilder(admin) { Database = name }.ConnectionString;
            await using var connections = new NpgsqlConnectionFactory(target);
            var runner = new MigrationRunner(connections, NullLogger<MigrationRunner>.Instance);
            var migrations = (await MigrationRunner.ReadDirectory(RepoPath("db", "migrations"), ct)).Value;

            var first = await runner.Apply(migrations, ct);
            var second = await runner.Apply(migrations, ct);

            Assert.Equal(migrations.Count, first.Value);
            Assert.Equal(0, second.Value);
            NpgsqlConnection.ClearAllPools();
        }
        finally
        {
            await Admin(admin, $"drop database if exists {name} with (force)", ct);
        }
    }

    private static async Task Admin(string connectionString, string sql, CancellationToken ct)
    {
        await using var connection = new NpgsqlConnection(connectionString);
        await connection.OpenAsync(ct);
        await using var command = new NpgsqlCommand(sql, connection);
        _ = await command.ExecuteNonQueryAsync(ct);
    }

    private static string RepoPath(params string[] parts)
    {
        var dir = new DirectoryInfo(AppContext.BaseDirectory);
        while (dir is not null && !File.Exists(Path.Combine(dir.FullName, "global.json")))
        {
            dir = dir.Parent;
        }

        return Path.Combine([dir?.FullName ?? throw new InvalidOperationException("repo root (global.json) not found"), .. parts]);
    }
}
