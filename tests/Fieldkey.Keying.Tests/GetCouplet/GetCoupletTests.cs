using Fieldkey.Kernel.Services;
using Fieldkey.Keying.Core;
using Fieldkey.Keying.Features.GetCouplet;
using Fieldkey.Keying.Testing;

namespace Fieldkey.Keying.Tests.GetCouplet;

[Trait("Lane", "unit")]
public sealed class GetCoupletTests
{
    // Red-first placeholder (.agents/rules/csharp-testing.md "Red first"). Sindri's rule keeps a red test only in
    // the red commit of a slice's branch; this foundation has no history yet, so the red test is quarantined with
    // Skip to keep CI green. The implement step deletes Skip, writes the real assertion and adds the reader port.
#pragma warning disable xUnit1004 // quarantine: red-first placeholder, see the comment above (listed by CI's quarantine job)
    [Fact(Skip = "red: GetCouplet is the first slice to implement (owner's first feature PR); unskip in its red commit")]
#pragma warning restore xUnit1004
    public async Task GetCouplet_returns_both_leads()
    {
        var service = new GetCoupletService();

        var result = await service.Handle(A.GetCoupletRequest().Build(), TestContext.Current.CancellationToken);

        Assert.True(result.IsSuccess);
        Assert.Fail("red: assert Leads holds 1a and 1b of the synthetic Solidago fixture, in key order");
    }

    [Fact]
    public async Task GetCouplet_refuses_a_request_with_no_couplet()
    {
        var service = new ValidatingService<GetCoupletRequest, GetCoupletResponse>(new GetCoupletService(), new GetCoupletValidator());

        var result = await service.Handle(A.GetCoupletRequest().WithNoCouplet().Build(), TestContext.Current.CancellationToken);

        Assert.True(result.IsError);
        Assert.Equal(KeyingErrors.CoupletMissing.Code, result.Error.Code);
    }
}
