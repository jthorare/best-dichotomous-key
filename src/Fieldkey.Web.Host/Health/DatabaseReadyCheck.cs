using Fieldkey.Kernel.Data;
using Microsoft.Extensions.Diagnostics.HealthChecks;

namespace Fieldkey.Web.Host.Health;

/// <summary>Ready when Postgres accepts a connection and answers <c language="text">select 1</c>.</summary>
internal sealed class DatabaseReadyCheck(IDbConnectionFactory connections) : IHealthCheck
{
    public async Task<HealthCheckResult> CheckHealthAsync(HealthCheckContext context, CancellationToken cancellationToken = default)
    {
        try
        {
            var connection = await connections.Open(cancellationToken).ConfigureAwait(false);
            await using (connection.ConfigureAwait(false))
            {
                var command = connection.CreateCommand();
                await using (command.ConfigureAwait(false))
                {
                    command.CommandText = "select 1";
                    _ = await command.ExecuteScalarAsync(cancellationToken).ConfigureAwait(false);
                }
            }

            return HealthCheckResult.Healthy();
        }
#pragma warning disable CA1031 // Host boundary: any failure to reach the database means "not ready", never a crash.
        catch (Exception ex)
#pragma warning restore CA1031
        {
            return HealthCheckResult.Unhealthy("database unreachable", ex);
        }
    }
}
