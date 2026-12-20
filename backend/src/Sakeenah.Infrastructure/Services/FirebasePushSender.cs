using FirebaseAdmin;
using FirebaseAdmin.Messaging;
using Google.Apis.Auth.OAuth2;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;
using Sakeenah.Application;

namespace Sakeenah.Infrastructure.Services;

/// <summary>FCM HTTP v1. Credentials come only from server configuration: a file path, or the JSON itself.</summary>
public class FirebasePushSender : IPushSender
{
    private readonly FirebaseMessaging? _fcm;
    private readonly ILogger<FirebasePushSender> _log;

    public FirebasePushSender(IConfiguration config, ILogger<FirebasePushSender> log)
    {
        _log = log;
        var (path, json) = (config["Firebase:CredentialsPath"], config["Firebase:CredentialsJson"]);
        if (string.IsNullOrWhiteSpace(path) && string.IsNullOrWhiteSpace(json)) return;
        try
        {
            var credential = string.IsNullOrWhiteSpace(json)
                ? CredentialFactory.FromFile<ServiceAccountCredential>(path!).ToGoogleCredential()
                : CredentialFactory.FromJson<ServiceAccountCredential>(json).ToGoogleCredential();
            var app = FirebaseApp.GetInstance("sakeenah") ?? FirebaseApp.Create(new AppOptions { Credential = credential }, "sakeenah");
            _fcm = FirebaseMessaging.GetMessaging(app);
        }
        catch (Exception e)
        {
            // Wrong push credentials must not take the whole site down; the dashboard shows push as unavailable.
            _log.LogError(e, "Firebase credentials could not be loaded");
        }
    }

    public bool IsConfigured => _fcm != null;
    public int BatchSize => 500;

    public async Task<IReadOnlyList<PushResult>> SendAsync(PushMessage m, IReadOnlyList<string> tokens, CancellationToken ct)
    {
        var message = new MulticastMessage
        {
#pragma warning disable CS0618 // the app registers with FCM tokens, see push_service.dart
            Tokens = tokens,
#pragma warning restore CS0618
            Notification = new() { Title = m.Title, Body = m.Body, ImageUrl = m.ImageUrl },
            Data = new Dictionary<string, string> { ["id"] = m.Id.ToString(), ["route"] = m.Route },
            // The tag replaces an earlier copy of the same announcement on the device.
            Android = new() { Priority = Priority.High, Notification = new() { Tag = m.Id.ToString() } },
            Apns = new() { Headers = new Dictionary<string, string> { ["apns-collapse-id"] = m.Id.ToString() }, Aps = new() { Sound = "default" } }
        };
        try
        {
            var r = await _fcm!.SendEachForMulticastAsync(message, ct);
            return [.. r.Responses.Select(x => x.IsSuccess ? new PushResult(true, x.MessageId) : Failure(x.Exception))];
        }
        catch (Exception e) when (e is not OperationCanceledException)
        {
            _log.LogError(e, "FCM batch failed");
            return [.. tokens.Select(_ => new PushResult(false, Error: e.GetType().Name, Retryable: true))];
        }
    }

    private static PushResult Failure(FirebaseMessagingException e) => new(false,
        Error: e.MessagingErrorCode?.ToString() ?? e.ErrorCode.ToString(),
        TokenInvalid: e.MessagingErrorCode is MessagingErrorCode.Unregistered or MessagingErrorCode.SenderIdMismatch,
        Retryable: e.MessagingErrorCode is MessagingErrorCode.Unavailable or MessagingErrorCode.Internal or MessagingErrorCode.QuotaExceeded or null);
}
