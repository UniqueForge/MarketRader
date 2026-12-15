USE MarketRaderDB;
GO

/* =============================================
   SECTION 1: ACCOUNTS AND SHARED TABLES
   ============================================= */

DROP TABLE IF EXISTS dbo.SellerProfiles;
GO

DROP TABLE IF EXISTS dbo.Users;
GO

DROP TABLE IF EXISTS dbo.Categories;
GO


-- STEP 2: Create Users.

CREATE TABLE dbo.Users (
    UserId INT IDENTITY(1,1) NOT NULL,
    FullName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(256) NOT NULL,
    Phone NVARCHAR(20) NULL,
    PasswordHash NVARCHAR(500) NOT NULL,
    IsAdmin BIT NOT NULL
        CONSTRAINT DF_Users_IsAdmin DEFAULT (0),
    IsActive BIT NOT NULL
        CONSTRAINT DF_Users_IsActive DEFAULT (1),
    CreatedAt DATETIME2 NOT NULL
        CONSTRAINT DF_Users_CreatedAt DEFAULT (SYSUTCDATETIME()),

    CONSTRAINT PK_Users PRIMARY KEY (UserId),
    CONSTRAINT UQ_Users_Email UNIQUE (Email)
);
GO


-- STEP 3: Create SellerProfiles.

CREATE TABLE dbo.SellerProfiles (
    SellerProfileId INT IDENTITY(1,1) NOT NULL,
    UserId INT NOT NULL,
    DisplayName NVARCHAR(100) NOT NULL,
    ContactPhone NVARCHAR(20) NULL,
    Area NVARCHAR(150) NULL,
    CreatedAt DATETIME2 NOT NULL
        CONSTRAINT DF_SellerProfiles_CreatedAt DEFAULT (SYSUTCDATETIME()),

    CONSTRAINT PK_SellerProfiles PRIMARY KEY (SellerProfileId),
    CONSTRAINT UQ_SellerProfiles_UserId UNIQUE (UserId),
    CONSTRAINT FK_SellerProfiles_Users
        FOREIGN KEY (UserId) REFERENCES dbo.Users(UserId)
);
GO


-- STEP 4: Create Categories.

CREATE TABLE dbo.Categories (
    CategoryId INT IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(100) NOT NULL,
    IsActive BIT NOT NULL
        CONSTRAINT DF_Categories_IsActive DEFAULT (1),

    CONSTRAINT PK_Categories PRIMARY KEY (CategoryId),
    CONSTRAINT UQ_Categories_Name UNIQUE (Name)
);
GO

USE MarketRaderDB;
GO

/* =============================================
   SECTION 2: TRADITIONAL MARKETS
   View-only price comparison
   ============================================= */

-- TABLE 4: Markets

CREATE TABLE dbo.Markets (
    MarketId INT IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(150) NOT NULL,
    Location NVARCHAR(250) NULL,
    IsActive BIT NOT NULL
        CONSTRAINT DF_Markets_IsActive DEFAULT (1),

    CONSTRAINT PK_Markets PRIMARY KEY (MarketId),
    CONSTRAINT UQ_Markets_Name UNIQUE (Name)
);
GO


-- TABLE 5: MarketStalls

CREATE TABLE dbo.MarketStalls (
    MarketStallId INT IDENTITY(1,1) NOT NULL,
    SellerProfileId INT NOT NULL,
    MarketId INT NOT NULL,
    StallNumber NVARCHAR(50) NOT NULL,
    Description NVARCHAR(300) NULL,
    IsActive BIT NOT NULL
        CONSTRAINT DF_MarketStalls_IsActive DEFAULT (1),
    CreatedAt DATETIME2 NOT NULL
        CONSTRAINT DF_MarketStalls_CreatedAt
        DEFAULT (SYSUTCDATETIME()),

    CONSTRAINT PK_MarketStalls
        PRIMARY KEY (MarketStallId),

    CONSTRAINT UQ_MarketStalls_Market_Stall
        UNIQUE (MarketId, StallNumber),

    CONSTRAINT FK_MarketStalls_SellerProfiles
        FOREIGN KEY (SellerProfileId)
        REFERENCES dbo.SellerProfiles(SellerProfileId),

    CONSTRAINT FK_MarketStalls_Markets
        FOREIGN KEY (MarketId)
        REFERENCES dbo.Markets(MarketId)
);
GO


-- TABLE 6: MarketListings

CREATE TABLE dbo.MarketListings (
    MarketListingId INT IDENTITY(1,1) NOT NULL,
    MarketStallId INT NOT NULL,
    CategoryId INT NOT NULL,
    ProductName NVARCHAR(150) NOT NULL,
    Price DECIMAL(12,2) NOT NULL,
    Unit NVARCHAR(50) NULL,
    IsActive BIT NOT NULL
        CONSTRAINT DF_MarketListings_IsActive DEFAULT (1),
    CreatedAt DATETIME2 NOT NULL
        CONSTRAINT DF_MarketListings_CreatedAt
        DEFAULT (SYSUTCDATETIME()),
    UpdatedAt DATETIME2 NOT NULL
        CONSTRAINT DF_MarketListings_UpdatedAt
        DEFAULT (SYSUTCDATETIME()),

    CONSTRAINT PK_MarketListings
        PRIMARY KEY (MarketListingId),

    CONSTRAINT CK_MarketListings_Price
        CHECK (Price > 0),

    CONSTRAINT FK_MarketListings_MarketStalls
        FOREIGN KEY (MarketStallId)
        REFERENCES dbo.MarketStalls(MarketStallId),

    CONSTRAINT FK_MarketListings_Categories
        FOREIGN KEY (CategoryId)
        REFERENCES dbo.Categories(CategoryId)
);
GO

USE MarketRaderDB;
GO

/* =============================================
   SECTION 3: REGISTERED SHOPS AND SUPERMARKETS
   ============================================= */

-- TABLE 7: Shops

CREATE TABLE dbo.Shops (
    ShopId INT IDENTITY(1,1) NOT NULL,
    SellerProfileId INT NOT NULL,
    ShopName NVARCHAR(150) NOT NULL,
    Address NVARCHAR(250) NOT NULL,
    Phone NVARCHAR(20) NULL,
    Description NVARCHAR(500) NULL,
    ApprovalStatus NVARCHAR(20) NOT NULL
        CONSTRAINT DF_Shops_ApprovalStatus DEFAULT ('Pending'),
    ApprovedByUserId INT NULL,
    ApprovedAt DATETIME2 NULL,
    IsActive BIT NOT NULL
        CONSTRAINT DF_Shops_IsActive DEFAULT (1),
    CreatedAt DATETIME2 NOT NULL
        CONSTRAINT DF_Shops_CreatedAt DEFAULT (SYSUTCDATETIME()),

    CONSTRAINT PK_Shops PRIMARY KEY (ShopId),

    CONSTRAINT CK_Shops_ApprovalStatus
        CHECK (ApprovalStatus IN ('Pending', 'Approved', 'Rejected')),

    CONSTRAINT CK_Shops_ApprovedNeedsAdmin
        CHECK (
            ApprovalStatus <> 'Approved'
            OR (
                ApprovedByUserId IS NOT NULL
                AND ApprovedAt IS NOT NULL
            )
        ),

    CONSTRAINT FK_Shops_SellerProfiles
        FOREIGN KEY (SellerProfileId)
        REFERENCES dbo.SellerProfiles(SellerProfileId),

    CONSTRAINT FK_Shops_ApprovedBy
        FOREIGN KEY (ApprovedByUserId)
        REFERENCES dbo.Users(UserId)
);
GO


-- TABLE 8: ShopProducts

CREATE TABLE dbo.ShopProducts (
    ShopProductId INT IDENTITY(1,1) NOT NULL,
    ShopId INT NOT NULL,
    CategoryId INT NOT NULL,
    ProductName NVARCHAR(150) NOT NULL,
    Description NVARCHAR(500) NULL,
    Price DECIMAL(12,2) NOT NULL,
    StockQuantity INT NOT NULL
        CONSTRAINT DF_ShopProducts_Stock DEFAULT (0),
    IsActive BIT NOT NULL
        CONSTRAINT DF_ShopProducts_IsActive DEFAULT (1),
    CreatedAt DATETIME2 NOT NULL
        CONSTRAINT DF_ShopProducts_CreatedAt
        DEFAULT (SYSUTCDATETIME()),
    UpdatedAt DATETIME2 NOT NULL
        CONSTRAINT DF_ShopProducts_UpdatedAt
        DEFAULT (SYSUTCDATETIME()),

    CONSTRAINT PK_ShopProducts
        PRIMARY KEY (ShopProductId),

    CONSTRAINT UQ_ShopProducts_Shop_Product
        UNIQUE (ShopId, ShopProductId),

    CONSTRAINT CK_ShopProducts_Price
        CHECK (Price > 0),

    CONSTRAINT CK_ShopProducts_Stock
        CHECK (StockQuantity >= 0),

    CONSTRAINT FK_ShopProducts_Shops
        FOREIGN KEY (ShopId)
        REFERENCES dbo.Shops(ShopId),

    CONSTRAINT FK_ShopProducts_Categories
        FOREIGN KEY (CategoryId)
        REFERENCES dbo.Categories(CategoryId)
);
GO
USE MarketRaderDB;
GO

/* =============================================
   SECTION 4: SHOPPING CART
   ============================================= */

-- TABLE 9: Carts

IF OBJECT_ID(N'dbo.Carts', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Carts (
        CartId INT IDENTITY(1,1) NOT NULL,
        UserId INT NOT NULL,
        CreatedAt DATETIME2 NOT NULL
            CONSTRAINT DF_Carts_CreatedAt
            DEFAULT (SYSUTCDATETIME()),
        UpdatedAt DATETIME2 NOT NULL
            CONSTRAINT DF_Carts_UpdatedAt
            DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_Carts PRIMARY KEY (CartId),
        CONSTRAINT UQ_Carts_UserId UNIQUE (UserId),

        CONSTRAINT FK_Carts_Users
            FOREIGN KEY (UserId)
            REFERENCES dbo.Users(UserId)
    );
END;
GO


-- TABLE 10: CartItems

IF OBJECT_ID(N'dbo.CartItems', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CartItems (
        CartItemId INT IDENTITY(1,1) NOT NULL,
        CartId INT NOT NULL,
        ShopProductId INT NOT NULL,
        Quantity INT NOT NULL,
        AddedAt DATETIME2 NOT NULL
            CONSTRAINT DF_CartItems_AddedAt
            DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_CartItems
            PRIMARY KEY (CartItemId),

        CONSTRAINT UQ_CartItems_Cart_Product
            UNIQUE (CartId, ShopProductId),

        CONSTRAINT CK_CartItems_Quantity
            CHECK (Quantity > 0),

        CONSTRAINT FK_CartItems_Carts
            FOREIGN KEY (CartId)
            REFERENCES dbo.Carts(CartId)
            ON DELETE CASCADE,

        CONSTRAINT FK_CartItems_ShopProducts
            FOREIGN KEY (ShopProductId)
            REFERENCES dbo.ShopProducts(ShopProductId)
    );
END;
GO

USE MarketRaderDB;
GO

/* =============================================
   SECTION 5: ORDERS
   ============================================= */

-- TABLE 11: Orders

IF OBJECT_ID(N'dbo.Orders', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Orders (
        OrderId INT IDENTITY(1,1) NOT NULL,
        CustomerUserId INT NOT NULL,
        ContactPhone NVARCHAR(20) NOT NULL,
        DeliveryNote NVARCHAR(500) NULL,
        TotalAmount DECIMAL(14,2) NOT NULL,
        CreatedAt DATETIME2 NOT NULL
            CONSTRAINT DF_Orders_CreatedAt
            DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_Orders PRIMARY KEY (OrderId),

        CONSTRAINT CK_Orders_Total
            CHECK (TotalAmount >= 0),

        CONSTRAINT FK_Orders_Users
            FOREIGN KEY (CustomerUserId)
            REFERENCES dbo.Users(UserId)
    );
END;
GO


-- TABLE 12: ShopOrders

IF OBJECT_ID(N'dbo.ShopOrders', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ShopOrders (
        ShopOrderId INT IDENTITY(1,1) NOT NULL,
        OrderId INT NOT NULL,
        ShopId INT NOT NULL,
        Status NVARCHAR(20) NOT NULL
            CONSTRAINT DF_ShopOrders_Status DEFAULT ('Pending'),
        Subtotal DECIMAL(14,2) NOT NULL,
        StockRestored BIT NOT NULL
            CONSTRAINT DF_ShopOrders_StockRestored DEFAULT (0),
        CreatedAt DATETIME2 NOT NULL
            CONSTRAINT DF_ShopOrders_CreatedAt
            DEFAULT (SYSUTCDATETIME()),
        UpdatedAt DATETIME2 NOT NULL
            CONSTRAINT DF_ShopOrders_UpdatedAt
            DEFAULT (SYSUTCDATETIME()),
        CancelledAt DATETIME2 NULL,

        CONSTRAINT PK_ShopOrders
            PRIMARY KEY (ShopOrderId),

        CONSTRAINT UQ_ShopOrders_Order_Shop
            UNIQUE (OrderId, ShopId),

        CONSTRAINT UQ_ShopOrders_Id_Shop
            UNIQUE (ShopOrderId, ShopId),

        CONSTRAINT CK_ShopOrders_Status
            CHECK (Status IN (
                'Pending',
                'Confirmed',
                'Completed',
                'Cancelled'
            )),

        CONSTRAINT CK_ShopOrders_Subtotal
            CHECK (Subtotal >= 0),

        CONSTRAINT CK_ShopOrders_RestoreOnlyIfCancelled
            CHECK (StockRestored = 0 OR Status = 'Cancelled'),

        CONSTRAINT CK_ShopOrders_CancelledNeedsDate
            CHECK (Status <> 'Cancelled' OR CancelledAt IS NOT NULL),

        CONSTRAINT FK_ShopOrders_Orders
            FOREIGN KEY (OrderId)
            REFERENCES dbo.Orders(OrderId),

        CONSTRAINT FK_ShopOrders_Shops
            FOREIGN KEY (ShopId)
            REFERENCES dbo.Shops(ShopId)
    );
END;
GO


-- TABLE 13: ShopOrderItems

IF OBJECT_ID(N'dbo.ShopOrderItems', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ShopOrderItems (
        ShopOrderItemId INT IDENTITY(1,1) NOT NULL,
        ShopOrderId INT NOT NULL,
        ShopId INT NOT NULL,
        ShopProductId INT NOT NULL,
        ProductName NVARCHAR(150) NOT NULL,
        UnitPrice DECIMAL(12,2) NOT NULL,
        Quantity INT NOT NULL,
        LineTotal AS (UnitPrice * Quantity) PERSISTED,

        CONSTRAINT PK_ShopOrderItems
            PRIMARY KEY (ShopOrderItemId),

        CONSTRAINT UQ_ShopOrderItems_Order_Product
            UNIQUE (ShopOrderId, ShopProductId),

        CONSTRAINT CK_ShopOrderItems_UnitPrice
            CHECK (UnitPrice > 0),

        CONSTRAINT CK_ShopOrderItems_Quantity
            CHECK (Quantity > 0),

        CONSTRAINT FK_ShopOrderItems_ShopOrders
            FOREIGN KEY (ShopOrderId, ShopId)
            REFERENCES dbo.ShopOrders(ShopOrderId, ShopId),

        CONSTRAINT FK_ShopOrderItems_ShopProducts
            FOREIGN KEY (ShopId, ShopProductId)
            REFERENCES dbo.ShopProducts(ShopId, ShopProductId)
    );
END;
GO