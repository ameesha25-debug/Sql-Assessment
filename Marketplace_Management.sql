USE `Marketplace_Management_System`;

-- ==============================
-- Users
-- ==============================
CREATE TABLE Users (
    UserID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Email VARCHAR(150) NOT NULL UNIQUE,
    Role ENUM('Admin', 'Vendor', 'Customer') NOT NULL
);

INSERT INTO Users (Name, Email, Role) VALUES
('System Admin', 'sysadmin@market.com', 'Admin'),
('Tech Vendor', 'techvendor@market.com', 'Vendor'),
('Rohit Malhotra', 'rohit.malhotra@gmail.com', 'Customer'),
('Sneha Desai', 'sneha.desai@yahoo.com', 'Customer');


-- ==============================
-- Vendors
-- ==============================
CREATE TABLE Vendors (
    VendorID INT PRIMARY KEY AUTO_INCREMENT,
    UserID INT NOT NULL,
    CompanyName VARCHAR(200) NOT NULL,
    Rating DECIMAL(3,2) DEFAULT NULL,
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);

INSERT INTO Vendors (UserID, CompanyName, Rating) VALUES
(2, 'NextGen Gadgets', 4.5);


-- ==============================
-- Products
-- ==============================
CREATE TABLE Products (
    ProductID INT PRIMARY KEY AUTO_INCREMENT,
    VendorID INT NOT NULL,
    Name VARCHAR(200) NOT NULL,
    Price DECIMAL(10,2) NOT NULL,
    StockQty INT NOT NULL DEFAULT 0,
    Category VARCHAR(100) NOT NULL,
    FOREIGN KEY (VendorID) REFERENCES Vendors(VendorID)
);

INSERT INTO Products (VendorID, Name, Price, StockQty, Category) VALUES
(1, 'AlphaPhone Z', 799.00, 40, 'Electronics'),
(1, 'NoiseCancel Headphones', 199.50, 80, 'Electronics'),
(1, 'FastCharge Adapter', 15.75, 150, 'Accessories');


-- ==============================
-- Orders
-- ==============================
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID INT NOT NULL,
    OrderDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Status ENUM('Placed', 'Shipped', 'Delivered', 'Cancelled', 'Returned') NOT NULL DEFAULT 'Placed',
    FOREIGN KEY (CustomerID) REFERENCES Users(UserID)
);

INSERT INTO Orders (CustomerID, OrderDate, Status) VALUES
(3, '2025-09-03 10:20:00', 'Delivered'),
(4, '2025-09-04 14:10:00', 'Placed');


-- ==============================
-- OrderItems
-- ==============================
CREATE TABLE OrderItems (
    OrderItemID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    ItemPrice DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

INSERT INTO OrderItems (OrderID, ProductID, Quantity, ItemPrice) VALUES
(1, 1, 1, 799.00),
(1, 3, 2, 15.75),
(2, 2, 1, 199.50);


-- ==============================
-- Payments
-- ==============================
CREATE TABLE Payments (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    Method VARCHAR(50) NOT NULL, 
    Status ENUM('Pending', 'Completed', 'Failed', 'Refunded') NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);

INSERT INTO Payments (OrderID, Amount, Method, Status) VALUES
(1, 830.50, 'UPI', 'Completed'),
(2, 199.50, 'Debit Card', 'Pending');


-- ==============================
-- Reviews
-- ==============================
CREATE TABLE Reviews (
    ReviewID INT PRIMARY KEY AUTO_INCREMENT,
    ProductID INT NOT NULL,
    CustomerID INT NOT NULL,
    Rating INT CHECK (Rating BETWEEN 1 AND 5),
    Comment TEXT,
    ReviewDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    FOREIGN KEY (CustomerID) REFERENCES Users(UserID)
);

INSERT INTO Reviews (ProductID, CustomerID, Rating, Comment) VALUES
(1, 3, 5, 'Excellent device, worth the price!'),
(2, 4, 3, 'Sound is decent but could be better.');


-- ==============================
-- Commissions
-- ==============================
CREATE TABLE Commissions (
    CommissionID INT PRIMARY KEY AUTO_INCREMENT,
    VendorID INT NOT NULL,
    Month DATE NOT NULL, 
    TotalSales DECIMAL(15,2) NOT NULL,
    CommissionAmount DECIMAL(15,2) NOT NULL,
    FOREIGN KEY (VendorID) REFERENCES Vendors(VendorID),
    UNIQUE (VendorID, Month)
);

INSERT INTO Commissions (VendorID, Month, TotalSales, CommissionAmount) VALUES
(1, '2025-09-01', 12000.00, 1200.00);


-- ==============================
-- AuditLog
-- ==============================
CREATE TABLE AuditLog (
    LogID INT PRIMARY KEY AUTO_INCREMENT,
    UserID INT NOT NULL,
    Action VARCHAR(100) NOT NULL,     
    TableAffected VARCHAR(100) NOT NULL,
    Timestamp DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);

INSERT INTO AuditLog (UserID, Action, TableAffected) VALUES
(1, 'Added Tech Vendor account', 'Users'),
(2, 'Uploaded AlphaPhone Z product', 'Products'),
(3, 'Completed order #1', 'Orders');


SHOW TABLES;
