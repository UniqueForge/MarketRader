namespace MarketRader.Models
{
    public class ShopOrderItem
    {
        public int ShopOrderItemId { get; set; }
        public int ShopOrderId { get; set; }
        public int ShopId { get; set; }
        public int ShopProductId { get; set; }
        public string ProductName { get; set; } = string.Empty;
        public decimal UnitPrice { get; set; }
        public int Quantity { get; set; }
        public decimal LineTotal { get; set; }
    }
}
