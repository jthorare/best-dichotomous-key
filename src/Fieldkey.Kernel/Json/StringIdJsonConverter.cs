using System.Text.Json;
using System.Text.Json.Serialization;
using Fieldkey.Kernel.Ids;

namespace Fieldkey.Kernel.Json;

/// <summary>
/// Reads and writes a string-backed typed id. Vogen's own converters are off (the System.Text.Json source
/// generator can't see them and would write <c language="text">{}</c>), so every id names this converter.
/// </summary>
/// <typeparam name="TId">The id type.</typeparam>
public sealed class StringIdJsonConverter<TId> : JsonConverter<TId>
    where TId : struct, ITypedId<TId, string>
{
    /// <inheritdoc />
    public override TId Read(ref Utf8JsonReader reader, Type typeToConvert, JsonSerializerOptions options)
    {
        var text = reader.TokenType == JsonTokenType.String ? reader.GetString() ?? string.Empty : string.Empty;
        return text.Length > 0 && TId.TryFrom(text, out var id)
            ? id
            : throw new JsonException($"'{text}' is not a valid {typeof(TId).Name}.");
    }

    /// <inheritdoc />
    public override void Write(Utf8JsonWriter writer, TId value, JsonSerializerOptions options)
    {
        ArgumentNullException.ThrowIfNull(writer);
        writer.WriteStringValue(value.Value);
    }
}
