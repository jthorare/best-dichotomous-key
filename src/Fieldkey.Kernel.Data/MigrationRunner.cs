using System.Data.Common;
using System.Diagnostics.CodeAnalysis;
using Microsoft.Extensions.Logging;

namespace Fieldkey.Kernel.Data;

/// <summary>
/// Applies <c language="text">db/migrations/*.sql</c> in ordinal order, each in its own transaction, recording each in
/// <c language="text">schema_migration</c>. A Postgres advisory lock keeps two processes (web + worker) from racing.
/// </summary>
public sealed partial class MigrationRunner(IDbConnectionFactory connections, ILogger<MigrationRunner> logger)
{
    // Arbitrary but fixed: every Fieldkey process takes the same lock.
    private const long AdvisoryLockKey = 0x6669656C646B6579; // "fieldkey"

    private const string Bootstrap =
        "create table if not exists schema_migration (id text primary key, sha256 text not null, applied_at timestamptz not null default now())";

    private const string Lock = "select pg_advisory_lock(@key)";
    private const string Unlock = "select pg_advisory_unlock(@key)";
    private const string Applied = "select id, sha256 from schema_migration";
    private const string Record = "insert into schema_migration (id, sha256) values (@id, @sha256)";

    /// <summary>Reads every migration file in <paramref name="directory"/>.</summary>
    public static async Task<Result<IReadOnlyList<Migration>>> ReadDirectory(string directory, CancellationToken cancellationToken)
    {
        var migrations = new List<Migration>();
        foreach (var path in Directory.EnumerateFiles(directory, "*.sql").Order(StringComparer.Ordinal))
        {
            var sql = await File.ReadAllTextAsync(path, cancellationToken).ConfigureAwait(false);
            var migration = MigrationPlan.FromFile(Path.GetFileName(path), sql);
            if (migration.IsError)
            {
                return migration.Error;
            }

            migrations.Add(migration.Value);
        }

        return migrations;
    }

    /// <summary>Applies every pending migration; returns how many ran.</summary>
    public async Task<Result<int>> Apply(IReadOnlyList<Migration> migrations, CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(migrations);
        var connection = await connections.Open(cancellationToken).ConfigureAwait(false);
        await using (connection.ConfigureAwait(false))
        {
            await Execute(connection, transaction: null, Bootstrap, cancellationToken).ConfigureAwait(false);
            await Execute(connection, transaction: null, Lock, cancellationToken, ("key", AdvisoryLockKey)).ConfigureAwait(false);
            try
            {
                return await ApplyLocked(connection, migrations, cancellationToken).ConfigureAwait(false);
            }
            finally
            {
                await Execute(connection, transaction: null, Unlock, CancellationToken.None, ("key", AdvisoryLockKey)).ConfigureAwait(false);
            }
        }
    }

    private async Task<Result<int>> ApplyLocked(DbConnection connection, IReadOnlyList<Migration> migrations, CancellationToken cancellationToken)
    {
        var applied = await ReadApplied(connection, cancellationToken).ConfigureAwait(false);
        var pending = MigrationPlan.Pending(migrations, applied);
        if (pending.IsError)
        {
            return pending.Error;
        }

        foreach (var migration in pending.Value)
        {
            var transaction = await connection.BeginTransactionAsync(cancellationToken).ConfigureAwait(false);
            await using (transaction.ConfigureAwait(false))
            {
                await Execute(connection, transaction, migration.Sql, cancellationToken).ConfigureAwait(false);
                await Execute(connection, transaction, Record, cancellationToken, ("id", migration.Id), ("sha256", migration.Sha256)).ConfigureAwait(false);
                await transaction.CommitAsync(cancellationToken).ConfigureAwait(false);
            }

            LogApplied(logger, migration.Id);
        }

        return pending.Value.Count;
    }

    private static async Task<Dictionary<string, string>> ReadApplied(DbConnection connection, CancellationToken cancellationToken)
    {
        var applied = new Dictionary<string, string>(StringComparer.Ordinal);
        var command = connection.CreateCommand();
        await using (command.ConfigureAwait(false))
        {
            command.CommandText = Applied;
            var reader = await command.ExecuteReaderAsync(cancellationToken).ConfigureAwait(false);
            await using (reader.ConfigureAwait(false))
            {
                while (await reader.ReadAsync(cancellationToken).ConfigureAwait(false))
                {
                    applied[reader.GetString(0)] = reader.GetString(1);
                }
            }
        }

        return applied;
    }

    [SuppressMessage("Security", "CA2100:Review SQL queries for security vulnerabilities",
        Justification = "Command text is a const in this class or a reviewed migration file from db/migrations; values go in parameters.")]
    private static async Task Execute(DbConnection connection, DbTransaction? transaction, string sql, CancellationToken cancellationToken, params (string Name, object Value)[] parameters)
    {
        var command = connection.CreateCommand();
        await using (command.ConfigureAwait(false))
        {
            command.CommandText = sql;
            command.Transaction = transaction;
            foreach (var (name, value) in parameters)
            {
                var parameter = command.CreateParameter();
                parameter.ParameterName = name;
                parameter.Value = value;
                _ = command.Parameters.Add(parameter);
            }

            _ = await command.ExecuteNonQueryAsync(cancellationToken).ConfigureAwait(false);
        }
    }

    [LoggerMessage(EventId = 1, Level = LogLevel.Information, Message = "Applied migration {MigrationId}")]
    private static partial void LogApplied(ILogger logger, string migrationId);
}
