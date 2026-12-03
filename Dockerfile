# syntax=docker/dockerfile:1
# Fieldkey images: one build stage, two small runtime targets.
#   docker build --target web    -t fieldkey-web .
#   docker build --target worker -t fieldkey-worker .
# Runtime images are Ubuntu "chiseled": no shell, no package manager, non-root user (uid 1654).
# Versions match global.json (SDK 10.0.403, which ships runtime 10.0.14); Dependabot bumps them.

FROM mcr.microsoft.com/dotnet/sdk:10.0.403 AS build
WORKDIR /src
ENV DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1 CI=true
# The web SDK decides some implicit packages (Microsoft.AspNetCore.App.Internal.Assets) from the .razor files it
# finds, so restore needs the whole src/ tree, not just the .csproj files, or locked mode reports drift (NU1004).
COPY global.json nuget.config Directory.Build.props Directory.Build.targets Directory.Packages.props \
     BannedSymbols.txt BannedSymbols.All.txt BannedSymbols.NonHost.txt CodeMetricsConfig.txt .editorconfig ./
COPY src/ src/
RUN dotnet restore src/Fieldkey.Web.Host/Fieldkey.Web.Host.csproj --locked-mode \
 && dotnet restore src/Fieldkey.Worker/Fieldkey.Worker.csproj --locked-mode
ARG SOURCE_REVISION=local
RUN dotnet publish src/Fieldkey.Web.Host/Fieldkey.Web.Host.csproj -c Release --no-restore -o /out/web \
      -p:SourceRevisionId=$SOURCE_REVISION -p:UseAppHost=false \
 && dotnet publish src/Fieldkey.Worker/Fieldkey.Worker.csproj -c Release --no-restore -o /out/worker \
      -p:SourceRevisionId=$SOURCE_REVISION -p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:10.0.14-noble-chiseled AS web
WORKDIR /app
COPY --from=build /out/web ./
ENV ASPNETCORE_HTTP_PORTS=8080 \
    ASPNETCORE_FORWARDEDHEADERS_ENABLED=true \
    DOTNET_gcServer=0
EXPOSE 8080
USER $APP_UID
ENTRYPOINT ["dotnet", "Fieldkey.Web.Host.dll"]

FROM mcr.microsoft.com/dotnet/runtime:10.0.14-noble-chiseled AS worker
WORKDIR /app
COPY --from=build /out/worker ./
COPY db/migrations ./db/migrations
ENV DOTNET_gcServer=0
USER $APP_UID
ENTRYPOINT ["dotnet", "Fieldkey.Worker.dll"]
