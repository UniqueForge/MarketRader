namespace MarketRader.Models
{
    public class ShopOrder
    {
        public int ShopOrderId { get; set; }
        public int OrderId { get; set; }
        public int ShopId { get; set; }
        public string Status { get; set; } = "Pending";
        public decimal Subtotal { get; set; }
        public bool StockRestored { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime UpdatedAt { get; set; }
        public DateTime? CancelledAt { get; set; }
    }
}
