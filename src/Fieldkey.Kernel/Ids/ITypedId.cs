namespace Fieldkey.Kernel.Ids;

/// <summary>
/// A Vogen typed id. Declaring <see cref="IParsable{TSelf}"/> in user code is what lets the request-delegate
/// generator bind the id from a route; Vogen generates the validating TryParse.
/// </summary>
/// <typeparam name="TSelf">The id type.</typeparam>
/// <typeparam name="TValue">The primitive it wraps.</typeparam>
public interface ITypedId<TSelf, TValue> : IParsable<TSelf>
    where TSelf : struct, ITypedId<TSelf, TValue>
{
    /// <summary>The wrapped primitive.</summary>
    public TValue Value { get; }

    /// <summary>Builds the id when <paramref name="value"/> is valid.</summary>
    public static abstract bool TryFrom(TValue value, out TSelf id);
}
