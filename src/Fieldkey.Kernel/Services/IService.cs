namespace Fieldkey.Kernel.Services;

/// <summary>One use case (one slice). Endpoints resolve it and call <see cref="Handle"/> once.</summary>
/// <typeparam name="TRequest">The slice's request record.</typeparam>
/// <typeparam name="TResponse">The slice's response record.</typeparam>
public interface IService<in TRequest, TResponse>
    where TRequest : notnull
{
    /// <summary>Runs the use case.</summary>
    public ValueTask<Result<TResponse>> Handle(TRequest request, CancellationToken cancellationToken);
}
