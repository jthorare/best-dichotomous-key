using Fieldkey.Keying.Core.Ids;

namespace Fieldkey.Keying.Features.GetCouplet;

/// <summary>Open one couplet of a key.</summary>
/// <param name="Couplet">The couplet to open.</param>
public sealed record GetCoupletRequest(CoupletId Couplet);
