using System.Data.Common;

namespace Fieldkey.Kernel.Data;

/// <summary>Opens database connections. Repositories take this, never a connection string.</summary>
public interface IDbConnectionFactory
{
    /// <summary>Opens a pooled connection; the caller disposes it.</summary>
    public ValueTask<DbConnection> Open(CancellationToken cancellationToken);
}
