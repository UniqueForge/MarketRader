namespace MarketRader.Models
{
    public class MarketStall
    {
        public int MarketStallId { get; set; }
        public int SellerProfileId { get; set; }
        public int MarketId { get; set; }
        public string StallNumber { get; set; } = string.Empty;
        public string? Description { get; set; }

        public bool IsActive { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}