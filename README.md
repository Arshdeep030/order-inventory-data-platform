# Order & Inventory Data Platform

An end-to-end Azure Data Engineering platform that simulates an e-commerce environment and processes operational data through incremental ingestion, distributed transformations, and analytical data modeling.

The platform uses **Azure PostgreSQL, Azure Data Factory, ADLS Gen2, Azure Databricks, PySpark, Delta Lake, and Unity Catalog** to build a scalable Medallion Architecture.

## Architecture

```text
                E-commerce Data Generator
                          |
                          v
                 Azure PostgreSQL
              (Operational Data + CDC)
                          |
                          v
                  Azure Data Factory
             Initial + Incremental Ingestion
                          |
                          v
                    ADLS Gen2
                  Landing / Parquet
                          |
                          v
                 Azure Databricks
                    Unity Catalog
                          |
             +------------+------------+
             |            |            |
             v            v            v
          BRONZE        SILVER        GOLD
        Raw Data      Clean Data    Analytics
             |            |            |
             |       Delta MERGE       |
             |       Deduplication     |
             |       SCD Type 2        |
             |            |            |
             +------------+------------+
                          |
                          v
                Business Analytics
```

## Technology Stack

| Technology | Purpose |
|---|---|
| Azure Database for PostgreSQL | Operational source database |
| Python | Synthetic data generation and transaction simulation |
| Azure Data Factory | Initial and incremental ingestion |
| Azure Data Lake Storage Gen2 | Data lake storage |
| Parquet | Columnar data storage |
| Azure Databricks | Distributed data processing |
| PySpark | Data transformations |
| Delta Lake | ACID transactions and MERGE operations |
| Unity Catalog | Data governance and table organization |
| Git and GitHub | Version control |

## Project Highlights

### 1. Operational Data Generation

Created a synthetic e-commerce database with six operational tables:

- Customers
- Products
- Orders
- Order Items
- Inventory
- Payments

Implemented Python-based data generation and bulk loading using PostgreSQL `COPY` functionality.

A transaction simulator generates new orders, order items, payments, inventory updates, and corresponding CDC events.

### 2. Application-Managed CDC

Implemented application-managed Change Data Capture using a centralized `cdc.change_log` table.

Captured:
- Change ID
- Source table
- Record ID
- Operation type
- Change timestamp
- JSONB record payload

Operational changes and their corresponding CDC events are committed together in database transactions.

### 3. Incremental Ingestion with Azure Data Factory

Developed reusable, parameterized ADF pipelines for:

- Initial extraction of operational tables.
- Incremental CDC extraction.
- Dynamic watermark retrieval.
- Conditional execution when new changes are available.
- Watermark advancement after successful ingestion.

CDC data is exported into Parquet files in ADLS Gen2.

### 4. Medallion Architecture with Databricks

Implemented Bronze, Silver, and Gold processing using PySpark and Delta Lake.

**Bronze**
- Ingested initial snapshots and incremental CDC records.
- Preserved source information and ingestion metadata.
- Used change identifiers to handle duplicate CDC events.

**Silver**
- Applied data transformations and schema validation.
- Implemented incremental Delta MERGE processing.
- Maintained processing watermarks.
- Built an inventory history table using Slowly Changing Dimension Type 2.

**Gold**
- Created analytical datasets for business reporting.
- Implemented incremental processing using Delta Change Data Feed.
- Used affected-key recalculation and Delta MERGE operations.
- Maintained Gold processing watermarks.

### 5. Inventory SCD Type 2

Implemented historical inventory tracking to preserve changes in product inventory over time.

Maintained historical versions and current-record indicators, allowing inventory changes to be analyzed without losing previous states.

## Dataset Statistics

The following are the latest recorded source and processing counts from the project.

| Dataset | Records |
|---|---:|
| Customers | 10,000 |
| Products | 500 |
| Orders | 150,060 |
| Order Items | 400,552 |
| Payments | 150,060 |
| Inventory | 500 |
| CDC Events | 500,732 |
| Inventory History Versions | 550 |

### Gold Analytical Tables

| Gold Table | Records |
|---|---:|
| daily_sales_metrics | 184 |
| product_performance | 500 |
| customer_analytics | 10,000 |
| inventory_analytics | 500 |
| payment_analytics | 184 |

*Counts represent the recorded project validation results and may vary after additional processing.*

## Project Structure

```text
order_inventory_de/
│
├── databricks/
│   ├── 01_bronze_initial_load
│   ├── 02_silver_transformation
│   ├── 03_inventory_scd2
│   └── 04_gold_layer_corrected
│
├── scripts/
│   └── bulk_load_orders.py
│
├── .gitignore
└── README.md
```

*Notebook names above represent the implemented processing stages. Additional source scripts, SQL definitions, and pipeline exports can be added as the repository is organized.*

## Key Engineering Concepts

- Incremental data ingestion
- Application-managed CDC
- Watermark-based processing
- Parameterized data pipelines
- Parquet-based data lake storage
- Medallion Architecture
- Distributed PySpark transformations
- Delta Lake MERGE
- Slowly Changing Dimension Type 2
- Delta Change Data Feed
- Data deduplication and schema validation
- Incremental analytical aggregation

## Setup and Configuration

### Prerequisites

- Azure subscription
- Azure Database for PostgreSQL
- Azure Data Lake Storage Gen2
- Azure Data Factory
- Azure Databricks workspace with Unity Catalog
- Python 3.x
- PostgreSQL client tools

### Environment Variables

Create a local `.env` file containing your PostgreSQL connection settings:

```env
DB_HOST=your-postgresql-server
DB_PORT=5432
DB_NAME=order_inventory_db
DB_USER=your_username
DB_PASSWORD=your_password
```

Install the Python dependencies used by your scripts:

```bash
pip install -r requirements.txt
```

Keep credentials in environment variables or a secure secret manager. Never commit `.env` files, passwords, database dumps, or access keys to GitHub.

## Data Processing Flow

1. Generate synthetic operational data in PostgreSQL.
2. Simulate transactions and capture changes in the CDC log.
3. Use ADF to extract initial snapshots into ADLS Gen2.
4. Extract new CDC events incrementally using watermarks.
5. Process raw data in Databricks Bronze.
6. Transform and merge records into Silver Delta tables.
7. Maintain historical inventory versions using SCD Type 2.
8. Build incremental Gold analytical tables.
9. Validate table counts and processing watermarks.

## Future Improvements

- Add automated data quality metrics and quarantine reporting.
- Perform financial reconciliation between Silver and Gold.
- Benchmark Spark partitioning, caching, and Adaptive Query Execution.
- Add automated pipeline deployment and Databricks Workflows.
- Improve monitoring, failure recovery, and pipeline observability.

## Author

**Arshdeep Kaur**

MSc Computing Science (Big Data), Simon Fraser University

GitHub: [Arshdeep030](https://github.com/Arshdeep030)
