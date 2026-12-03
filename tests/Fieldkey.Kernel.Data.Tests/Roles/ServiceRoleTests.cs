using Npgsql;

namespace Fieldkey.Kernel.Data.Tests.Roles;

/// <summary>
/// The web service's Postgres role (db/roles/0001_service_roles.sql) is not a superuser and can't change the schema.
/// db lane: connects with FIELDKEY_TEST_WEB_DB (.env.example), the same role and password compose gives the app.
/// </summary>
[Trait("Lane", "db")]
public sealed class ServiceRoleTests
{
    private const string DefaultWebConnection =
        "Host=localhost;Port=5432;Database=fieldkey;Username=fieldkey_web;Password=fieldkey_web";

    [Fact]
    public async Task Web_role_is_not_a_superuser()
    {
        var ct = TestContext.Current.CancellationToken;
        await using var connection = await OpenAsWeb(ct);
        await using var command = new NpgsqlCommand(
            "select rolsuper, rolcreatedb, rolcreaterole, rolbypassrls from pg_roles where rolname = current_user", connection);
        await using var reader = await command.ExecuteReaderAsync(ct);

        Assert.True(await reader.ReadAsync(ct));
        Assert.Equal("fieldkey_web", connection.UserName);
        Assert.False(reader.GetBoolean(0), "rolsuper");
        Assert.False(reader.GetBoolean(1), "rolcreatedb");
        Assert.False(reader.GetBoolean(2), "rolcreaterole");
        Assert.False(reader.GetBoolean(3), "rolbypassrls");
    }

    [Fact]
    public async Task Web_role_cannot_create_in_the_schema()
    {
        var ct = TestContext.Current.CancellationToken;
        await using var connection = await OpenAsWeb(ct);
        await using var privilege = new NpgsqlCommand("select has_schema_privilege(current_user, 'public', 'CREATE')", connection);
        await using var create = new NpgsqlCommand("create table public.fk_role_probe (id int)", connection);

        Assert.False((bool)(await privilege.ExecuteScalarAsync(ct))!);
        var denied = await Assert.ThrowsAsync<PostgresException>(() => create.ExecuteNonQueryAsync(ct));
        Assert.Equal(PostgresErrorCodes.InsufficientPrivilege, denied.SqlState);
    }

    private static async Task<NpgsqlConnection> OpenAsWeb(CancellationToken ct)
    {
        var connection = new NpgsqlConnection(Environment.GetEnvironmentVariable("FIELDKEY_TEST_WEB_DB") ?? DefaultWebConnection);
        await connection.OpenAsync(ct);
        return connection;
    }
}
