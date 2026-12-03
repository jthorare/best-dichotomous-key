using Fieldkey.Worker;

var builder = Host.CreateApplicationBuilder(args);
WorkerApp.ConfigureServices(builder, Environment.GetEnvironmentVariable);
WorkerComposition.Compose(builder.Services, Environment.GetEnvironmentVariable, TimeProvider.System);

using var host = builder.Build();
return await WorkerApp.Run(host, args).ConfigureAwait(false);
