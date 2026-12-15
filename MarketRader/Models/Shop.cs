namespace MarketRader.Models
{
    public class Shop
    {
        public int ShopId { get; set; }
        public int SellerProfileId { get; set; }
        public string ShopName { get; set; } = string.Empty;
        public string Address { get; set; } = string.Empty;
        public string? Phone { get; set; }
        public string? Description { get; set; }
        public string ApprovalStatus { get; set; } = "Pending";
        public int? ApprovedByUserId { get; set; }
        public DateTime? ApprovedAt { get; set; }
        public bool IsActive { get; set; }
        public DateTime CreatedAt { get; set; }

    }
}
