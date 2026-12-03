namespace Fieldkey.Keying.Infrastructure;

/// <summary>Keying's settings, read from the environment the host passes (never IConfiguration).</summary>
/// <param name="DatabaseConnectionString">Npgsql connection string, from <c language="text">FIELDKEY_DB_CONNECTION</c>.</param>
internal sealed record KeyingSettings(string DatabaseConnectionString)
{
    internal const string DatabaseVariable = "FIELDKEY_DB_CONNECTION";

    // Local-dev default that matches docker-compose.yml; production sets the variable (deploy/README.md).
    internal const string LocalDefault = "Host=localhost;Port=5432;Database=fieldkey;Username=fieldkey;Password=fieldkey";

    public static KeyingSettings From(Func<string, string?> environment)
    {
        ArgumentNullException.ThrowIfNull(environment);
        var connection = environment(DatabaseVariable);
        return new KeyingSettings(string.IsNullOrWhiteSpace(connection) ? LocalDefault : connection);
    }
}
