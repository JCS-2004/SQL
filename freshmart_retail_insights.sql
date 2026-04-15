-- FreshMart Retail Insights: Stock Health Report

CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY,
    CategoryName VARCHAR(50) NOT NULL
);

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    CategoryID INT,
    StockCount INT DEFAULT 0,
    ExpiryDate DATE,
    CostPrice DECIMAL(10,2),
    SellingPrice DECIMAL(10,2),
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);

CREATE TABLE SalesTransactions (
    TransactionID INT PRIMARY KEY,
    ProductID INT,
    QuantitySold INT,
    SaleDate DATE,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

INSERT INTO Categories VALUES
(1, 'Dairy'),
(2, 'Bakery'),
(3, 'Beverages'),
(4, 'Snacks'),
(5, 'Frozen');

INSERT INTO Products VALUES
(101, 'Full Cream Milk 1L',   1, 120, CURRENT_DATE + INTERVAL '4 days',  1.20, 2.50),
(102, 'Greek Yogurt 500g',    1,  80, CURRENT_DATE + INTERVAL '6 days',  0.90, 1.80),
(103, 'Sourdough Bread',      2,  60, CURRENT_DATE + INTERVAL '2 days',  1.50, 3.00),
(104, 'Croissant Pack x6',    2,  55, CURRENT_DATE + INTERVAL '3 days',  2.00, 4.50),
(105, 'Orange Juice 2L',      3, 200, CURRENT_DATE + INTERVAL '30 days', 1.80, 3.20),
(106, 'Sparkling Water 6pk',  3, 180, CURRENT_DATE + INTERVAL '365 days',0.80, 2.00),
(107, 'Potato Chips 200g',    4, 300, CURRENT_DATE + INTERVAL '180 days',0.60, 1.50),
(108, 'Granola Bars x12',     4,  40, CURRENT_DATE + INTERVAL '90 days', 2.50, 5.00),
(109, 'Frozen Peas 1kg',      5, 150, CURRENT_DATE + INTERVAL '200 days',1.10, 2.20),
(110, 'Frozen Pizza Margherita', 5, 90, CURRENT_DATE + INTERVAL '120 days', 3.00, 6.50),
(111, 'Cheddar Cheese 400g',  1,  70, CURRENT_DATE + INTERVAL '14 days', 2.20, 4.00),
(112, 'Multigrain Bread',     2,  65, CURRENT_DATE + INTERVAL '5 days',  1.60, 3.10);

INSERT INTO SalesTransactions VALUES
(1001, 101, 30, CURRENT_DATE - INTERVAL '1 day'),
(1002, 101, 20, CURRENT_DATE - INTERVAL '5 days'),
(1003, 102, 15, CURRENT_DATE - INTERVAL '3 days'),
(1004, 103, 25, CURRENT_DATE - INTERVAL '2 days'),
(1005, 105, 50, CURRENT_DATE - INTERVAL '10 days'),
(1006, 105, 40, CURRENT_DATE - INTERVAL '20 days'),
(1007, 106, 60, CURRENT_DATE - INTERVAL '7 days'),
(1008, 107, 80, CURRENT_DATE - INTERVAL '15 days'),
(1009, 107, 70, CURRENT_DATE - INTERVAL '45 days'),
(1010, 109, 35, CURRENT_DATE - INTERVAL '12 days'),
(1011, 110, 20, CURRENT_DATE - INTERVAL '8 days'),
(1012, 111, 18, CURRENT_DATE - INTERVAL '4 days'),
(1013, 101, 10, CURRENT_DATE - INTERVAL '40 days'),
(1014, 102, 12, CURRENT_DATE - INTERVAL '50 days'),
(1015, 106, 45, CURRENT_DATE - INTERVAL '25 days'),
(1016, 110, 15, CURRENT_DATE - INTERVAL '30 days');

-- Report 1: Expiring Soon (within 7 days, stock > 50)
SELECT
    p.ProductID,
    p.ProductName,
    c.CategoryName,
    p.StockCount,
    p.ExpiryDate,
    (p.ExpiryDate - CURRENT_DATE) AS DaysUntilExpiry
FROM Products p
JOIN Categories c ON p.CategoryID = c.CategoryID
WHERE p.ExpiryDate <= CURRENT_DATE + INTERVAL '7 days'
  AND p.StockCount > 50
ORDER BY DaysUntilExpiry ASC;

-- Report 2: Dead Stock (no sales in last 60 days)
SELECT
    p.ProductID,
    p.ProductName,
    c.CategoryName,
    p.StockCount,
    p.ExpiryDate
FROM Products p
JOIN Categories c ON p.CategoryID = c.CategoryID
WHERE p.ProductID NOT IN (
    SELECT DISTINCT ProductID
    FROM SalesTransactions
    WHERE SaleDate >= CURRENT_DATE - INTERVAL '60 days'
)
ORDER BY p.StockCount DESC;

-- Report 3: Revenue by Category (last month)
SELECT
    c.CategoryName,
    SUM(st.QuantitySold * p.SellingPrice) AS TotalRevenue,
    SUM(st.QuantitySold) AS UnitsSold
FROM SalesTransactions st
JOIN Products p ON st.ProductID = p.ProductID
JOIN Categories c ON p.CategoryID = c.CategoryID
WHERE st.SaleDate >= DATE_TRUNC('month', CURRENT_DATE - INTERVAL '1 month')
  AND st.SaleDate <  DATE_TRUNC('month', CURRENT_DATE)
GROUP BY c.CategoryName
ORDER BY TotalRevenue DESC;
