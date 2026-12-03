using System.Reflection;

namespace Fieldkey.Web.Host.Endpoints;

/// <summary>Host-level endpoints that aren't a use case (no IService behind them).</summary>
internal static class MetaEndpoints
{
    private static readonly BuildInfo _build = new(
        WebApp.ServiceName,
        typeof(MetaEndpoints).Assembly.GetCustomAttribute<AssemblyInformationalVersionAttribute>()?.InformationalVersion ?? "dev");

    public static RouteGroupBuilder MapMetaEndpoints(this RouteGroupBuilder api)
    {
        _ = api.MapGet("/version", static () => TypedResults.Ok(_build))
            .WithName("GetVersion")
            .WithSummary("The running build.");
        return api;
    }
}
