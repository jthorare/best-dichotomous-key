using System.Text.Json.Serialization;
using Fieldkey.Kernel.Ids;
using Fieldkey.Kernel.Json;
using Vogen;

namespace Fieldkey.Keying.Core.Ids;

/// <summary>A couplet's stable id inside a key, e.g. <c language="text">solidago-1</c>: lowercase letters, digits and hyphens.</summary>
[ValueObject<string>(comparison: ComparisonGeneration.Omit)]
[JsonConverter(typeof(StringIdJsonConverter<CoupletId>))]
public readonly partial struct CoupletId : ITypedId<CoupletId, string>
{
    private const int MaxLength = 64;

    private static Validation Validate(string input) =>
        input.Length is > 0 and <= MaxLength && input.All(c => c is (>= 'a' and <= 'z') or (>= '0' and <= '9') or '-')
            ? Validation.Ok
            : Validation.Invalid("A couplet id is 1-64 lowercase letters, digits or hyphens.");
}
