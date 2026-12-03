using Fieldkey.Keying.Core.Ids;
using Fieldkey.Keying.Features.GetCouplet;

namespace Fieldkey.Keying.Testing;

/// <summary>Builds a <see cref="GetCoupletRequest"/>; the default opens the fixture key's first couplet.</summary>
public sealed class GetCoupletRequestBuilder
{
    private CoupletId _couplet = CoupletId.From("solidago-1");

    public GetCoupletRequestBuilder WithCouplet(string id)
    {
        _couplet = CoupletId.From(id);
        return this;
    }

    /// <summary>An unset id, as a request body with no couplet field binds to.</summary>
    public GetCoupletRequestBuilder WithNoCouplet()
    {
#pragma warning disable VOG009 // the uninitialized id is the input under test (GetCoupletValidator refuses it)
        _couplet = default;
#pragma warning restore VOG009
        return this;
    }

    public GetCoupletRequest Build() => new(_couplet);
}
