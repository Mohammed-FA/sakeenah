using System.Text;
using System.Text.Json.Serialization;
using System.Threading.RateLimiting;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Diagnostics;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi;
using Sakeenah.Api;
using Sakeenah.Application;
using Sakeenah.Infrastructure;
using Sakeenah.Infrastructure.Data;
using Serilog;

var builder = WebApplication.CreateBuilder(args);
builder.AddSakeenah();

builder.Services.AddOptions<JwtOptions>().BindConfiguration("Jwt").ValidateOnStart()
    .Validate(o => Encoding.UTF8.GetByteCount(o.Key) >= 32, "Jwt:Key must be a secret of at least 32 bytes.");
builder.Services.AddOptions<DispatchOptions>().BindConfiguration("Dispatch").ValidateOnStart()
    .Validate(o => o.Key.Length is 0 or >= 32, "Dispatch:Key must have at least 32 characters.");
builder.Services.AddSingleton<JwtIssuer>();
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme).AddJwtBearer();
builder.Services.AddOptions<JwtBearerOptions>(JwtBearerDefaults.AuthenticationScheme).Configure<IOptions<JwtOptions>>((o, jwt) =>
{
    o.MapInboundClaims = false;
    o.TokenValidationParameters = new()
    {
        ValidIssuer = jwt.Value.Issuer, ValidAudience = jwt.Value.Issuer, IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwt.Value.Key)),
        ValidAlgorithms = [SecurityAlgorithms.HmacSha256], ClockSkew = TimeSpan.FromSeconds(30), NameClaimType = "name", RoleClaimType = "role"
    };
    // A deactivated administrator, or one whose password or roles changed, loses access before the token expires.
    o.Events = new() { OnTokenValidated = JwtIssuer.CheckStillValidAsync };
});

builder.Services.AddControllers().AddJsonOptions(o => o.JsonSerializerOptions.Converters.Add(new JsonStringEnumConverter()));
builder.Services.AddProblemDetails();
builder.Services.AddExceptionHandler<ErrorMapper>();
builder.Services.AddResponseCompression(o => o.EnableForHttps = true);
builder.Services.AddRateLimiter(o =>
{
    static string Client(HttpContext c) => c.Connection.RemoteIpAddress?.ToString() ?? "unknown";
    static RateLimitPartition<string> PerMinute(string key, int limit) =>
        RateLimitPartition.GetFixedWindowLimiter(key, _ => new() { PermitLimit = limit, Window = TimeSpan.FromMinutes(1) });
    o.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    // Generous, because whole mobile networks share one address.
    o.GlobalLimiter = PartitionedRateLimiter.Create<HttpContext, string>(c => PerMinute(Client(c), 300));
    o.AddPolicy("login", c => PerMinute("login " + Client(c), 10));
    o.AddPolicy("register", c => PerMinute("register " + Client(c), 30));
    o.OnRejected = async (c, _) =>
    {
        c.HttpContext.Response.Headers.RetryAfter = "60";
        await c.HttpContext.RequestServices.GetRequiredService<IProblemDetailsService>().TryWriteAsync(new() { HttpContext = c.HttpContext, ProblemDetails = { Status = 429, Title = "Too many requests" } });
    };
});

builder.Services.AddSwaggerGen(o =>
{
    o.SwaggerDoc("v1", new() { Title = "Sakeenah API", Version = "v1" });
    o.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme { Type = SecuritySchemeType.Http, Scheme = "bearer", BearerFormat = "JWT", Description = "Token from POST /api/v1/admin/auth/login" });
    o.AddSecurityRequirement(d => new() { [new("Bearer", d)] = [] });
    foreach (var xml in Directory.GetFiles(AppContext.BaseDirectory, "Sakeenah.*.xml")) o.IncludeXmlComments(xml);
});

// Public content only, read with GET and no credentials, so any origin may read it (the Safari version of the app).
builder.Services.AddCors(o => o.AddPolicy("public", p => p.AllowAnyOrigin().WithMethods("GET").WithHeaders("If-None-Match").WithExposedHeaders("ETag")));

var app = builder.Build();
if (await app.InitializeAsync(args)) return;

app.UseExceptionHandler();
app.UseStatusCodePages();
if (!app.Environment.IsDevelopment())
{
    app.UseHsts();
    app.UseHttpsRedirection();
}
app.Use((ctx, next) =>
{
    ctx.Response.Headers.XContentTypeOptions = "nosniff";
    return next();
});
app.UseSerilogRequestLogging();
app.UseResponseCompression();
if (app.Configuration.GetValue("Swagger:Enabled", app.Environment.IsDevelopment()))
{
    app.UseSwagger();
    app.UseSwaggerUI();
}
app.UseCors();
app.UseRateLimiter();
app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();
app.MapHealthChecks("/health").AllowAnonymous();
app.Run();

namespace Sakeenah.Api
{
    /// <summary>Turns expected failures into standard problem responses; anything else stays a plain 500 without details.</summary>
    public class ErrorMapper(IProblemDetailsService problems) : IExceptionHandler
    {
        public async ValueTask<bool> TryHandleAsync(HttpContext ctx, Exception e, CancellationToken ct)
        {
            ProblemDetails? p = e switch
            {
                NotFoundException => new() { Status = 404, Title = e.Message },
                RuleException r => new ValidationProblemDetails(new Dictionary<string, string[]> { [r.Field] = [r.Message] }) { Status = 400, Title = r.Message },
                DbUpdateConcurrencyException => new() { Status = 409, Title = "عدّل شخص آخر هذا العنصر. حدّث البيانات ثم أعد المحاولة." },
                OperationCanceledException when ctx.RequestAborted.IsCancellationRequested => new() { Status = 499, Title = "Cancelled" },
                _ => null
            };
            if (p == null) return false;
            ctx.Response.StatusCode = p.Status!.Value;
            return await problems.TryWriteAsync(new() { HttpContext = ctx, ProblemDetails = p });
        }
    }

    public partial class Program;
}
