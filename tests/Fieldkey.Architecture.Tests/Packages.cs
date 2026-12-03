using System.Reflection;
using ArchUnitNET.Loader;
using ArchArchitecture = ArchUnitNET.Domain.Architecture;

namespace Fieldkey.Architecture.Tests;

/// <summary>The registry: every production assembly, by layer. A new project registers here (ARCH-REG-001).</summary>
internal static class Packages
{
    public static readonly string[] Shaped = ["Fieldkey.Keying"];

    public static readonly string[] TierZero = ["Fieldkey.Kernel", "Fieldkey.Kernel.Data"];

    public static readonly string[] Hosts = ["Fieldkey.Web.Host", "Fieldkey.Worker"];

    public static IEnumerable<string> AllProjects =>
        TierZero.Concat(Hosts).Concat(Shaped.SelectMany(static p => new[] { $"{p}.Core", $"{p}.Features", $"{p}.Infrastructure" }));

    public static ArchArchitecture Architecture { get; } = new ArchLoader()
        .LoadAssemblies([.. AllProjects.Select(static name => Assembly.Load(name))])
        .Build();
}
