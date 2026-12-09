using Microsoft.AspNetCore.Authorization;
using Microsoft.OpenApi;
using Scalar.AspNetCore;

namespace Banquillo.Api;

/// Documento OpenAPI (/openapi/v1.json) y su página en Scalar (/scalar).
public static class OpenApi
{
    const string Bearer = "Bearer";

    public static void AddDocs(this IServiceCollection services) => services.AddOpenApi(options =>
    {
        options.AddDocumentTransformer((document, _, _) =>
        {
            document.Info.Title = "Banquillo API";
            document.Info.Description =
                "Inicia sesión en POST /auth/login y pega el access_token en «Authentication».";
            document.Components ??= new OpenApiComponents();
            document.Components.SecuritySchemes = new Dictionary<string, IOpenApiSecurityScheme>
            {
                [Bearer] = new OpenApiSecurityScheme
                {
                    Type = SecuritySchemeType.Http,
                    Scheme = "bearer",
                    BearerFormat = "JWT",
                },
            };
            return Task.CompletedTask;
        });
        // El candado solo en lo que exige sesión.
        options.AddOperationTransformer((operation, context, _) =>
        {
            if (context.Description.ActionDescriptor.EndpointMetadata.OfType<IAuthorizeData>().Any())
            {
                operation.Security =
                [
                    new OpenApiSecurityRequirement
                    {
                        [new OpenApiSecuritySchemeReference(Bearer, context.Document)] = [],
                    },
                ];
            }
            return Task.CompletedTask;
        });
    });

    public static void MapDocs(this WebApplication app)
    {
        app.MapOpenApi();
        app.MapScalarApiReference(o => o
            .WithTitle("Banquillo API")
            .AddPreferredSecuritySchemes(Bearer));
    }
}
