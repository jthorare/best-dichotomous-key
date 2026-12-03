using Fieldkey.Kernel.Data;
using OpenTelemetry;
using OpenTelemetry.Metrics;
using OpenTelemetry.Resources;

namespace Fieldkey.Worker;

/// <summary>Framework wiring and the two run modes: `migrate` (one shot) or the long-running worker.</summary>
internal static partial class WorkerApp
{
    internal const string ServiceName = "fieldkey-worker";

    public static void ConfigureServices(HostApplicationBuilder builder, Func<string, string?> environment)
    {
        _ = builder.Logging.ClearProviders();
        _ = builder.Logging.AddJsonConsole(static o =>
        {
            o.IncludeScopes = true;
            o.UseUtcTimestamp = true;
            o.TimestampFormat = "yyyy-MM-ddTHH:mm:ss.fffZ";
        });

        var otel = builder.Services.AddOpenTelemetry()
            .ConfigureResource(static r => r.AddService(ServiceName))
            .WithTracing(static t => t.AddSource("Fieldkey.*", "Npgsql"))
            .WithMetrics(static m => m.AddRuntimeInstrumentation().AddMeter("Fieldkey.*", "Npgsql"));
        if (!string.IsNullOrWhiteSpace(environment("OTEL_EXPORTER_OTLP_ENDPOINT")))
        {
            _ = builder.Logging.AddOpenTelemetry(static o => o.IncludeScopes = true);
            _ = otel.UseOtlpExporter();
        }
    }

    public static async Task<int> Run(IHost host, string[] args)
    {
        if (args is ["migrate", ..])
        {
            var directory = args.Length > 1 ? args[1] : "db/migrations";
            return await Migrate(host.Services, directory).ConfigureAwait(false);
        }

        await host.RunAsync().ConfigureAwait(false);
        return 0;
    }

    private static async Task<int> Migrate(IServiceProvider services, string directory)
    {
        var logger = services.GetRequiredService<ILogger<MigrationRunner>>();
        var migrations = await MigrationRunner.ReadDirectory(directory, CancellationToken.None).ConfigureAwait(false);
        var applied = migrations.IsError
            ? migrations.Error
            : await services.GetRequiredService<MigrationRunner>().Apply(migrations.Value, CancellationToken.None).ConfigureAwait(false);
        if (applied.IsError)
        {
            LogMigrationFailed(logger, applied.Error.Code, applied.Error.Message);
            return 1;
        }

        LogMigrated(logger, applied.Value, directory);
        return 0;
    }

    [LoggerMessage(EventId = 10, Level = LogLevel.Information, Message = "Migrations done: {Count} applied from {Directory}")]
    private static partial void LogMigrated(ILogger logger, int count, string directory);

    [LoggerMessage(EventId = 11, Level = LogLevel.Error, Message = "Migrations failed: {Code} {Reason}")]
    private static partial void LogMigrationFailed(ILogger logger, string code, string reason);
}
