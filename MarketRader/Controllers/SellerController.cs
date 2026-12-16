using MarketRader.Data;
using MarketRader.Models;
using MarketRader.ViewModels;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using System.ComponentModel;
using System.Security.Claims;

namespace MarketRader.Controllers
{
    [Authorize]
    public class SellerController : Controller
    {
        private readonly SellerProfileRepository _sellerProfileRepository;
        public SellerController(SellerProfileRepository sellerProfileRepository)
        {
            _sellerProfileRepository = sellerProfileRepository;
        }
        //display the seller dashboard.
        [Authorize(Roles = "Seller")]
        public IActionResult Index()
        {
            return View();
        }
        //display the seller profile creation form.
        [HttpGet]
        [Authorize(Roles = "Customer")]
        public async Task<IActionResult> CreateProfile()
        {
            int userId = GetSignedInUserId();
            var existingProfile = await _sellerProfileRepository.GetByUserIdAsync(userId);
            if (existingProfile != null)
            {
                return RedirectToAction(nameof(Index));
            }
            return View();
        }
        //save the new seller profile.
        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize(Roles = "Customer")]
        public async Task<IActionResult> CreateProfile(SellerProfileViewModel model)
        {
            if (!ModelState.IsValid)
            {
                return View(model);
            }
            int userId = GetSignedInUserId();
            var existingProfile = await _sellerProfileRepository.GetByUserIdAsync(userId);
            if (existingProfile != null)
            {
                return RedirectToAction(nameof(Index));
            }
            var profile = new SellerProfile
            {
                UserId = userId,
                DisplayName = model.DisplayName.Trim(),
                ContactPhone = string.IsNullOrWhiteSpace(model.ContactPhone) ? null : model.ContactPhone.Trim(),
                Area = string.IsNullOrWhiteSpace(model.Area) ? null : model.Area.Trim()

            };
            try
            {
                await _sellerProfileRepository.CreateAsync(profile);

            }
            catch (SqlException e) when (e.Number == 2601 || e.Number == 2627)
            {
                ModelState.AddModelError(string.Empty, "A seller profile already exists for your account.");
                return View(model);
            }
            //change the current authentication role to seller
            await UpdateUserRoleAsync("Seller");
            TempData["SuccessMessage"] = "Your seller profile was created successfully.";
            return RedirectToAction(nameof(Index));

        }
        //display the existing seller profile.
        [HttpGet]
        [Authorize(Roles = "Seller")]
        public async Task<IActionResult> EditProfile()
        {
            int userId = GetSignedInUserId();
            var profile = await _sellerProfileRepository.GetByUserIdAsync(userId);
            if (profile == null)
            {
                return RedirectToAction(nameof(CreateProfile));
            }
            var model = new SellerProfileViewModel
            {
                DisplayName = profile.DisplayName,
                ContactPhone = profile.ContactPhone,
                Area = profile.Area
            };
            return View(model);
        }
        //save changes to the seller's own profile.
        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize(Roles = "Seller")]
        public async Task<IActionResult> EditProfile(SellerProfileViewModel model)
        {
            if (!ModelState.IsValid)
            {
                return View(model);
            }
            int userId = GetSignedInUserId();
            var profile = await _sellerProfileRepository.GetByUserIdAsync(userId);
            if (profile == null)
            {
                return RedirectToAction(nameof(CreateProfile));
            }
            profile.DisplayName = model.DisplayName.Trim();
            profile.ContactPhone = string.IsNullOrWhiteSpace(model.ContactPhone) ? null : model.ContactPhone.Trim();
            profile.Area = string.IsNullOrWhiteSpace(model.Area) ? null : model.Area.Trim();
            bool updated = await _sellerProfileRepository.UpdateAsync(profile);
            if (!updated)
            {
                return NotFound();
            }

            TempData["SuccessMessage"] = "Your seller profile was updated successfully.";
            return RedirectToAction(nameof(Index));
        }
        //get the ID of the currently signed-in user.
        private int GetSignedInUserId()
        {
            string? userIdValue = User.FindFirstValue(ClaimTypes.NameIdentifier);
            if (!int.TryParse(userIdValue, out int userId))
            {
                throw new InvalidOperationException("The signed-in user's ID coudl not be found.");
            }
            return userId;
        }
        //update the authentication cookie after profile creation.
        private async Task UpdateUserRoleAsync(string newRole)
        {
            var claims = User.Claims.Where(c => c.Type != ClaimTypes.Role)
                .ToList();
            claims.Add(new Claim(ClaimTypes.Role, newRole));
            var identity = new ClaimsIdentity(
                claims, 
                CookieAuthenticationDefaults.AuthenticationScheme);
            var principal = new ClaimsPrincipal(identity);
            await HttpContext.SignInAsync(CookieAuthenticationDefaults.AuthenticationScheme, principal);
        }
    }
}