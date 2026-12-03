using Fieldkey.Kernel.Data;
using Microsoft.Extensions.DependencyInjection;

namespace Fieldkey.Keying.Infrastructure;

/// <summary>Registers Keying's adapters. The host passes the environment; this project reads its own settings.</summary>
public static class KeyingInfrastructureServiceCollectionExtensions
{
    /// <summary>The Postgres connection factory today; the couplet repository lands with GetCouplet's implement step.</summary>
    public static IServiceCollection AddKeyingInfrastructure(this IServiceCollection services, Func<string, string?> environment)
    {
        var settings = KeyingSettings.From(environment);
        return services.AddPostgres(settings.DatabaseConnectionString);
    }
}
