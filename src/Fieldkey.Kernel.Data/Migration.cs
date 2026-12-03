namespace Fieldkey.Kernel.Data;

/// <summary>One plain-SQL migration file from <c language="text">db/migrations/</c>.</summary>
/// <param name="Id">The file name without <c language="text">.sql</c>, e.g. <c language="text">0001_infra</c>; ordinal order is apply order.</param>
/// <param name="Sql">The file's text.</param>
/// <param name="Sha256">Lowercase hex SHA-256 of the text; an applied file must never change.</param>
public sealed record Migration(string Id, string Sql, string Sha256);
