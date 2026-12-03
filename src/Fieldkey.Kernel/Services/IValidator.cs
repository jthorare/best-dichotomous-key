namespace Fieldkey.Kernel.Services;

/// <summary>Checks a request before its service runs (wired by <see cref="ValidatingService{TRequest, TResponse}"/>).</summary>
/// <typeparam name="T">The request record.</typeparam>
public interface IValidator<in T>
{
    /// <summary>Returns <see cref="Unit.Value"/> when valid, otherwise a validation <see cref="Error"/>.</summary>
    public Result<Unit> Validate(T value);
}
