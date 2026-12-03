using Fieldkey.Kernel.Services;
using Fieldkey.Keying.Features.GetCouplet;
using Microsoft.Extensions.DependencyInjection;

namespace Fieldkey.Keying.Features;

/// <summary>Registers every Keying slice explicitly (no assembly scanning). Only a host calls it.</summary>
public static class KeyingFeaturesServiceCollectionExtensions
{
    /// <summary>Each slice: its service, its validator, and the validating decorator as the IService.</summary>
    public static IServiceCollection AddKeyingFeatures(this IServiceCollection services)
    {
        return services
            .AddScoped<GetCoupletService>()
            .AddScoped<IValidator<GetCoupletRequest>, GetCoupletValidator>()
            .AddScoped<IService<GetCoupletRequest, GetCoupletResponse>>(static sp =>
                new ValidatingService<GetCoupletRequest, GetCoupletResponse>(
                    sp.GetRequiredService<GetCoupletService>(),
                    sp.GetRequiredService<IValidator<GetCoupletRequest>>()));
    }
}
