namespace MarketRader.Models
{
    public class Order
    {
        public int OrderId { get; set; }
        public int CustomerUserId { get; set; }
        public string CustomerPhone { get; set; } = string.Empty;
        public string? DeliveryNote { get; set; }
        public decimal TotalAmount { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}
