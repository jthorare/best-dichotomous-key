using Fieldkey.Web.Host;

var builder = WebApplication.CreateBuilder(args);
WebApp.ConfigureServices(builder, Environment.GetEnvironmentVariable);
Composition.Compose(builder.Services, Environment.GetEnvironmentVariable, TimeProvider.System);

var app = builder.Build();
WebApp.ConfigurePipeline(app);
await app.RunAsync().ConfigureAwait(false);
