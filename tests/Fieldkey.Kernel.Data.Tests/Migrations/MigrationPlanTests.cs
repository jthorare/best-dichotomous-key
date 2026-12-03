namespace Fieldkey.Kernel.Data.Tests.Migrations;

[Trait("Lane", "unit")]
public sealed class MigrationPlanTests
{
    [Fact]
    public void Pending_lists_unapplied_migrations_in_file_name_order()
    {
        var all = new[] { Migration("0002_couplet.sql"), Migration("0001_infra.sql"), Migration("0001a_extra.sql") };

        var pending = MigrationPlan.Pending(all, new Dictionary<string, string>(StringComparer.Ordinal));

        Assert.Equal(["0001_infra", "0001a_extra", "0002_couplet"], pending.Value.Select(m => m.Id), StringComparer.Ordinal);
    }

    [Fact]
    public void Pending_skips_what_was_applied()
    {
        var infra = Migration("0001_infra.sql");
        var all = new[] { infra, Migration("0002_couplet.sql") };

        var pending = MigrationPlan.Pending(all, new Dictionary<string, string>(StringComparer.Ordinal) { [infra.Id] = infra.Sha256 });

        Assert.Equal(["0002_couplet"], pending.Value.Select(m => m.Id), StringComparer.Ordinal);
    }

    [Fact]
    public void Pending_refuses_an_applied_migration_whose_file_changed()
    {
        var all = new[] { Migration("0001_infra.sql", "select 2;") };

        var pending = MigrationPlan.Pending(all, new Dictionary<string, string>(StringComparer.Ordinal) { ["0001_infra"] = Migration("0001_infra.sql").Sha256 });

        Assert.Equal("DB-MIGRATION-003", pending.Error.Code);
    }

    [Fact]
    public void Pending_refuses_an_applied_migration_whose_file_is_gone()
    {
        var pending = MigrationPlan.Pending([], new Dictionary<string, string>(StringComparer.Ordinal) { ["0001_infra"] = "abc" });

        Assert.Equal("DB-MIGRATION-002", pending.Error.Code);
    }

    [Theory]
    [InlineData("1_infra.sql")]
    [InlineData("0001-infra.sql")]
    [InlineData("0001_Infra.sql")]
    [InlineData("0001_infra.txt")]
    public void FromFile_refuses_a_badly_named_file(string name) =>
        Assert.Equal("DB-MIGRATION-001", MigrationPlan.FromFile(name, "select 1;").Error.Code);

    private static Migration Migration(string name, string sql = "select 1;") => MigrationPlan.FromFile(name, sql).Value;
}
