/* ============================================================
   TRIGGER: BLOCK CUSTOMERS FROM ORDERING FROM THEIR OWN SHOP
   ============================================================ */

CREATE OR ALTER TRIGGER dbo.trg_ShopOrders_BlockOwnShop
ON dbo.ShopOrders
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        INNER JOIN dbo.Orders AS o
            ON i.OrderId = o.OrderId
        INNER JOIN dbo.Shops AS s
            ON i.ShopId = s.ShopId
        INNER JOIN dbo.SellerProfiles AS sp
            ON s.SellerProfileId = sp.SellerProfileId
        WHERE sp.UserId = o.CustomerUserId
    )
    BEGIN
        ;THROW 50005,
            'Customers cannot place orders from their own shops.',
            1;
    END
END;
GO