using Fieldkey.Keying.Core.Ids;

namespace Fieldkey.Keying.Features.GetCouplet;

/// <summary>One couplet: the plant question and its two leads, in key order.</summary>
/// <param name="Couplet">The couplet's id.</param>
/// <param name="Title">The plant question, e.g. "Inflorescence shape".</param>
/// <param name="Leads">Exactly two leads (a, then b).</param>
public sealed record GetCoupletResponse(CoupletId Couplet, string Title, IReadOnlyList<LeadView> Leads);
