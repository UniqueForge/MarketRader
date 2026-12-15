using System.ComponentModel.DataAnnotations;

namespace MarketRader.ViewModels
{
    public class SellerProfileViewModel
    {
        [Required(ErrorMessage = "Please enter your display name.")]
        public string DisplayName { get; set; } = string.Empty;
        public string? ContactPhone { get; set; }
        public string? Area { get; set; }
    }
}
