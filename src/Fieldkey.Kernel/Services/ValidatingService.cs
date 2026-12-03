namespace Fieldkey.Kernel.Services;

/// <summary>Decorator: runs the validator, then the inner service only when the request is valid.</summary>
/// <typeparam name="TRequest">The slice's request record.</typeparam>
/// <typeparam name="TResponse">The slice's response record.</typeparam>
public sealed class ValidatingService<TRequest, TResponse>(IService<TRequest, TResponse> inner, IValidator<TRequest> validator)
    : IService<TRequest, TResponse>
    where TRequest : notnull
{
    /// <inheritdoc />
    public ValueTask<Result<TResponse>> Handle(TRequest request, CancellationToken cancellationToken)
    {
        var valid = validator.Validate(request);
        return valid.IsError
            ? ValueTask.FromResult<Result<TResponse>>(valid.Error)
            : inner.Handle(request, cancellationToken);
    }
}
