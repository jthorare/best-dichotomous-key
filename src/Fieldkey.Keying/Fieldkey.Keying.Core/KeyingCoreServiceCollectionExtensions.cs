using Microsoft.Extensions.DependencyInjection;

namespace Fieldkey.Keying.Core;

/// <summary>Registers Keying Core's own types. Only a host calls it.</summary>
public static class KeyingCoreServiceCollectionExtensions
{
    /// <summary>Nothing to register yet: Core has only records and ports so far.</summary>
    public static IServiceCollection AddKeyingCore(this IServiceCollection services) => services;
}
