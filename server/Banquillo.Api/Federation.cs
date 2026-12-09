namespace Banquillo.Api;

/// Descarga páginas de la federación para el panel, que no puede hacerlo desde
/// el navegador. Solo de las webs de Import:Hosts (y sus subdominios): la API
/// nunca pide otra dirección que le indique un usuario.
public static class Federation
{
    const int MaxBytes = 3 * 1024 * 1024;

    // Sin redirecciones automáticas: cada salto se comprueba.
    static readonly HttpClient Http = new(new SocketsHttpHandler { AllowAutoRedirect = false })
    {
        Timeout = TimeSpan.FromSeconds(20),
        MaxResponseContentBufferSize = MaxBytes,
    };

    public static bool Allowed(Uri uri, IReadOnlyCollection<string> hosts) =>
        uri.Scheme == Uri.UriSchemeHttps && uri.IsDefaultPort && uri.UserInfo.Length == 0
        && hosts.Any(h => uri.Host.Equals(h, StringComparison.OrdinalIgnoreCase)
            || uri.Host.EndsWith("." + h, StringComparison.OrdinalIgnoreCase));

    public static void MapFederation(this WebApplication app)
    {
        var hosts = app.Configuration.GetSection("Import:Hosts").Get<string[]>() ?? ["rffm.es"];

        app.MapPost("/api/federation-page", async (FederationPage body) =>
        {
            var address = (body.Url ?? "").Trim();
            if (!address.Contains("://")) address = "https://" + address;
            if (!Uri.TryCreate(address, UriKind.Absolute, out var uri)) return Results.BadRequest();
            try
            {
                for (var hop = 0; hop < 4; hop++)
                {
                    if (!Allowed(uri, hosts)) return Results.BadRequest();
                    using var response = await Http.GetAsync(uri);
                    if ((int)response.StatusCode is >= 300 and < 400 && response.Headers.Location is { } next)
                    {
                        uri = new Uri(uri, next);
                        continue;
                    }
                    if (!response.IsSuccessStatusCode) break;
                    return Results.Ok(new { html = await response.Content.ReadAsStringAsync() });
                }
            }
            catch (Exception e) when (e is HttpRequestException or TaskCanceledException
                                          or InvalidOperationException)
            {
                // No responde, tarda demasiado o la página es enorme.
            }
            return Results.StatusCode(StatusCodes.Status502BadGateway);
        })
            .WithTags("Plantillas")
            .RequireAuthorization("teams")
            .RequireRateLimiting("auth")
            .WithSummary("Descargar una página de la federación").Produces(200).Produces(400).Produces(502);
    }
}
