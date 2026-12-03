using Fieldkey.Kernel;
using Fieldkey.Kernel.Services;

namespace Fieldkey.Keying.Features.GetCouplet;

/// <summary>
/// Red-first stub (.agents/rules/csharp-testing.md "Red first"): no constructor parameters, Handle throws. The
/// implement step adds the couplet-reader port to the constructor and replaces the throw.
/// </summary>
internal sealed class GetCoupletService : IService<GetCoupletRequest, GetCoupletResponse>
{
    public ValueTask<Result<GetCoupletResponse>> Handle(GetCoupletRequest request, CancellationToken cancellationToken) =>
        throw new NotSupportedException("red: GetCouplet is not implemented yet (GetCouplet_returns_both_leads).");
}
