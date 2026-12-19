using MarketRader.Data;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Identity;
using MarketRader.Models;

var builder = WebApplication.CreateBuilder(args);

//register database access services.
builder.Services.AddSingleton<SqlConnectionFactory>();
builder.Services.AddScoped<SellerProfileRepository>();
builder.Services.AddScoped<DatabaseTestRepository>();


// Register MVC services.
builder.Services.AddControllersWithViews();

//register authorization services
builder.Services.AddAuthorization();

//configure cookie authentication.
builder.Services.AddAuthentication(
    CookieAuthenticationDefaults.AuthenticationScheme).AddCookie(options =>
    {
        options.LoginPath = "/Account/Login";
        options.AccessDeniedPath = "/Account/AccessDenied";
        options.Cookie.HttpOnly = true;
        options.Cookie.IsEssential = true;
        options.ExpireTimeSpan = TimeSpan.FromDays(7);
        options.SlidingExpiration = true;
    });


var app = builder.Build();

// Configure the HTTP request pipeline.
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Home/Error");
   
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseRouting();

//authentication must come before authorization.
app.UseAuthentication();
app.UseAuthorization();

app.MapStaticAssets();

app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}")
    .WithStaticAssets();

//temporary route for testing the database connection.
app.MapGet("/database-test", async (DatabaseTestRepository repository) =>
{
    string result = await repository.GetDatabaseTestRecordAsync();
    return Results.Ok(result);
});


app.Run();
