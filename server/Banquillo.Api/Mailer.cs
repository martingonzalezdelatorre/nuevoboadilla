using System.Net;
using System.Net.Mail;

namespace Banquillo.Api;

/// Envía correos por SMTP si hay `Smtp:Host`. Sin él (desarrollo) deja el
/// mensaje en el registro, para poder copiar el enlace de recuperación.
public class Mailer(IConfiguration config, ILogger<Mailer> log)
{
    public async Task SendAsync(string to, string subject, string body)
    {
        var host = config["Smtp:Host"];
        if (string.IsNullOrWhiteSpace(host))
        {
            log.LogWarning("Correo sin SMTP configurado. Para {To}: {Subject}\n{Body}", to, subject, body);
            return;
        }
        var from = config["Smtp:From"] ?? config["Smtp:User"] ?? "banquillo@localhost";
        using var client = new SmtpClient(host, config.GetValue("Smtp:Port", 587))
        {
            EnableSsl = config.GetValue("Smtp:Ssl", true),
        };
        if (!string.IsNullOrEmpty(config["Smtp:User"]))
            client.Credentials = new NetworkCredential(config["Smtp:User"], config["Smtp:Password"]);
        using var message = new MailMessage(from, to, subject, body);
        await client.SendMailAsync(message);
    }
}
