USE MarketRaderDB;
GO

/* =============================================
   APPROVED PERFORMANCE INDEXES
   ============================================= */

-- Traditional market listings

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_MarketListings_ProductName'
      AND object_id = OBJECT_ID('dbo.MarketListings')
)
CREATE INDEX IX_MarketListings_ProductName
ON dbo.MarketListings(ProductName);
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_MarketListings_Category'
      AND object_id = OBJECT_ID('dbo.MarketListings')
)
CREATE INDEX IX_MarketListings_Category
ON dbo.MarketListings(CategoryId);
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_MarketListings_Stall'
      AND object_id = OBJECT_ID('dbo.MarketListings')
)
CREATE INDEX IX_MarketListings_Stall
ON dbo.MarketListings(MarketStallId);
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_MarketStalls_Seller'
      AND object_id = OBJECT_ID('dbo.MarketStalls')
)
CREATE INDEX IX_MarketStalls_Seller
ON dbo.MarketStalls(SellerProfileId);
GO


-- Registered shops

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Shops_Seller'
      AND object_id = OBJECT_ID('dbo.Shops')
)
CREATE INDEX IX_Shops_Seller
ON dbo.Shops(SellerProfileId);
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Shops_Approval'
      AND object_id = OBJECT_ID('dbo.Shops')
)
CREATE INDEX IX_Shops_Approval
ON dbo.Shops(ApprovalStatus);
GO


-- Shop products

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_ShopProducts_Shop'
      AND object_id = OBJECT_ID('dbo.ShopProducts')
)
CREATE INDEX IX_ShopProducts_Shop
ON dbo.ShopProducts(ShopId, IsActive);
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_ShopProducts_Category'
      AND object_id = OBJECT_ID('dbo.ShopProducts')
)
CREATE INDEX IX_ShopProducts_Category
ON dbo.ShopProducts(CategoryId);
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_ShopProducts_Name'
      AND object_id = OBJECT_ID('dbo.ShopProducts')
)
CREATE INDEX IX_ShopProducts_Name
ON dbo.ShopProducts(ProductName);
GO


-- Shopping cart

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_CartItems_Product'
      AND object_id = OBJECT_ID('dbo.CartItems')
)
CREATE INDEX IX_CartItems_Product
ON dbo.CartItems(ShopProductId);
GO


-- Orders

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Orders_Customer'
      AND object_id = OBJECT_ID('dbo.Orders')
)
CREATE INDEX IX_Orders_Customer
ON dbo.Orders(CustomerUserId);
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_ShopOrders_Shop'
      AND object_id = OBJECT_ID('dbo.ShopOrders')
)
CREATE INDEX IX_ShopOrders_Shop
ON dbo.ShopOrders(ShopId, Status);
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_ShopOrderItems_Product'
      AND object_id = OBJECT_ID('dbo.ShopOrderItems')
)
CREATE INDEX IX_ShopOrderItems_Product
ON dbo.ShopOrderItems(ShopProductId);
GO