namespace Fieldkey.Web.Host.Endpoints;

/// <summary>What build is running (for smoke checks and support).</summary>
/// <param name="Service">The service name.</param>
/// <param name="Version">The informational version (git sha in CI builds).</param>
internal sealed record BuildInfo(string Service, string Version);
