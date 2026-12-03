using Microsoft.Extensions.DependencyInjection;

namespace Fieldkey.Kernel.Data;

/// <summary>Registers the Postgres connection factory.</summary>
public static class PostgresServiceCollectionExtensions
{
    /// <summary>One <see cref="NpgsqlConnectionFactory"/> (and its pool) for the process.</summary>
    public static IServiceCollection AddPostgres(this IServiceCollection services, string connectionString)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(connectionString);
        return services.AddSingleton<IDbConnectionFactory>(_ => new NpgsqlConnectionFactory(connectionString));
    }
}
