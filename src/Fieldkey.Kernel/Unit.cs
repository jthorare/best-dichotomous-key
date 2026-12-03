namespace Fieldkey.Kernel;

/// <summary>The "no value" success, for results that carry no data.</summary>
public readonly record struct Unit
{
    /// <summary>The only value.</summary>
    public static Unit Value => default;
}
