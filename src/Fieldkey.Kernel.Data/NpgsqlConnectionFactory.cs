using System.Data.Common;
using Npgsql;

namespace Fieldkey.Kernel.Data;

/// <summary>
/// <see cref="IDbConnectionFactory"/> over one <see cref="NpgsqlDataSource"/> (one pool per process).
/// Registered as a singleton by <see cref="PostgresServiceCollectionExtensions.AddPostgres"/>.
/// </summary>
public sealed class NpgsqlConnectionFactory : IDbConnectionFactory, IAsyncDisposable, IDisposable
{
    private readonly NpgsqlDataSource _dataSource;

    /// <summary>Builds the pool from a connection string (<c language="text">Host=…;Database=…;Username=…;Password=…</c>).</summary>
    public NpgsqlConnectionFactory(string connectionString)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(connectionString);
        var builder = new NpgsqlDataSourceBuilder(connectionString);
        builder.ConnectionStringBuilder.ApplicationName ??= "fieldkey";
        // No Kerberos here: without this, Npgsql probes libgssapi_krb5, which the chiseled runtime image doesn't ship,
        // and every first connection logs "cannot open shared object file". A string that sets it keeps its value.
        if (!connectionString.Contains("GSS", StringComparison.OrdinalIgnoreCase))
        {
            builder.ConnectionStringBuilder.GssEncryptionMode = GssEncryptionMode.Disable;
        }
        _dataSource = builder.Build();
    }

    /// <inheritdoc />
    public async ValueTask<DbConnection> Open(CancellationToken cancellationToken) =>
        await _dataSource.OpenConnectionAsync(cancellationToken).ConfigureAwait(false);

    /// <inheritdoc />
    public ValueTask DisposeAsync() => _dataSource.DisposeAsync();

    /// <inheritdoc />
    public void Dispose() => _dataSource.Dispose();
}
