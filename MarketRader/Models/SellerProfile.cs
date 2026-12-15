namespace MarketRader.Models
{
    public class SellerProfile
    {
        public int SellerProfileId { get; set; }
        public int UserId { get; set; }

        public string DisplayName { get; set; } = string.Empty;

        public string? ContactPhone { get; set; }
        public string? Area { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}