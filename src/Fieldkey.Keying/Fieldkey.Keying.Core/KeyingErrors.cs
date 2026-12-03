using Fieldkey.Kernel;

namespace Fieldkey.Keying.Core;

/// <summary>The keying error catalogue. Codes are stable once shipped.</summary>
public static class KeyingErrors
{
    /// <summary>KEY-001: the request names no couplet.</summary>
    public static Error CoupletMissing { get; } = new("KEY-001", ErrorKind.Validation, "Name the couplet to open.");

    /// <summary>KEY-002: no couplet has that id.</summary>
    public static Error CoupletNotFound { get; } = new("KEY-002", ErrorKind.NotFound, "No couplet has that id.");
}
