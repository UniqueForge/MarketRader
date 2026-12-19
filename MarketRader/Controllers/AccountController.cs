using MarketRader.Data;
using MarketRader.Models;
using MarketRader.ViewModels;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using System.Data;
using System.Numerics;
using System.Security.Claims;

namespace MarketRader.Controllers
{
    public class AccountController : Controller
    {
        private readonly SqlConnectionFactory _connectionFactory;
        private readonly PasswordHasher<User> _passwordHasher;

        public AccountController(SqlConnectionFactory connectionFactory)
        {
            _connectionFactory = connectionFactory;
            _passwordHasher = new PasswordHasher<User>();
        }

        //display the password page
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Register(RegisterViewModel model)
        {
            if (!ModelState.IsValid)
            {
                return View(model);
            }
            if (model.FullName.Trim().Length > 100
                || model.Email.Trim().Length > 256
                || model.Phone.Trim().Length > 20)
            {
                ModelState.AddModelError("", "One or more fields exceed the allowed length.");
                return View(model);
            }
            string email = model.Email.Trim().ToLowerInvariant();
            await using SqlConnection connection = _connectionFactory.CreateConnection();
            await connection.OpenAsync();

            //check whether the email address already exists.
            string checkQuery = "SELECT COUNT(1) FROM dbo.Users WHERE Email = @Email";

            await using (SqlCommand checkCommand = new SqlCommand(checkQuery, connection))
            {
                checkCommand.Parameters.Add("@Email", SqlDbType.NVarChar, 256).Value = email;

                int existingUser = Convert.ToInt32(await checkCommand.ExecuteScalarAsync());

                if (existingUser > 0)
                {
                    ModelState.AddModelError("Email", "This email address is already registered.");
                    return View(model);

                }
            }
            //Prepare the new user.
            User user = new User
            {
                FullName = model.FullName.Trim(),
                Email = email,
                Phone = model.Phone.Trim(),
                IsAdmin = false,
                IsActive = true,
                CreatedAt = DateTime.UtcNow
            };

            //Hash the password before saving it.
            user.PasswordHash = _passwordHasher.HashPassword(user, model.Password);

            //Save the new user in the database.
            string insertQuery = @"
INSERT INTO dbo.Users
(
FullName, Email, Phone, PasswordHash, IsAdmin, IsActive, CreatedAt)
VALUES
(
@FullName, @Email, @Phone, @PasswordHash, @IsAdmin, @IsActive, @CreatedAt);";

            try
            {
                await using SqlCommand insertCommand = new SqlCommand(insertQuery, connection);
                insertCommand.Parameters.Add("@FullName", SqlDbType.NVarChar, 100).Value = user.FullName;

                insertCommand.Parameters.Add("@Email", SqlDbType.NVarChar, 256).Value = user.Email;

                insertCommand.Parameters.Add("@Phone", SqlDbType.NVarChar, 20).Value = user.Phone;

                insertCommand.Parameters.Add("@PasswordHash", SqlDbType.NVarChar, 500).Value = user.PasswordHash;

                insertCommand.Parameters.Add("@IsAdmin", SqlDbType.Bit).Value = user.IsAdmin;
                insertCommand.Parameters.Add("@IsActive", SqlDbType.Bit).Value = user.IsActive;

                insertCommand.Parameters.Add("@CreatedAt", SqlDbType.DateTime2).Value = user.CreatedAt;

                await insertCommand.ExecuteNonQueryAsync();
                
            }
            catch (SqlException e) when (e.Number == 2601 || e.Number == 2627)
            {
                ModelState.AddModelError("Email", "This email address is already registered.");

                return View(model);
            }

            TempData["SuccessMessage"] = "Registration successful. You can now log in.";
            return RedirectToAction("Login");

        }

        //display the registration page
        [HttpGet]
        public IActionResult Register()
        {
            return View();
        }

        //Display the login page.
        [HttpGet]
        public IActionResult Login(string? returnUrl = null)
        {
            ViewBag.ReturnUrl = returnUrl;
            return View();
        }
        //process user login.
        [HttpPost]
        [ValidateAntiForgeryToken]
        
        public async Task<IActionResult> Login(ViewModels.LoginViewModel model, string? returnUrl = null)
        {
            if (!ModelState.IsValid)
            {
                ViewBag.ReturnUrl = returnUrl;
                return View(model);
            }

            string email = model.Email.Trim().ToLowerInvariant();

            await using SqlConnection connection = _connectionFactory.CreateConnection();

            await connection.OpenAsync();
            string query = @"SELECT UserId, FullName, Email, Phone, PasswordHash, IsAdmin, IsActive, CreatedAt FROM dbo.Users WHERE Email = @Email";

            User? user = null;
            await using (SqlCommand command = new SqlCommand(query, connection))
            {
                command.Parameters.Add("@Email", SqlDbType.NVarChar, 256).Value = email;

                await using SqlDataReader reader = await command.ExecuteReaderAsync();
                if (await reader.ReadAsync())
                {
                    user = new User
                    {
                        UserId = reader.GetInt32(0),
                        FullName = reader.GetString(1),
                        Email = reader.GetString(2),
                        Phone = reader.IsDBNull(3) ? null : reader.GetString(3),
                        PasswordHash = reader.GetString(4),
                        IsAdmin = reader.GetBoolean(5),
                        IsActive = reader.GetBoolean(6),
                        CreatedAt = reader.GetDateTime(7)
                    };
                }
            }

            //reject missing accounts and inactive accounts.
            if (user == null || !user.IsActive)
            {
                ModelState.AddModelError("", "Invalid email address or password.");

                ViewBag.ReturnUrl = returnUrl;
                return View(model);
            }

            //compare the submitted password with the stored hash.
            PasswordVerificationResult verificationResult = _passwordHasher.VerifyHashedPassword(user, user.PasswordHash, model.Password);
            if (verificationResult == PasswordVerificationResult.Failed)
            {
                ModelState.AddModelError("", "Invalid email address or password.");

                ViewBag.ReturnUrl = returnUrl;
                return View(model);
            }

            //Determine the user's approved role.
            string userRole;
            if (user.IsAdmin)
            {
                userRole = "Administrator";
            }
            else
            {
                //check whether the user has a seller profile.
                string sellerQuery = @"
SELECT COUNT(1)
FROM dbo.SellerProfiles
WHERE UserId = @UserId;";

                await using SqlCommand sellerCommand = new SqlCommand(sellerQuery, connection);

                sellerCommand.Parameters.Add("@UserId", SqlDbType.Int).Value = user.UserId;

                int sellerProfileCount = Convert.ToInt32(await sellerCommand.ExecuteScalarAsync());
                userRole = sellerProfileCount > 0 ? "Seller" : "Customer";
            }


                //create the user's identity claims.
                var claims = new List<Claim>
            {
                new Claim(ClaimTypes.NameIdentifier, user.UserId.ToString()),
                new Claim (ClaimTypes.Name, user.FullName),

                new Claim(ClaimTypes.Email, user.Email),
                new Claim(ClaimTypes.Role, userRole)
            };



            var identity = new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme);
            var principal = new ClaimsPrincipal(identity);
            //sign the user into the application.
            await HttpContext.SignInAsync(
                CookieAuthenticationDefaults.AuthenticationScheme, principal);

            if (!string.IsNullOrEmpty(returnUrl) && Url.IsLocalUrl(returnUrl))
            {
                return Redirect(returnUrl);
            }
            if (userRole == "Administrator")
            {
                return RedirectToAction("Index", "Admin");
            }
            if (userRole == "Seller")
            {
                return RedirectToAction("Index", "Customer");
            }

            return RedirectToAction("Index", "Customer");
        }

        //sign the user out.
        [Authorize]
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Logout()
        {
            await HttpContext.SignOutAsync(
                CookieAuthenticationDefaults.AuthenticationScheme);
            return RedirectToAction("Login");

        }

    }
}


