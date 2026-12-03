namespace Fieldkey.Kernel;

/// <summary>Either a value or an <see cref="Error"/>. Built by implicit conversion from either.</summary>
/// <typeparam name="T">The success value.</typeparam>
public sealed class Result<T>
{
    private Result(T value)
    {
        Payload = value;
    }

    private Result(Error error)
    {
        Failure = error;
    }

    private T? Payload { get; }

    private Error? Failure { get; }

    /// <summary>True when the result holds a value.</summary>
    public bool IsSuccess => Failure is null;

    /// <summary>True when the result holds an error.</summary>
    public bool IsError => Failure is not null;

    /// <summary>The value; throws when the result is an error (check <see cref="IsError"/> first).</summary>
    public T Value => Failure is null
        ? Payload! // why: Payload is always assigned on the success path; T itself may be nullable.
        : throw new InvalidOperationException($"Result is an error ({Failure.Code}); check IsError before reading Value.");

    /// <summary>The error; throws when the result is a success.</summary>
    public Error Error => Failure ?? throw new InvalidOperationException("Result is a success; it has no Error.");

    /// <summary>Wraps a value.</summary>
    public static implicit operator Result<T>(T value) => new(value);

    /// <summary>Wraps an error.</summary>
    public static implicit operator Result<T>(Error error)
    {
        ArgumentNullException.ThrowIfNull(error);
        return new Result<T>(error);
    }

    /// <summary>Folds the result into one value.</summary>
    public TOut Match<TOut>(Func<T, TOut> onSuccess, Func<Error, TOut> onError)
    {
        ArgumentNullException.ThrowIfNull(onSuccess);
        ArgumentNullException.ThrowIfNull(onError);
        return Failure is null ? onSuccess(Value) : onError(Failure);
    }
}
