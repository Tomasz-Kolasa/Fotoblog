using AutoMapper;
using Fotoblog.DAL;
using MailKit.Net.Smtp;
using MailKit.Security;
using MediatR;
using Microsoft.Extensions.Configuration;
using MimeKit;
using MimeKit.Text;
using System.ComponentModel.DataAnnotations;

namespace Fotoblog.BLL.Services.EmailService
{
    public class EmailService : BaseService, IEmailService
    {
        private readonly IConfiguration _configuration;
        public EmailService(ApplicationDbContext dbContext, IMapper mapper, IConfiguration configuration) : base(dbContext, mapper)
        {
            _configuration = configuration;
        }

        public async Task SendUserResetPasswordLink(string userName, string token, string userEmail)
        {
            var clientUrl = _configuration.GetSection("Client:Url").Value;

            var emailBodyTemplate = await File.ReadAllTextAsync(
                Path.Combine(
                    Environment.CurrentDirectory,
                    "wwwroot", "Templates", "Auth", "reset-password-email.html"
                ));

            var emailBody = emailBodyTemplate.Replace("{{username}}", userName)
                .Replace("{{clientUrl}}", clientUrl)
                .Replace("{{email}}", userEmail)
                .Replace("{{token}}", token);

            await Send(userEmail, "Zmiana hasła w serwisie Fotoblog", emailBody);
        }

        public async Task SendUserActivationLink(string userName, string token, string userEmail)
        {
            var clientUrl = _configuration.GetSection("Client:Url").Value;

            var emailBodyTemplate = await File.ReadAllTextAsync(
                Path.Combine(
                    Environment.CurrentDirectory,
                    "wwwroot", "Templates", "Auth", "acc-confirmation-email.html"
                ));

            var emailBody = emailBodyTemplate.Replace("{{username}}", userName)
                .Replace("{{clientUrl}}", clientUrl)
                .Replace("{{email}}", userEmail)
                .Replace("{{token}}", token);

            await Send(userEmail, "Potwierdź @ w serwisie Fotoblog", emailBody);
        }

        private async Task<Unit> Send([EmailAddress] string sendToAddress, string subject, string body)
        {
            var email = new MimeMessage();
            email.From.Add(MailboxAddress.Parse(_configuration.GetSection("Email:MailboxAddress").Value));
            email.To.Add(MailboxAddress.Parse(sendToAddress));
            email.Subject = subject;
            email.Body = new TextPart(TextFormat.Html)
            {
                Text = body
            };

            var smtpHost = _configuration["Email:SMTP"];
            var smtpPort = int.TryParse(_configuration["Email:Port"], out var parsedPort) ? parsedPort : 587;
            var enableSsl = bool.TryParse(_configuration["Email:EnableSsl"], out var parsedSsl) ? parsedSsl : true;
            var username = _configuration["Email:Username"];
            var password = _configuration["Email:Password"];

            var socketOptions = enableSsl ? SecureSocketOptions.StartTls : SecureSocketOptions.None;

            using var smtp = new SmtpClient();
            await smtp.ConnectAsync(smtpHost, smtpPort, socketOptions);

            if (!string.IsNullOrWhiteSpace(username))
            {
                await smtp.AuthenticateAsync(username, password);
            }

            await smtp.SendAsync(email);
            await smtp.DisconnectAsync(true);

            return Unit.Value;
        }
    }
}