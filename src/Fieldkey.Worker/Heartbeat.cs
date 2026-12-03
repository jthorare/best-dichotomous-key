namespace Fieldkey.Worker;

/// <summary>
/// The worker shell's only job today: log a heartbeat every few minutes so a stuck or dead worker is visible in
/// the logs. Real jobs (extraction, bundle builds) replace it.
/// </summary>
internal sealed partial class Heartbeat(TimeProvider clock, ILogger<Heartbeat> logger) : BackgroundService
{
    internal static readonly TimeSpan Interval = TimeSpan.FromMinutes(5);

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        LogStarted(logger, Interval);
        using var timer = new PeriodicTimer(Interval, clock);
        while (await timer.WaitForNextTickAsync(stoppingToken).ConfigureAwait(false))
        {
            LogBeat(logger);
        }
    }

    [LoggerMessage(EventId = 1, Level = LogLevel.Information, Message = "Worker started; heartbeat every {Interval}")]
    private static partial void LogStarted(ILogger logger, TimeSpan interval);

    [LoggerMessage(EventId = 2, Level = LogLevel.Information, Message = "Worker heartbeat")]
    private static partial void LogBeat(ILogger logger);
}
