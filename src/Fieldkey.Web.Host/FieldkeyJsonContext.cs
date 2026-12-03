using System.Text.Json.Serialization;
using Fieldkey.Web.Host.Endpoints;

namespace Fieldkey.Web.Host;

/// <summary>The web host's one source-generated JSON context (no reflection-based serialization).</summary>
[JsonSourceGenerationOptions(System.Text.Json.JsonSerializerDefaults.Web)]
[JsonSerializable(typeof(BuildInfo))]
internal sealed partial class FieldkeyJsonContext : JsonSerializerContext;
