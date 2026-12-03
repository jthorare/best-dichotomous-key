using ArchUnitNET.Domain;

namespace Fieldkey.Architecture.Tests;

/// <summary>
/// Package shape Host -> Features -> Core &lt;- Infrastructure (.agents/rules/csharp.md). Each failure names the
/// rule id, the offending type and dependency, and the fix.
/// </summary>
[Trait("Lane", "integration")]
public sealed class LayerRules
{
    private static readonly string[] _technology = ["Npgsql", "System.Data", "System.Net.Http", "Microsoft.AspNetCore", "Fieldkey.Kernel.Data"];

    public static TheoryData<string> ShapedPackages => [.. Packages.Shaped];

    [Theory]
    [MemberData(nameof(ShapedPackages))]
    public void Core_depends_on_nothing_else_in_its_package(string package) =>
        AssertNoDependency("ARCH-DIR-001", $"{package}.Core", [$"{package}.Features", $"{package}.Infrastructure"], "move the type into Core or invert it behind a port");

    [Theory]
    [MemberData(nameof(ShapedPackages))]
    public void Features_depend_only_on_core(string package) =>
        AssertNoDependency("ARCH-DIR-002", $"{package}.Features", [$"{package}.Infrastructure", .. Packages.Hosts], "depend on a Core port; Infrastructure implements it");

    [Theory]
    [MemberData(nameof(ShapedPackages))]
    public void Infrastructure_never_uses_features_or_hosts(string package) =>
        AssertNoDependency("ARCH-DIR-003", $"{package}.Infrastructure", [$"{package}.Features", .. Packages.Hosts], "Infrastructure implements Core ports only");

    [Theory]
    [MemberData(nameof(ShapedPackages))]
    public void Core_and_features_use_no_technology_type(string package)
    {
        AssertNoDependency("ARCH-PORT-001", $"{package}.Core", _technology, "declare a port in Core; implement it in Infrastructure");
        AssertNoDependency("ARCH-PORT-001", $"{package}.Features", _technology, "declare a port in Core; implement it in Infrastructure");
    }

    [Theory]
    [MemberData(nameof(ShapedPackages))]
    public void No_slice_uses_another_slice(string package)
    {
        var prefix = $"{package}.Features.";
        var violations =
            from type in TypesIn($"{package}.Features")
            let slice = SliceOf(type.Namespace.FullName, prefix)
            where slice is not null
            from dependency in type.Dependencies
            let target = SliceOf(dependency.Target.Namespace.FullName, prefix)
            where target is not null && !string.Equals(target, slice, StringComparison.Ordinal)
            select $"{type.FullName} -> {dependency.Target.FullName}";
        AssertNone("ARCH-SLICE-001", violations, "a second use moves the logic into Core");
    }

    [Theory]
    [MemberData(nameof(ShapedPackages))]
    public void Only_the_registration_class_is_public_in_infrastructure(string package)
    {
        var violations = TypesIn($"{package}.Infrastructure")
            .Where(static t => t.Visibility == Visibility.Public && !t.Name.EndsWith("ServiceCollectionExtensions", StringComparison.Ordinal))
            .Select(static t => t.FullName);
        AssertNone("ARCH-INFRA-001", violations, "make it internal; repositories return Core types");
    }

    [Fact]
    public void No_grab_bag_namespaces()
    {
        string[] banned = ["Common", "Shared", "Utils", "Helpers"];
        var violations = Packages.Architecture.Namespaces
            .Select(static n => n.FullName)
            .Where(n => n.StartsWith("Fieldkey", StringComparison.Ordinal) && n.Split('.').Intersect(banned, StringComparer.Ordinal).Any());
        AssertNone("ARCH-NAME-001", violations, "name the namespace after what it holds");
    }

    private static void AssertNoDependency(string rule, string assembly, string[] forbiddenPrefixes, string fix)
    {
        var violations =
            from type in TypesIn(assembly)
            from dependency in type.Dependencies
            let target = dependency.Target.FullName
            where forbiddenPrefixes.Any(p => target.StartsWith(p + ".", StringComparison.Ordinal) || string.Equals(target, p, StringComparison.Ordinal))
            select $"{type.FullName} -> {target}";
        AssertNone(rule, violations, fix);
    }

    private static IEnumerable<IType> TypesIn(string assembly) =>
        Packages.Architecture.Types.Where(t => string.Equals(t.Assembly.Name.Split(',')[0], assembly, StringComparison.Ordinal)
            && !t.FullName.Contains('<', StringComparison.Ordinal));

    private static string? SliceOf(string ns, string prefix) =>
        ns.StartsWith(prefix, StringComparison.Ordinal) ? ns[prefix.Length..].Split('.')[0] : null;

    private static void AssertNone(string rule, IEnumerable<string> violations, string fix)
    {
        var found = violations.Distinct(StringComparer.Ordinal).ToList();
        Assert.True(found.Count == 0, $"{rule}: {string.Join("; ", found)}. Fix: {fix}.");
    }
}
