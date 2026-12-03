using Fieldkey.Web.Host.Components;
using Fieldkey.Web.Host.Endpoints;
using Fieldkey.Web.Host.Health;
using Microsoft.AspNetCore.Diagnostics.HealthChecks;
using OpenTelemetry;
using OpenTelemetry.Metrics;
using OpenTelemetry.Resources;
using OpenTelemetry.Trace;

namespace Fieldkey.Web.Host;

/// <summary>Framework wiring for the web host: logging, telemetry, Razor components, health, OpenAPI, the pipeline.</summary>
internal static class WebApp
{
    internal const string ServiceName = "fieldkey-web";

    public static void ConfigureServices(WebApplicationBuilder builder, Func<string, string?> environment)
    {
        // One JSON object per log line on stdout (Docker collects it); scopes carry the trace id.
        _ = builder.Logging.ClearProviders();
        _ = builder.Logging.AddJsonConsole(static o =>
        {
            o.IncludeScopes = true;
            o.UseUtcTimestamp = true;
            o.TimestampFormat = "yyyy-MM-ddTHH:mm:ss.fffZ";
        });
        AddTelemetry(builder, environment);

        _ = builder.Services.AddRazorComponents().AddInteractiveServerComponents();
        _ = builder.Services.AddProblemDetails();
        _ = builder.Services.AddOpenApi();
        _ = builder.Services.ConfigureHttpJsonOptions(static o => o.SerializerOptions.TypeInfoResolverChain.Insert(0, FieldkeyJsonContext.Default));
        _ = builder.Services.AddHealthChecks().AddCheck<DatabaseReadyCheck>("database", tags: ["ready"]);
    }

    public static void ConfigurePipeline(WebApplication app)
    {
        _ = app.UseExceptionHandler();
        _ = app.UseStatusCodePages();
        _ = app.UseAntiforgery();

        _ = app.MapStaticAssets();
        // Liveness: the process answers. Readiness: Postgres answers too (Caddy and Compose probe these).
        _ = app.MapHealthChecks("/healthz", new HealthCheckOptions { Predicate = static _ => false });
        _ = app.MapHealthChecks("/readyz", new HealthCheckOptions { Predicate = static c => c.Tags.Contains("ready") });
        _ = app.MapOpenApi();
        _ = app.MapGroup("/api").MapMetaEndpoints();
        // Static SSR by default; a page opts into interactivity with @rendermode InteractiveServer.
        _ = app.MapRazorComponents<App>().AddInteractiveServerRenderMode();
    }

    private static void AddTelemetry(WebApplicationBuilder builder, Func<string, string?> environment)
    {
        var otel = builder.Services.AddOpenTelemetry()
            .ConfigureResource(static r => r.AddService(ServiceName))
            .WithTracing(static t => t
                .AddAspNetCoreInstrumentation()
                .AddHttpClientInstrumentation()
                .AddSource("Fieldkey.*", "Npgsql"))
            .WithMetrics(static m => m
                .AddAspNetCoreInstrumentation()
                .AddHttpClientInstrumentation()
                .AddRuntimeInstrumentation()
                .AddMeter("Fieldkey.*", "Npgsql"));

        // Export only when a collector is configured (.env.example: OTEL_EXPORTER_OTLP_ENDPOINT); otherwise spans and
        // metrics stay in-process and logs go to stdout only.
        if (!string.IsNullOrWhiteSpace(environment("OTEL_EXPORTER_OTLP_ENDPOINT")))
        {
            _ = builder.Logging.AddOpenTelemetry(static o => o.IncludeScopes = true);
            _ = otel.UseOtlpExporter();
        }
    }
}
