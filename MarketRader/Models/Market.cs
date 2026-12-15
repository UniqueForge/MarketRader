namespace MarketRader.Models
{
    public class Market
    {
        public int MarketId { get; set; }
        public string Name { get; set; } = string.Empty;
        public string? Location { get; set; }
        public bool IsActive { get; set; }
    }
}