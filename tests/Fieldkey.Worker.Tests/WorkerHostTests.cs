using Fieldkey.Kernel.Data;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Time.Testing;

namespace Fieldkey.Worker.Tests;

[Trait("Lane", "unit")]
public sealed class WorkerHostTests
{
    [Fact]
    public async Task Compose_builds_with_validation()
    {
        var services = new ServiceCollection().AddLogging();
        _ = WorkerComposition.Compose(services, static _ => null, new FakeTimeProvider());

        await using var provider = services.BuildServiceProvider(new ServiceProviderOptions { ValidateOnBuild = true, ValidateScopes = true });

        Assert.NotNull(provider.GetRequiredService<MigrationRunner>());
        _ = Assert.Single(provider.GetServices<IHostedService>());
    }
}
