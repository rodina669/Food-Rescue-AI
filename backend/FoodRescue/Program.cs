
using FoodRescue.Data;
using FoodRescue.Extensions;
using FoodRescue.Services;
using Microsoft.EntityFrameworkCore;

namespace FoodRescue
{
    public class Program
    {
        public static async Task Main(string[] args)
        {
            var builder = WebApplication.CreateBuilder(args);

            builder.Services.AddControllers();
            builder.Services.AddHostedService<DonationExpiryService>();
            builder.Services.AddScoped<INotificationService, NotificationService>();

            // Auth (JWT) + Swagger  <-- من شغل P5
            builder.Services.AddAppAuthentication(builder.Configuration);
            builder.Services.AddAppSwagger();

            builder.Services.AddCors(options =>
            {
                options.AddPolicy("AllowFrontend", policy =>
                    policy.AllowAnyOrigin()
                          .AllowAnyHeader()
                          .AllowAnyMethod());
            });

            builder.Services.AddDbContext<FoodRescueContext>(options =>
                options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));

            // AI Services: كل واحدة ليها Mock أو حقيقية حسب appsettings.json
            if (builder.Configuration.GetValue<bool>("AiServices:UseMockPrediction"))
                builder.Services.AddScoped<IPredictionService, MockPredictionService>();
            else
                builder.Services.AddHttpClient<IPredictionService, PredictionService>(c =>
                {
                    c.BaseAddress = new Uri(builder.Configuration["AiServices:PredictionUrl"]!);
                    c.Timeout = TimeSpan.FromSeconds(10);   // لو الخدمة اتأخرت ما نستناش 100 ثانية
                });

            if (builder.Configuration.GetValue<bool>("AiServices:UseMockRecommendation"))
                builder.Services.AddScoped<IRecommendationService, MockRecommendationService>();
            else
                builder.Services.AddHttpClient<IRecommendationService, RecommendationService>(c =>
                {
                    c.BaseAddress = new Uri(builder.Configuration["AiServices:RecommendationUrl"]!);
                    c.Timeout = TimeSpan.FromSeconds(10);   // لو الخدمة اتأخرت ما نستناش 100 ثانية
                });

            if (builder.Configuration.GetValue<bool>("AiServices:UseMockRoute"))
                builder.Services.AddScoped<IRouteService, MockRouteService>();
            else
                builder.Services.AddHttpClient<IRouteService, RouteService>(c =>
                {
                    c.BaseAddress = new Uri(builder.Configuration["AiServices:RouteUrl"]!);
                    c.Timeout = TimeSpan.FromSeconds(10);   // لو الخدمة اتأخرت ما نستناش 100 ثانية
                });

            var app = builder.Build();

            if (app.Environment.IsDevelopment())
            {
                app.UseSwagger();
                app.UseSwaggerUI();
                await DbSeeder.HashDemoPasswordsAsync(app.Services, app.Configuration);
            }

            // في الـ Development الفرونت بينادي على http://localhost:5123 مباشرة،
            // والـ redirect لـ https بيكسر الـ CORS preflight
            if (!app.Environment.IsDevelopment())
                app.UseHttpsRedirection();
            app.UseCors("AllowFrontend");
            app.UseRateLimiter();
            app.UseAuthentication();   // لازم قبل UseAuthorization
            app.UseAuthorization();
            app.MapControllers();
            await app.RunAsync();
        }
    }
}