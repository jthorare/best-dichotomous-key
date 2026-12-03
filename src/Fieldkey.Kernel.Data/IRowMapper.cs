using System.Data.Common;

namespace Fieldkey.Kernel.Data;

/// <summary>Maps the reader's current row to one value. One mapper per row type; no reflection.</summary>
/// <typeparam name="T">The row type (an internal Infrastructure record or a Core type).</typeparam>
public interface IRowMapper<out T>
{
    /// <summary>Reads the current row.</summary>
    public T Map(DbDataReader reader);
}
