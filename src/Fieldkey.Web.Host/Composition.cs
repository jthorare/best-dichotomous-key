using Fieldkey.Keying.Core;
using Fieldkey.Keying.Features;
using Fieldkey.Keying.Infrastructure;

namespace Fieldkey.Web.Host;

/// <summary>
/// The composition root for Fieldkey's own types. Program.cs and the DI validation test both call it, so the
/// test covers the real wiring. It only calls each project's Add…() method and registers the clock.
/// </summary>
internal static class Composition
{
    public static IServiceCollection Compose(IServiceCollection services, Func<string, string?> environment, TimeProvider clock)
    {
        return services
            .AddSingleton(clock)
            .AddKeyingCore()
            .AddKeyingFeatures()
            .AddKeyingInfrastructure(environment);
    }
}
