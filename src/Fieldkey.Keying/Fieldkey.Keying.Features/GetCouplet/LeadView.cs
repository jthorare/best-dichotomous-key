namespace Fieldkey.Keying.Features.GetCouplet;

/// <summary>One lead as the reader sees it.</summary>
/// <param name="Label">The lead's label in the key, e.g. "1a".</param>
/// <param name="Text">The original key wording.</param>
/// <param name="Result">Where choosing it leads: the next couplet's id or a species name.</param>
public sealed record LeadView(string Label, string Text, string Result);
