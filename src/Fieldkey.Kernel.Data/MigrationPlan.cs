using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;

namespace Fieldkey.Kernel.Data;

/// <summary>Pure planning: which migrations are pending, and whether an applied one was edited.</summary>
public static partial class MigrationPlan
{
    /// <summary>Builds a migration from a file name and its text; the name must be <c language="text">NNNN[a-z]_snake_name.sql</c>.</summary>
    public static Result<Migration> FromFile(string fileName, string sql)
    {
        ArgumentNullException.ThrowIfNull(fileName);
        ArgumentNullException.ThrowIfNull(sql);
        if (!FileNamePattern.IsMatch(fileName))
        {
            return new Error("DB-MIGRATION-001", ErrorKind.Validation,
                $"'{fileName}' is not NNNN[a-z]_snake_name.sql.");
        }

        var hash = Convert.ToHexStringLower(SHA256.HashData(Encoding.UTF8.GetBytes(sql)));
        return new Migration(fileName[..^".sql".Length], sql, hash);
    }

    /// <summary>
    /// The migrations still to apply, in order. Fails when an applied migration's file changed (edit a shipped
    /// migration and every database that ran it drifts) or disappeared.
    /// </summary>
    public static Result<IReadOnlyList<Migration>> Pending(IEnumerable<Migration> all, IReadOnlyDictionary<string, string> appliedSha256ById)
    {
        ArgumentNullException.ThrowIfNull(all);
        ArgumentNullException.ThrowIfNull(appliedSha256ById);
        var ordered = all.OrderBy(m => m.Id, StringComparer.Ordinal).ToList();
        var known = ordered.ToDictionary(m => m.Id, StringComparer.Ordinal);
        foreach (var (id, sha) in appliedSha256ById)
        {
            if (!known.TryGetValue(id, out var file))
            {
                return new Error("DB-MIGRATION-002", ErrorKind.Conflict, $"Migration {id} was applied but its file is gone.");
            }

            if (!string.Equals(file.Sha256, sha, StringComparison.Ordinal))
            {
                return new Error("DB-MIGRATION-003", ErrorKind.Conflict, $"Migration {id} changed after it was applied; add a new migration instead.");
            }
        }

        return ordered.Where(m => !appliedSha256ById.ContainsKey(m.Id)).ToList();
    }

    [GeneratedRegex("^[0-9]{4}[a-z]?_[a-z0-9_]+\\.sql$", RegexOptions.CultureInvariant, matchTimeoutMilliseconds: 1000)]
    private static partial Regex FileNamePattern { get; }
}
