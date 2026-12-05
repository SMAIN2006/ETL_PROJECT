
IF DB_ID('Olist_DWH') IS NULL
BEGIN
    CREATE DATABASE Olist_DWH;
END;
GO

USE Olist_DWH;
GO

/* =====================================
   1. DIM_CUSTOMER
===================================== */

IF OBJECT_ID('dbo.Dim_Customer', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Dim_Customer (
        customer_key INT IDENTITY(1,1) PRIMARY KEY,
        customer_id NVARCHAR(50) NOT NULL UNIQUE,
        customer_unique_id NVARCHAR(50),
        customer_city NVARCHAR(100),
        customer_state NVARCHAR(10),
        zip_code_prefix NVARCHAR(10)
    );
END;
GO

/* =====================================
   2. DIM_PRODUCT
===================================== */

IF OBJECT_ID('dbo.Dim_Product', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Dim_Product (
        product_key INT IDENTITY(1,1) PRIMARY KEY,
        product_id NVARCHAR(50) NOT NULL UNIQUE,
        category_name NVARCHAR(150),
        category_english NVARCHAR(150),
        product_weight_g DECIMAL(18,2),
        product_length_cm DECIMAL(10,2),
        product_height_cm DECIMAL(10,2),
        product_width_cm DECIMAL(10,2)
    );
END;
GO

/* =====================================
   3. DIM_SELLER
===================================== */

IF OBJECT_ID('dbo.Dim_Seller', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Dim_Seller (
        seller_key INT IDENTITY(1,1) PRIMARY KEY,
        seller_id NVARCHAR(50) NOT NULL UNIQUE,
        seller_city NVARCHAR(100),
        seller_state NVARCHAR(10)
    );
END;
GO

/* =====================================
   4. DIM_DATE
===================================== */

IF OBJECT_ID('dbo.Dim_Date', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Dim_Date (
        date_key INT PRIMARY KEY,
        full_date DATE NOT NULL UNIQUE,
        day INT,
        month INT,
        month_name NVARCHAR(20),
        quarter INT,
        year INT
    );
END;
GO

/* =====================================
   5. FACT_SALES
===================================== */

IF OBJECT_ID('dbo.Fact_Sales', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Fact_Sales (
        sales_key INT IDENTITY(1,1) PRIMARY KEY,

        order_id NVARCHAR(50) NOT NULL,
        order_item_id INT NOT NULL,

        customer_key INT NOT NULL,
        product_key INT NOT NULL,
        seller_key INT NOT NULL,
        date_key INT NOT NULL,

        price DECIMAL(18,2) NOT NULL,
        freight_value DECIMAL(18,2) NOT NULL,
        quantity INT NOT NULL DEFAULT 1,

        CONSTRAINT UQ_FactSales_OrderItem
            UNIQUE (order_id, order_item_id),

        CONSTRAINT FK_FactSales_Customer
            FOREIGN KEY (customer_key)
            REFERENCES dbo.Dim_Customer(customer_key),

        CONSTRAINT FK_FactSales_Product
            FOREIGN KEY (product_key)
            REFERENCES dbo.Dim_Product(product_key),

        CONSTRAINT FK_FactSales_Seller
            FOREIGN KEY (seller_key)
            REFERENCES dbo.Dim_Seller(seller_key),

        CONSTRAINT FK_FactSales_Date
            FOREIGN KEY (date_key)
            REFERENCES dbo.Dim_Date(date_key)
    );
END;
GO
