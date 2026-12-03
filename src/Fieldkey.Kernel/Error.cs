namespace Fieldkey.Kernel;

/// <summary>An expected failure with a stable catalogue code (for example <c language="text">KEY-001</c>). Exceptions are for bugs only.</summary>
/// <param name="Code">Stable catalogue code, never reworded once shipped.</param>
/// <param name="Kind">How a host should surface it.</param>
/// <param name="Message">One plain sentence for logs and problem details.</param>
public sealed record Error(string Code, ErrorKind Kind, string Message);
