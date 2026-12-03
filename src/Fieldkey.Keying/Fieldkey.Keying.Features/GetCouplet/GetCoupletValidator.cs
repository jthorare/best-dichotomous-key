using Fieldkey.Kernel;
using Fieldkey.Kernel.Services;
using Fieldkey.Keying.Core;

namespace Fieldkey.Keying.Features.GetCouplet;

/// <summary>Refuses a request whose couplet id was never set (a default struct).</summary>
internal sealed class GetCoupletValidator : IValidator<GetCoupletRequest>
{
    public Result<Unit> Validate(GetCoupletRequest value)
    {
        ArgumentNullException.ThrowIfNull(value);
        return value.Couplet.IsInitialized() ? Unit.Value : KeyingErrors.CoupletMissing;
    }
}
