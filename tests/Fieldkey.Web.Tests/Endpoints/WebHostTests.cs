using System.Net;
using System.Text.Json;
using Microsoft.AspNetCore.Mvc.Testing;

namespace Fieldkey.Web.Tests.Endpoints;

/// <summary>The real host in memory (WebApplicationFactory). No database: only routes that don't need one.</summary>
[Trait("Lane", "integration")]
public sealed class WebHostTests(WebApplicationFactory<Program> factory) : IClassFixture<WebApplicationFactory<Program>>
{
    [Fact]
    public async Task Healthz_answers_without_a_database()
    {
        using var client = factory.CreateClient();

        using var response = await client.GetAsync(new Uri("/healthz", UriKind.Relative), TestContext.Current.CancellationToken);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    [Fact]
    public async Task Home_page_renders_server_side_with_the_wordmark()
    {
        using var client = factory.CreateClient();

        var html = await client.GetStringAsync(new Uri("/", UriKind.Relative), TestContext.Current.CancellationToken);

        Assert.Contains("<h1 class=\"wordmark\" tabindex=\"-1\">Fieldkey</h1>", html, StringComparison.Ordinal);
    }

    [Fact]
    public async Task OpenApi_document_lists_the_version_endpoint()
    {
        using var client = factory.CreateClient();

        var json = await client.GetStringAsync(new Uri("/openapi/v1.json", UriKind.Relative), TestContext.Current.CancellationToken);

        using var document = JsonDocument.Parse(json);
        Assert.True(document.RootElement.GetProperty("paths").TryGetProperty("/api/version", out _));
    }

    [Fact]
    public async Task Version_endpoint_returns_json()
    {
        using var client = factory.CreateClient();

        var json = await client.GetStringAsync(new Uri("/api/version", UriKind.Relative), TestContext.Current.CancellationToken);

        using var document = JsonDocument.Parse(json);
        Assert.Equal("fieldkey-web", document.RootElement.GetProperty("service").GetString());
    }
}
