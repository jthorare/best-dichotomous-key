using Fieldkey.Kernel.Data;

namespace Fieldkey.Worker;

/// <summary>The worker's composition root (Program.cs and the DI validation test both call it).</summary>
internal static class WorkerComposition
{
    internal const string DatabaseVariable = "FIELDKEY_DB_CONNECTION";
    internal const string LocalDatabase = "Host=localhost;Port=5432;Database=fieldkey;Username=fieldkey;Password=fieldkey";

    public static IServiceCollection Compose(IServiceCollection services, Func<string, string?> environment, TimeProvider clock)
    {
        var connection = environment(DatabaseVariable);
        return services
            .AddSingleton(clock)
            .AddPostgres(string.IsNullOrWhiteSpace(connection) ? LocalDatabase : connection)
            .AddSingleton<MigrationRunner>()
            .AddHostedService<Heartbeat>();
    }
}
