namespace Fieldkey.Kernel;

/// <summary>What kind of expected failure an <see cref="Error"/> is; a host maps it to a status code.</summary>
public enum ErrorKind
{
    /// <summary>The request is malformed or breaks a rule (HTTP 400).</summary>
    Validation = 0,

    /// <summary>The thing asked for doesn't exist (HTTP 404).</summary>
    NotFound = 1,

    /// <summary>The request conflicts with the current state (HTTP 409).</summary>
    Conflict = 2,

    /// <summary>A dependency is down or the feature isn't available yet (HTTP 503).</summary>
    Unavailable = 3,
}
