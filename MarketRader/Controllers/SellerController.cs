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
            int userId = GetSignInUserId();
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
                await _sellerProfileRepository.CreatedAsync(profile);

            }
            catch (SqlException e) when (e.Number == 2601 || e.Number ==2627)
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
        public async Task<IActionResult>EditProfile()
        {
            int userId = GetSignedInUserId();
            var profile = await _sellerProfileRepository.GetByUserIdAsync(userId);
            if (profile ==)
        }
    }
}
