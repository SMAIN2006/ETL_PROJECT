
CREATE SCHEMA clean;
GO


CREATE TABLE clean.customers (
    customer_id               VARCHAR(50) NOT NULL,
    customer_unique_id        VARCHAR(50) NOT NULL,
    customer_zip_code_prefix  VARCHAR(10),
    customer_city             NVARCHAR(100),
    customer_state            VARCHAR(5),
    CONSTRAINT PK_clean_customers PRIMARY KEY (customer_id)
);
GO


CREATE TABLE clean.geolocation (
    geolocation_zip_code_prefix VARCHAR(10),
    geolocation_lat             DECIMAL(9,6),  
    geolocation_lng             DECIMAL(9,6),   
    geolocation_city            NVARCHAR(100),
    geolocation_state           VARCHAR(5)
);
GO


CREATE TABLE clean.order_items (
    order_id            VARCHAR(50) NOT NULL,
    order_item_id       INT NOT NULL,           
    product_id          VARCHAR(50) NOT NULL,
    seller_id           VARCHAR(50) NOT NULL,
    shipping_limit_date DATETIME,               
    price               DECIMAL(10,2),          
    freight_value       DECIMAL(10,2)           
);
GO

CREATE TABLE clean.order_payments (
    order_id             VARCHAR(50) NOT NULL,
    payment_sequential   INT NOT NULL,          
    payment_type         VARCHAR(30),
    payment_installments INT,                   
    payment_value        DECIMAL(10,2)          
);
GO


CREATE TABLE clean.order_reviews (
    review_id               VARCHAR(50) NOT NULL,
    order_id                VARCHAR(50) NOT NULL,
    review_score            INT,                   
    review_comment_title    NVARCHAR(500),
    review_comment_message  NVARCHAR(2000),
    review_creation_date    DATETIME,             
    review_answer_timestamp DATETIME                
);
GO


CREATE TABLE clean.orders (
    order_id                      VARCHAR(50) NOT NULL,
    customer_id                   VARCHAR(50) NOT NULL,
    order_status                  VARCHAR(30),
    order_purchase_timestamp      DATETIME,     
    order_approved_at             DATETIME,     
    order_delivered_carrier_date  DATETIME,       
    order_delivered_customer_date DATETIME,       
    order_estimated_delivery_date DATETIME,       
    CONSTRAINT PK_clean_orders PRIMARY KEY (order_id)
);
GO

CREATE TABLE clean.products (
    product_id                 VARCHAR(50) NOT NULL,
    product_category_name      NVARCHAR(100),
    product_name_lenght        INT,            
    product_description_lenght INT,
    product_photos_qty         INT,
    product_weight_g           DECIMAL(10,2),   
    product_length_cm          DECIMAL(10,2),
    product_height_cm          DECIMAL(10,2),
    product_width_cm           DECIMAL(10,2),
    CONSTRAINT PK_clean_products PRIMARY KEY (product_id)
);

CREATE TABLE clean.sellers (
    seller_id              VARCHAR(50) NOT NULL,
    seller_zip_code_prefix VARCHAR(10),
    seller_city            NVARCHAR(100),
    seller_state           VARCHAR(5),
    CONSTRAINT PK_clean_sellers PRIMARY KEY (seller_id)
);
GO


CREATE TABLE clean.product_category_name_translation (
    product_category_name         NVARCHAR(100) NOT NULL,
    product_category_name_english NVARCHAR(100),
    CONSTRAINT PK_clean_category_translation PRIMARY KEY (product_category_name)
);
GO