USE MarketRaderDB;
GO

/*
    FILE: Database/05_TestQueries.sql

    PURPOSE:
    Day 4, Task 56-57:
    Test valid seeded data and confirm that invalid prices, quantities,
    stock values, duplicate emails and duplicate market/stall combinations
    are rejected by the database.

    SAFETY:
    - These tests use the existing demonstration records.
    - Every attempted INSERT is rolled back.
    - No existing demonstration record is intentionally changed or deleted.
    - Do not enable XACT_ABORT for this test script; each test handles its
      expected constraint error separately.
*/

SET NOCOUNT ON;
SET XACT_ABORT OFF;

DECLARE @AdminUserId INT;
DECLARE @CustomerUserId INT;
DECLARE @QuantityTestUserId INT;
DECLARE @SellerProfileId INT;
DECLARE @WadataMarketId INT;
DECLARE @WadataStallId INT;
DECLARE @GrainsCategoryId INT;
DECLARE @WadataShopId INT;
DECLARE @WadataProductId INT;
DECLARE @CartId INT;
DECLARE @TestOrderId INT;
DECLARE @TestShopOrderId INT;

SELECT @AdminUserId = UserId
FROM dbo.Users
WHERE Email = N'admin@marketrader.local';

SELECT @CustomerUserId = UserId
FROM dbo.Users
WHERE Email = N'customer@marketrader.local';

SELECT @SellerProfileId = SellerProfileId
FROM dbo.SellerProfiles
WHERE UserId =
(
    SELECT UserId
    FROM dbo.Users
    WHERE Email = N'seller.one@marketrader.local'
);

SELECT @WadataMarketId = MarketId
FROM dbo.Markets
WHERE Name = N'Wadata Market';

SELECT @WadataStallId = MarketStallId
FROM dbo.MarketStalls
WHERE MarketId = @WadataMarketId
  AND StallNumber = N'WAD-001';

SELECT @GrainsCategoryId = CategoryId
FROM dbo.Categories
WHERE Name = N'Grains';

SELECT @WadataShopId = ShopId
FROM dbo.Shops
WHERE SellerProfileId = @SellerProfileId
  AND ShopName = N'Wadata Grains Store';

SELECT @WadataProductId = ShopProductId
FROM dbo.ShopProducts
WHERE ShopId = @WadataShopId
  AND ProductName = N'Premium Local Rice';

-- Stop before testing if the required demonstration records are missing.
IF @AdminUserId IS NULL
   OR @CustomerUserId IS NULL
   OR @SellerProfileId IS NULL
   OR @WadataMarketId IS NULL
   OR @WadataStallId IS NULL
   OR @GrainsCategoryId IS NULL
   OR @WadataShopId IS NULL
   OR @WadataProductId IS NULL
BEGIN
    ;THROW 51000,
        'Required demonstration records are missing. Verify 04_SeedData.sql before running these tests.',
        1;
END;

PRINT 'PRE-CHECK PASSED: Required demonstration records were found.';
PRINT '============================================================';
PRINT 'VALID DATA CHECKS';
PRINT '============================================================';

-- VALID CHECK 1: Seeded market listings must have positive prices.
IF EXISTS
(
    SELECT 1
    FROM dbo.MarketListings
    WHERE Price <= 0
)
    PRINT 'FAIL: A market listing has a zero or negative price.';
ELSE
    PRINT 'PASS: Existing market listing prices are positive.';

-- VALID CHECK 2: Seeded shop products must have positive prices
-- and non-negative stock.
IF EXISTS
(
    SELECT 1
    FROM dbo.ShopProducts
    WHERE Price <= 0 OR StockQuantity < 0
)
    PRINT 'FAIL: A shop product has an invalid price or stock value.';
ELSE
    PRINT 'PASS: Existing shop product prices are positive and stock is non-negative.';

-- VALID CHECK 3: Existing cart/order item quantities, if any, must be positive.
IF EXISTS (SELECT 1 FROM dbo.CartItems WHERE Quantity <= 0)
   OR EXISTS (SELECT 1 FROM dbo.ShopOrderItems WHERE Quantity <= 0)
    PRINT 'FAIL: An existing cart/order item has a non-positive quantity.';
ELSE
    PRINT 'PASS: Existing cart/order item quantities are positive (or no such rows exist yet).';

PRINT '============================================================';
PRINT 'INVALID DATA REJECTION TESTS';
PRINT '============================================================';

-- TEST 1: Duplicate email must be rejected by UQ_Users_Email.
BEGIN TRANSACTION;
BEGIN TRY
    INSERT INTO dbo.Users
        (FullName, Email, Phone, PasswordHash, IsAdmin, IsActive)
    VALUES
        (N'Duplicate Email Test', N'admin@marketrader.local',
         N'08039990001', N'TestHashNotForLogin', 0, 1);

    ROLLBACK TRANSACTION;
    PRINT 'FAIL: Duplicate email was accepted.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    PRINT 'PASS: Duplicate email was rejected.';
    PRINT CONCAT('       SQL Server: ', ERROR_MESSAGE());
END CATCH;

-- TEST 2: Duplicate market/stall combination must be rejected
-- by UQ_MarketStalls_Market_Stall.
BEGIN TRANSACTION;
BEGIN TRY
    INSERT INTO dbo.MarketStalls
        (SellerProfileId, MarketId, StallNumber, Description)
    VALUES
        (@SellerProfileId, @WadataMarketId, N'WAD-001',
         N'Temporary duplicate-stall test');

    ROLLBACK TRANSACTION;
    PRINT 'FAIL: Duplicate market/stall combination was accepted.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    PRINT 'PASS: Duplicate market/stall combination was rejected.';
    PRINT CONCAT('       SQL Server: ', ERROR_MESSAGE());
END CATCH;

-- TEST 3: A zero market-listing price must be rejected
-- by CK_MarketListings_Price.
BEGIN TRANSACTION;
BEGIN TRY
    INSERT INTO dbo.MarketListings
        (MarketStallId, CategoryId, ProductName, Price, Unit)
    VALUES
        (@WadataStallId, @GrainsCategoryId,
         N'Temporary Zero Price Test', 0, N'1 bag');

    ROLLBACK TRANSACTION;
    PRINT 'FAIL: Zero market-listing price was accepted.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    PRINT 'PASS: Zero market-listing price was rejected.';
    PRINT CONCAT('       SQL Server: ', ERROR_MESSAGE());
END CATCH;

-- TEST 4: A zero shop-product price must be rejected
-- by CK_ShopProducts_Price.
BEGIN TRANSACTION;
BEGIN TRY
    INSERT INTO dbo.ShopProducts
        (ShopId, CategoryId, ProductName, Description, Price, StockQuantity)
    VALUES
        (@WadataShopId, @GrainsCategoryId,
         N'Temporary Zero Price Test', N'Test only', 0, 5);

    ROLLBACK TRANSACTION;
    PRINT 'FAIL: Zero shop-product price was accepted.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    PRINT 'PASS: Zero shop-product price was rejected.';
    PRINT CONCAT('       SQL Server: ', ERROR_MESSAGE());
END CATCH;

-- TEST 5: Negative stock must be rejected
-- by CK_ShopProducts_Stock.
BEGIN TRANSACTION;
BEGIN TRY
    INSERT INTO dbo.ShopProducts
        (ShopId, CategoryId, ProductName, Description, Price, StockQuantity)
    VALUES
        (@WadataShopId, @GrainsCategoryId,
         N'Temporary Negative Stock Test', N'Test only', 100.00, -1);

    ROLLBACK TRANSACTION;
    PRINT 'FAIL: Negative stock was accepted.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    PRINT 'PASS: Negative stock was rejected.';
    PRINT CONCAT('       SQL Server: ', ERROR_MESSAGE());
END CATCH;

-- TEST 6: A zero cart-item quantity must be rejected
-- by CK_CartItems_Quantity. A temporary user/cart avoids any
-- conflict with an existing demonstration cart.
BEGIN TRANSACTION;
BEGIN TRY
    INSERT INTO dbo.Users
        (FullName, Email, Phone, PasswordHash, IsAdmin, IsActive)
    VALUES
        (N'Temporary Quantity Test User', N'quantity-test@marketrader.local',
         N'08039990006', N'TestHashNotForLogin', 0, 1);

    SET @QuantityTestUserId = CONVERT(INT, SCOPE_IDENTITY());

    INSERT INTO dbo.Carts (UserId)
    VALUES (@QuantityTestUserId);

    SET @CartId = CONVERT(INT, SCOPE_IDENTITY());

    INSERT INTO dbo.CartItems (CartId, ShopProductId, Quantity)
    VALUES (@CartId, @WadataProductId, 0);

    ROLLBACK TRANSACTION;
    PRINT 'FAIL: Zero cart-item quantity was accepted.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    PRINT 'PASS: Zero cart-item quantity was rejected.';
    PRINT CONCAT('       SQL Server: ', ERROR_MESSAGE());
END CATCH;

-- TEST 7: A zero shop-order-item quantity must be rejected
-- by CK_ShopOrderItems_Quantity.
-- The temporary test user, parent order and shop order are rolled back too.
BEGIN TRANSACTION;
BEGIN TRY
    INSERT INTO dbo.Users
        (FullName, Email, Phone, PasswordHash, IsAdmin, IsActive)
    VALUES
        (N'Temporary Order Quantity Test User', N'order-quantity-test@marketrader.local',
         N'08039990007', N'TestHashNotForLogin', 0, 1);

    SET @QuantityTestUserId = CONVERT(INT, SCOPE_IDENTITY());

    INSERT INTO dbo.Orders
        (CustomerUserId, ContactPhone, DeliveryNote, TotalAmount)
    VALUES
        (@QuantityTestUserId, N'08039990007',
         N'Temporary quantity validation test', 100.00);

    SET @TestOrderId = CONVERT(INT, SCOPE_IDENTITY());

    INSERT INTO dbo.ShopOrders
        (OrderId, ShopId, Subtotal)
    VALUES
        (@TestOrderId, @WadataShopId, 100.00);

    SET @TestShopOrderId = CONVERT(INT, SCOPE_IDENTITY());

    INSERT INTO dbo.ShopOrderItems
        (ShopOrderId, ShopId, ShopProductId, ProductName, UnitPrice, Quantity)
    VALUES
        (@TestShopOrderId, @WadataShopId, @WadataProductId,
         N'Premium Local Rice', 100.00, 0);

    ROLLBACK TRANSACTION;
    PRINT 'FAIL: Zero shop-order-item quantity was accepted.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    PRINT 'PASS: Zero shop-order-item quantity was rejected.';
    PRINT CONCAT('       SQL Server: ', ERROR_MESSAGE());
END CATCH;

PRINT '============================================================';
PRINT 'TEST SCRIPT FINISHED';
PRINT 'Review every PASS/FAIL line above.';
PRINT 'Any FAIL result means that the corresponding rule needs investigation.';
PRINT 'All test INSERT attempts are rolled back; no test rows should remain.';
PRINT '============================================================';
GO

/*
    OPTIONAL FINAL CHECK:
    Run these SELECT statements separately if you want to inspect the
    demonstration data after the tests.

    SELECT UserId, FullName, Email
    FROM dbo.Users
    WHERE Email LIKE N'%@marketrader.local';

    SELECT MarketId, Name, Location
    FROM dbo.Markets;

    SELECT ShopName, ApprovalStatus
    FROM dbo.Shops
    WHERE ShopName IN (N'Wadata Grains Store', N'Modern Food Supplies');

    SELECT ProductName, Price, StockQuantity
    FROM dbo.ShopProducts
    WHERE ShopId IN
    (
        SELECT ShopId
        FROM dbo.Shops
        WHERE ShopName IN (N'Wadata Grains Store', N'Modern Food Supplies')
    );
*/
