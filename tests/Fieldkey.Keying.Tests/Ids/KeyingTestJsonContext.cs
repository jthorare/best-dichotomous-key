using System.Text.Json.Serialization;
using Fieldkey.Keying.Core.Ids;

namespace Fieldkey.Keying.Tests.Ids;

[JsonSerializable(typeof(CoupletId))]
internal sealed partial class KeyingTestJsonContext : JsonSerializerContext;
