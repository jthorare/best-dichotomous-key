using System.Text.Json;
using Fieldkey.Keying.Core.Ids;

namespace Fieldkey.Keying.Tests.Ids;

[Trait("Lane", "unit")]
public sealed class CoupletIdTests
{
    [Theory]
    [InlineData("solidago-1")]
    [InlineData("a")]
    public void CoupletId_accepts_lowercase_slugs(string value) => Assert.True(CoupletId.TryFrom(value, out _));

    [Theory]
    [InlineData("")]
    [InlineData("Solidago-1")]
    [InlineData("solidago 1")]
    [InlineData("solidago/1")]
    public void CoupletId_refuses_anything_else(string value) => Assert.False(CoupletId.TryFrom(value, out _));

    [Fact]
    public void CoupletId_round_trips_through_json_as_a_string()
    {
        var id = CoupletId.From("solidago-2");

        var json = JsonSerializer.Serialize(id, KeyingTestJsonContext.Default.CoupletId);

        Assert.Equal("\"solidago-2\"", json);
        Assert.Equal(id, JsonSerializer.Deserialize(json, KeyingTestJsonContext.Default.CoupletId));
    }

    [Fact]
    public void CoupletId_refuses_an_invalid_json_value() =>
        Assert.Throws<JsonException>(() => JsonSerializer.Deserialize("\"Not Valid\"", KeyingTestJsonContext.Default.CoupletId));
}
