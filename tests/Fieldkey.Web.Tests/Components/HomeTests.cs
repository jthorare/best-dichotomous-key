using Bunit;
using Fieldkey.Web.Host.Components.Pages;

namespace Fieldkey.Web.Tests.Components;

[Trait("Lane", "unit")]
public sealed class HomeTests
{
    [Fact]
    public void Home_shows_the_wordmark_and_a_labelled_drawing_and_no_other_text()
    {
        using var context = new BunitContext();

        var page = context.Render<Home>();

        Assert.Equal("Fieldkey", page.Find("h1").TextContent);
        var drawing = page.Find("svg[role=img]");
        Assert.Equal("Goldenrod stem", drawing.QuerySelector("title")?.TextContent);
        // DESIGN_ETHOS.md: no system text. The only words are the wordmark and the drawing's accessible name.
        Assert.Empty(page.FindAll("p"));
        Assert.Empty(page.FindAll("button"));
    }
}
