# Olist E-Commerce Data Warehouse & ETL

> Academic Business Intelligence project based on the public **Brazilian E-Commerce (Olist)** dataset.

---

## 1. Project Overview

The goal of this project is to build an ETL process that loads, cleans and transforms the Olist data, then organizes it into a **Data Warehouse** based on a dimensional **Star Schema** model.

The `Olist_DWH` Data Warehouse will then serve as the data source for analysis and Power BI dashboards.

## 2. General Architecture

```text
9 Olist CSV files
        |
        v
Olist_Staging
(Raw data - stg schema)
        |
        v
CLEAN_Transform_All
(Cleaning and transformations)
        |
        v
Clean data
        |
        v
Olist_DWH
(Dimensions + fact table)
        |
        v
Power BI
```

## 3. Technologies Used

- **SQL Server**: database storage.
- **SQL Server Management Studio (SSMS)**: database creation, administration and validation.
- **Visual Studio + SQL Server Integration Services (SSIS)**: development and execution of the ETL packages.
- **Power BI**: reporting and visualization, planned after the Data Warehouse is built.

## 4. SSIS Package Structure

The project is organized into four packages:

| Package | Role |
|---|---|
| `STG_Load_All.dtsx` | Loads the 9 CSV files into the `Olist_Staging` database. |
| `CLEAN_Transform_All.dtsx` | Cleans, converts and prepares the data from Staging. |
| `DWH_Load_Dimensions.dtsx` | Loads the Data Warehouse dimensions. |
| `DWH_Load_Facts.dtsx` | Loads `Fact_Sales` with the surrogate keys retrieved by Lookup transformations. |

### Execution Order

1. `STG_Load_All.dtsx`
2. `CLEAN_Transform_All.dtsx`
3. `DWH_Load_Dimensions.dtsx`
4. `DWH_Load_Facts.dtsx`

`MASTER_Package.dtsx` can be used to orchestrate these four steps in this order, provided it is present and configured in the SSIS project.

## 5. Dimensional Model: Star Schema

The Data Warehouse contains four dimension tables and one fact table.

### Dimension Tables

| Table | Role |
|---|---|
| `Dim_Customer` | Descriptive information about customers. |
| `Dim_Product` | Information about products and their categories. |
| `Dim_Seller` | Information about sellers. |
| `Dim_Date` | Calendar information used for time-based analysis. |

### Fact Table

| Table | Grain | Measures / Information |
|---|---|---|
| `Fact_Sales` | One row per order item. | `price`, `freight_value`, `quantity`, order identifiers and foreign keys to the dimensions. |

The `customer_key`, `product_key`, `seller_key` and `date_key` columns in `Fact_Sales` are foreign keys to the corresponding dimensions.

### Star Schema Diagram

![Olist Star Schema](docs/images/star_schema.png)

## 6. Lookup Transformations

In `DWH_Load_Facts.dtsx`, Lookup transformations retrieve the dimension surrogate keys using the business keys found in the source data.

| Lookup | Business Key | Retrieved Key |
|---|---|---|
| Customer | `customer_id` | `customer_key` |
| Product | `product_id` | `product_key` |
| Seller | `seller_id` | `seller_key` |
| Date | `purchase_date` | `date_key` |

The retrieved keys are added to the data rows before they are inserted into `Fact_Sales`. Rows with no match should be checked and handled separately to avoid inserting invalid foreign keys.

## 7. Validation Results

The following row counts were observed after loading the Data Warehouse:

| Table | Row Count |
|---|---:|
| `Dim_Customer` | 99,441 |
| `Dim_Product` | 32,951 |
| `Dim_Seller` | 3,095 |
| `Dim_Date` | 774 |
| `Fact_Sales` | 112,650 |

The checks performed on `Fact_Sales` also returned:

- Duplicates on the `(order_id, order_item_id)` combination: **0**
- Customers with no match in `Dim_Customer`: **0**
- Negative prices or freight values: **0**
- Rows with a missing foreign key among the four keys checked: **0**

These results come from the executions and validation queries run during development.

## 8. Prerequisites and Execution

### Prerequisites

- SQL Server and SSMS installed.
- Visual Studio with the **SQL Server Integration Services Projects** extension.
- The 9 Olist CSV files available in the path configured in the Flat File Connections.
- The required databases and tables created before running the packages.

### Execution

1. Open the SSIS solution in Visual Studio.
2. Check the CSV file paths and the SQL Server database connections.
3. Check that the Staging, Clean and DWH tables exist.
4. Run the packages in the order given in section 4, or run the Master Package if it is configured.
5. Check the loaded volumes and data quality rules in SSMS.

> **Warning:** if the packages use `TRUNCATE TABLE` or a full reload, running them again will replace the data already in the affected tables. Check the preparation tasks before rerunning the pipeline.

## 9. Power BI

Planned items:

- Connect Power BI to the `Olist_DWH` database.
- Import the dimensions and `Fact_Sales`.
- Check and configure the model relationships.
- Create DAX measures and KPIs.
- Create report pages and visualizations.
- Add screenshots of the final dashboard.

### Power BI Screenshots

![Power BI Dashboard](docs/images/power_bi_dashboard.png)

## 10. Suggested Repository Structure

```text
ETL_PROJECT/
├── README.md
├── Data/
├── SSIS/
│   ├── STG_Load_All.dtsx
│   ├── CLEAN_Transform_All.dtsx
│   ├── DWH_Load_Dimensions.dtsx
│   ├── DWH_Load_Facts.dtsx
│   └── MASTER_Package.dtsx
├── PowerBI/
│   └── Olist_Dashboard.pbix
├── SQL/
│   ├── Create_Staging_db_Tables.sql
│   ├── Create_Clean_schema.sql
│   └── Create_DWH_Tables.sql
└── docs/
    └── images/
        ├── star_schema.png
        └── power_bi_dashboard.png
```

---

## Author

**ILYAS SMAIN**: Olist E-Commerce Data Warehouse & ETL