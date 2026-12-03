namespace Fieldkey.Keying.Testing;

/// <summary>Builders with sensible defaults: <c language="text">A.GetCoupletRequest().WithCouplet("solidago-2").Build()</c>.</summary>
public static class A
{
    public static GetCoupletRequestBuilder GetCoupletRequest() => new();
}
