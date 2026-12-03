using System.Xml.Linq;

namespace Fieldkey.Architecture.Tests;

[Trait("Lane", "integration")]
public sealed class RegistryTests
{
    [Fact]
    public void Every_production_project_in_the_solution_is_registered()
    {
        var root = new DirectoryInfo(AppContext.BaseDirectory);
        while (root is not null && !File.Exists(Path.Combine(root.FullName, "Fieldkey.slnx")))
        {
            root = root.Parent;
        }

        Assert.NotNull(root);
        var inSolution = XDocument.Load(Path.Combine(root.FullName, "Fieldkey.slnx"))
            .Descendants("Project")
            .Select(static p => Path.GetFileNameWithoutExtension((string?)p.Attribute("Path") ?? string.Empty))
            .Where(static n => !n.EndsWith(".Tests", StringComparison.Ordinal) && !n.EndsWith(".Testing", StringComparison.Ordinal));

        var missing = inSolution.Except(Packages.AllProjects, StringComparer.Ordinal).ToList();
        Assert.True(missing.Count == 0, $"ARCH-REG-001: not in Packages.cs: {string.Join(", ", missing)}. Fix: register it and add a ProjectReference.");
    }

    [Fact]
    public void Every_registered_assembly_is_loaded_into_the_rules()
    {
        var loaded = Packages.Architecture.Assemblies.Select(static a => a.Name.Split(',')[0]).ToHashSet(StringComparer.Ordinal);

        var missing = Packages.AllProjects.Where(p => !loaded.Contains(p)).ToList();

        Assert.True(missing.Count == 0, $"ARCH-REG-002: registered but not loaded: {string.Join(", ", missing)}.");
    }
}
