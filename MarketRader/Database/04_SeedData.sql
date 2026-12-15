USE MarketRaderDB;
GO

/*
    FILE: Database/04_SeedData.sql

    PURPOSE:
    Add repeat-safe demonstration data to the existing MarketRaderDB database.

    IMPORTANT:
    - This script does NOT create, drop, alter, or truncate any tables.
    - It inserts records only when the matching demo record does not exist.
    - All demo accounts use the same temporary password:
          MarketRaderDemo!2026
    - The PasswordHash below is an ASP.NET Core Identity V3-compatible
      password hash for that demo password. Replace demo credentials before
      using the application beyond local development.
    - No cart or order records are inserted.
*/

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @DemoPasswordHash NVARCHAR(500) =
        N'AQAAAAIAAYagAAAAEBBXZIk6P8z/Mflpgh8dWJwr09iC/avB377Gd4CpJSIJj+3sWosWJTMznpTBFPxl+g==';

    /* =========================================================
       1. USERS
       ========================================================= */

    IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Email = N'admin@marketrader.local')
    BEGIN
        INSERT INTO dbo.Users
            (FullName, Email, Phone, PasswordHash, IsAdmin, IsActive)
        VALUES
            (N'Market Rader Administrator', N'admin@marketrader.local',
             N'08030000001', @DemoPasswordHash, 1, 1);
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Email = N'seller.one@marketrader.local')
    BEGIN
        INSERT INTO dbo.Users
            (FullName, Email, Phone, PasswordHash, IsAdmin, IsActive)
        VALUES
            (N'Wadata Sample Seller', N'seller.one@marketrader.local',
             N'08030000002', @DemoPasswordHash, 0, 1);
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Email = N'seller.two@marketrader.local')
    BEGIN
        INSERT INTO dbo.Users
            (FullName, Email, Phone, PasswordHash, IsAdmin, IsActive)
        VALUES
            (N'Modern Market Sample Seller', N'seller.two@marketrader.local',
             N'08030000003', @DemoPasswordHash, 0, 1);
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Email = N'customer@marketrader.local')
    BEGIN
        INSERT INTO dbo.Users
            (FullName, Email, Phone, PasswordHash, IsAdmin, IsActive)
        VALUES
            (N'Sample Customer', N'customer@marketrader.local',
             N'08030000004', @DemoPasswordHash, 0, 1);
    END;

    DECLARE @AdminUserId INT =
        (SELECT UserId FROM dbo.Users WHERE Email = N'admin@marketrader.local');

    DECLARE @SellerOneUserId INT =
        (SELECT UserId FROM dbo.Users WHERE Email = N'seller.one@marketrader.local');

    DECLARE @SellerTwoUserId INT =
        (SELECT UserId FROM dbo.Users WHERE Email = N'seller.two@marketrader.local');

    /* =========================================================
       2. SELLER PROFILES
       ========================================================= */

    IF NOT EXISTS (SELECT 1 FROM dbo.SellerProfiles WHERE UserId = @SellerOneUserId)
    BEGIN
        INSERT INTO dbo.SellerProfiles
            (UserId, DisplayName, ContactPhone, Area)
        VALUES
            (@SellerOneUserId, N'Wadata Grains Seller',
             N'08030000002', N'Wadata, Makurdi');
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.SellerProfiles WHERE UserId = @SellerTwoUserId)
    BEGIN
        INSERT INTO dbo.SellerProfiles
            (UserId, DisplayName, ContactPhone, Area)
        VALUES
            (@SellerTwoUserId, N'Modern Market Foods Seller',
             N'08030000003', N'Modern Market, Makurdi');
    END;

    DECLARE @SellerOneProfileId INT =
        (SELECT SellerProfileId FROM dbo.SellerProfiles WHERE UserId = @SellerOneUserId);

    DECLARE @SellerTwoProfileId INT =
        (SELECT SellerProfileId FROM dbo.SellerProfiles WHERE UserId = @SellerTwoUserId);

    /* =========================================================
       3. PRODUCT CATEGORIES
       ========================================================= */

    IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE Name = N'Grains')
        INSERT INTO dbo.Categories (Name) VALUES (N'Grains');

    IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE Name = N'Legumes')
        INSERT INTO dbo.Categories (Name) VALUES (N'Legumes');

    IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE Name = N'Cooking Ingredients')
        INSERT INTO dbo.Categories (Name) VALUES (N'Cooking Ingredients');

    IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE Name = N'Food Staples')
        INSERT INTO dbo.Categories (Name) VALUES (N'Food Staples');

    DECLARE @GrainsCategoryId INT =
        (SELECT CategoryId FROM dbo.Categories WHERE Name = N'Grains');

    DECLARE @LegumesCategoryId INT =
        (SELECT CategoryId FROM dbo.Categories WHERE Name = N'Legumes');

    DECLARE @IngredientsCategoryId INT =
        (SELECT CategoryId FROM dbo.Categories WHERE Name = N'Cooking Ingredients');

    DECLARE @StaplesCategoryId INT =
        (SELECT CategoryId FROM dbo.Categories WHERE Name = N'Food Staples');

    /* =========================================================
       4. TRADITIONAL MARKETS
       ========================================================= */

    IF NOT EXISTS (SELECT 1 FROM dbo.Markets WHERE Name = N'Wadata Market')
    BEGIN
        INSERT INTO dbo.Markets (Name, Location)
        VALUES (N'Wadata Market', N'Wadata, Makurdi, Benue State');
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.Markets WHERE Name = N'Modern Market')
    BEGIN
        INSERT INTO dbo.Markets (Name, Location)
        VALUES (N'Modern Market', N'Makurdi, Benue State');
    END;

    DECLARE @WadataMarketId INT =
        (SELECT MarketId FROM dbo.Markets WHERE Name = N'Wadata Market');

    DECLARE @ModernMarketId INT =
        (SELECT MarketId FROM dbo.Markets WHERE Name = N'Modern Market');

    /* =========================================================
       5. MARKET STALLS
       ========================================================= */

    IF NOT EXISTS
    (
        SELECT 1 FROM dbo.MarketStalls
        WHERE MarketId = @WadataMarketId AND StallNumber = N'WAD-001'
    )
    BEGIN
        INSERT INTO dbo.MarketStalls
            (SellerProfileId, MarketId, StallNumber, Description)
        VALUES
            (@SellerOneProfileId, @WadataMarketId, N'WAD-001',
             N'Sample grains and food items stall');
    END;

    IF NOT EXISTS
    (
        SELECT 1 FROM dbo.MarketStalls
        WHERE MarketId = @ModernMarketId AND StallNumber = N'MOD-014'
    )
    BEGIN
        INSERT INTO dbo.MarketStalls
            (SellerProfileId, MarketId, StallNumber, Description)
        VALUES
            (@SellerTwoProfileId, @ModernMarketId, N'MOD-014',
             N'Sample food staples stall');
    END;

    DECLARE @WadataStallId INT =
        (SELECT MarketStallId FROM dbo.MarketStalls
         WHERE MarketId = @WadataMarketId AND StallNumber = N'WAD-001');

    DECLARE @ModernStallId INT =
        (SELECT MarketStallId FROM dbo.MarketStalls
         WHERE MarketId = @ModernMarketId AND StallNumber = N'MOD-014');

    /* =========================================================
       6. TRADITIONAL MARKET PRICE LISTINGS
       These are view-only comparison records.
       ========================================================= */

    IF NOT EXISTS
    (
        SELECT 1 FROM dbo.MarketListings
        WHERE MarketStallId = @WadataStallId
          AND CategoryId = @GrainsCategoryId
          AND ProductName = N'Local Rice'
    )
    BEGIN
        INSERT INTO dbo.MarketListings
            (MarketStallId, CategoryId, ProductName, Price, Unit)
        VALUES
            (@WadataStallId, @GrainsCategoryId, N'Local Rice', 85000.00, N'50kg bag');
    END;

    IF NOT EXISTS
    (
        SELECT 1 FROM dbo.MarketListings
        WHERE MarketStallId = @WadataStallId
          AND CategoryId = @LegumesCategoryId
          AND ProductName = N'Brown Beans'
    )
    BEGIN
        INSERT INTO dbo.MarketListings
            (MarketStallId, CategoryId, ProductName, Price, Unit)
        VALUES
            (@WadataStallId, @LegumesCategoryId, N'Brown Beans', 72000.00, N'50kg bag');
    END;

    IF NOT EXISTS
    (
        SELECT 1 FROM dbo.MarketListings
        WHERE MarketStallId = @ModernStallId
          AND CategoryId = @GrainsCategoryId
          AND ProductName = N'Local Rice'
    )
    BEGIN
        INSERT INTO dbo.MarketListings
            (MarketStallId, CategoryId, ProductName, Price, Unit)
        VALUES
            (@ModernStallId, @GrainsCategoryId, N'Local Rice', 87000.00, N'50kg bag');
    END;

    IF NOT EXISTS
    (
        SELECT 1 FROM dbo.MarketListings
        WHERE MarketStallId = @ModernStallId
          AND CategoryId = @StaplesCategoryId
          AND ProductName = N'Garri'
    )
    BEGIN
        INSERT INTO dbo.MarketListings
            (MarketStallId, CategoryId, ProductName, Price, Unit)
        VALUES
            (@ModernStallId, @StaplesCategoryId, N'Garri', 45000.00, N'50kg bag');
    END;

    /* =========================================================
       7. REGISTERED SHOPS
       These sample shops are marked Approved for demonstration.
       ========================================================= */

    IF NOT EXISTS
    (
        SELECT 1 FROM dbo.Shops
        WHERE SellerProfileId = @SellerOneProfileId
          AND ShopName = N'Wadata Grains Store'
    )
    BEGIN
        INSERT INTO dbo.Shops
            (SellerProfileId, ShopName, Address, Phone, Description,
             ApprovalStatus, ApprovedByUserId, ApprovedAt, IsActive)
        VALUES
            (@SellerOneProfileId, N'Wadata Grains Store',
             N'Wadata, Makurdi, Benue State', N'08030000002',
             N'Demonstration shop for grains and legumes',
             N'Approved', @AdminUserId, SYSUTCDATETIME(), 1);
    END;

    IF NOT EXISTS
    (
        SELECT 1 FROM dbo.Shops
        WHERE SellerProfileId = @SellerTwoProfileId
          AND ShopName = N'Modern Food Supplies'
    )
    BEGIN
        INSERT INTO dbo.Shops
            (SellerProfileId, ShopName, Address, Phone, Description,
             ApprovalStatus, ApprovedByUserId, ApprovedAt, IsActive)
        VALUES
            (@SellerTwoProfileId, N'Modern Food Supplies',
             N'Modern Market, Makurdi, Benue State', N'08030000003',
             N'Demonstration shop for food staples and cooking ingredients',
             N'Approved', @AdminUserId, SYSUTCDATETIME(), 1);
    END;

    DECLARE @WadataShopId INT =
        (SELECT ShopId FROM dbo.Shops
         WHERE SellerProfileId = @SellerOneProfileId
           AND ShopName = N'Wadata Grains Store');

    DECLARE @ModernShopId INT =
        (SELECT ShopId FROM dbo.Shops
         WHERE SellerProfileId = @SellerTwoProfileId
           AND ShopName = N'Modern Food Supplies');

    /* =========================================================
       8. ONLINE SHOP PRODUCTS
       ========================================================= */

    IF NOT EXISTS
    (
        SELECT 1 FROM dbo.ShopProducts
        WHERE ShopId = @WadataShopId AND ProductName = N'Premium Local Rice'
    )
    BEGIN
        INSERT INTO dbo.ShopProducts
            (ShopId, CategoryId, ProductName, Description, Price, StockQuantity)
        VALUES
            (@WadataShopId, @GrainsCategoryId, N'Premium Local Rice',
             N'Demonstration product listing', 90000.00, 20);
    END;

    IF NOT EXISTS
    (
        SELECT 1 FROM dbo.ShopProducts
        WHERE ShopId = @WadataShopId AND ProductName = N'Brown Beans'
    )
    BEGIN
        INSERT INTO dbo.ShopProducts
            (ShopId, CategoryId, ProductName, Description, Price, StockQuantity)
        VALUES
            (@WadataShopId, @LegumesCategoryId, N'Brown Beans',
             N'Demonstration product listing', 75000.00, 15);
    END;

    IF NOT EXISTS
    (
        SELECT 1 FROM dbo.ShopProducts
        WHERE ShopId = @ModernShopId AND ProductName = N'Cooking Oil'
    )
    BEGIN
        INSERT INTO dbo.ShopProducts
            (ShopId, CategoryId, ProductName, Description, Price, StockQuantity)
        VALUES
            (@ModernShopId, @IngredientsCategoryId, N'Cooking Oil',
             N'Demonstration product listing', 6500.00, 40);
    END;

    IF NOT EXISTS
    (
        SELECT 1 FROM dbo.ShopProducts
        WHERE ShopId = @ModernShopId AND ProductName = N'Garri'
    )
    BEGIN
        INSERT INTO dbo.ShopProducts
            (ShopId, CategoryId, ProductName, Description, Price, StockQuantity)
        VALUES
            (@ModernShopId, @StaplesCategoryId, N'Garri',
             N'Demonstration product listing', 48000.00, 25);
    END;

    COMMIT TRANSACTION;

    PRINT 'Market Rader demonstration seed data inserted or already present.';
    PRINT 'No tables were created, dropped, altered, or truncated.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO

/* =============================================================
   OPTIONAL VERIFICATION QUERIES
   Run these separately after the seed script if i want to
   inspect the inserted demonstration records.
   =============================================================

SELECT UserId, FullName, Email, IsAdmin, IsActive
FROM dbo.Users
WHERE Email LIKE N'%@marketrader.local'
ORDER BY UserId;

SELECT CategoryId, Name, IsActive
FROM dbo.Categories
ORDER BY Name;

SELECT MarketId, Name, Location, IsActive
FROM dbo.Markets
ORDER BY Name;

SELECT
    m.Name AS MarketName,
    ms.StallNumber,
    sp.DisplayName AS SellerName,
    ml.ProductName,
    ml.Price,
    ml.Unit
FROM dbo.MarketListings AS ml
INNER JOIN dbo.MarketStalls AS ms
    ON ml.MarketStallId = ms.MarketStallId
INNER JOIN dbo.Markets AS m
    ON ms.MarketId = m.MarketId
INNER JOIN dbo.SellerProfiles AS sp
    ON ms.SellerProfileId = sp.SellerProfileId
ORDER BY m.Name, ms.StallNumber, ml.ProductName;

SELECT
    s.ShopName,
    p.ProductName,
    c.Name AS CategoryName,
    p.Price,
    p.StockQuantity,
    s.ApprovalStatus
FROM dbo.ShopProducts AS p
INNER JOIN dbo.Shops AS s
    ON p.ShopId = s.ShopId
INNER JOIN dbo.Categories AS c
    ON p.CategoryId = c.CategoryId
ORDER BY s.ShopName, p.ProductName;
*/
