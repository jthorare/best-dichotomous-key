using Fieldkey.Kernel.Services;
using Fieldkey.Web.Host;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Time.Testing;

namespace Fieldkey.Web.Tests;

/// <summary>DI validation over the real Composition.Compose (.agents/rules/csharp.md "Dependency injection").</summary>
[Trait("Lane", "unit")]
public sealed class HostTests
{
    [Fact]
    public async Task Compose_builds_with_validation_and_resolves_every_service()
    {
        var services = new ServiceCollection().AddLogging();
        _ = Composition.Compose(services, static _ => null, new FakeTimeProvider());

        await using var provider = services.BuildServiceProvider(new ServiceProviderOptions { ValidateOnBuild = true, ValidateScopes = true });
        await using var scope = provider.CreateAsyncScope();

        var serviceTypes = services
            .Select(d => d.ServiceType)
            .Where(t => t.IsGenericType && t.GetGenericTypeDefinition() == typeof(IService<,>))
            .ToList();
        Assert.NotEmpty(serviceTypes);
        Assert.All(serviceTypes, t => Assert.NotNull(scope.ServiceProvider.GetRequiredService(t)));
    }
}
