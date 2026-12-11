# SQL Analytics Portfolio

Seven reviewed T-SQL exercises by **Vajiheh Montazertorbati**, based on Data Analyst coursework with Dr. Eyvazian. The exercises cover healthcare-style filtering, sales-channel distributions, customer and product relationships, invoice summaries, product activity, marketplace eligibility and a multi-table sales report.

This repository contains original homework and revised, documented solutions. A small synthetic SQL Server database lets a reviewer run every solution without access to the course database backups. This is academic work; the fixture and review corrections were added during portfolio preparation, rather than represented as original coursework results.

## Start here

- **Most substantial example:** [Sales reporting across seven tables](exercises/07_sales_reporting.sql), with explicit reporting grain, metadata-cardinality checks and missing-weight handling.
- **Business-rule example:** [Marketplace variant eligibility](exercises/06_marketplace_variants.sql), distinguishing “at least one” from “all”.
- **Relationship example:** [Customer and product joins](exercises/03_customer_product_joins.sql), including customers with no orders and products with no category.

## Exercise guide

| Exercise | Business question and output | SQL skills |
| --- | --- | --- |
| [01 - Patient filtering](exercises/01_patient_filtering.sql) | Select records by gender, missing allergy, name prefix, weight interval, birth year and identifiers; combine names and demonstrate a rolled-back update. | WHERE, IS NULL, LIKE, BETWEEN, IN, CONCAT, COUNT, date ranges, transactions |
| [02 - Sales-channel distribution](exercises/02_sales_channel_distribution.sql) | Count invoices for each sales type and calculate each type's percentage of all invoices. Output one row per channel, including an unknown-channel group. | DISTINCT, GROUP BY, COUNT_BIG, scalar subquery, decimal arithmetic, NULLIF |
| [03 - Customer/product relationships](exercises/03_customer_product_joins.sql) | Connect customers to orders and products to categories/suppliers; identify customers without orders and products without categories. | INNER JOIN, LEFT JOIN, anti-join, primary/foreign-key relationships |
| [04 - Customer order summary](exercises/04_customer_order_summary.sql) | Report invoice counts and first/last order dates per customer, then produce a separate global summary. | COUNT(DISTINCT), MIN/MAX, scalar subquery, grouping grain, stable identifiers |
| [05 - Product activity](exercises/05_product_activity.sql) | Find products with the Persian prefix for Halva, retrieve matching invoice lines and identify products never ordered. | Unicode literals, LIKE, JOIN, IN subquery, LEFT anti-join, NOT EXISTS |
| [06 - Marketplace variants](exercises/06_marketplace_variants.sql) | Find product codes having at least one active Marketplace variant, even if other variants are Retail. | Conditional aggregation, CASE, GROUP BY, HAVING |
| [07 - Sales reporting](exercises/07_sales_reporting.sql) | Summarize quantity, gross line value and product weight by date, seller, product and sales channel. | Seven-table joins, dimensional enrichment, SUM, date casting, duplicate prevention, NULL-aware reporting |

## Run the examples

**Requirements:** Microsoft SQL Server 2019 or later and either SQL Server Management Studio (SSMS) or `sqlcmd`. Python 3 is needed only for the optional automated verification. These are SQL Server/T-SQL scripts; they are not drop-in SQLite, MySQL or PostgreSQL scripts.

### Using SSMS

1. Connect to a local development SQL Server instance with permission to create a database.
2. Open `00_setup_demo.sql` and execute it once. It creates **SQLPortfolioDemo** and synthetic tables/data. If the database already exists, setup stops instead of overwriting it.
3. Open any script in `exercises/` and execute it. The scripts explicitly select SQLPortfolioDemo.
4. Review the result grids alongside the exercise explanations below.

### Using PowerShell and sqlcmd

Clone this repository and run from its root folder. Replace the server name with your instance where necessary.

```powershell
sqlcmd -S localhost -E -b -f 65001 -i 00_setup_demo.sql
sqlcmd -S localhost -E -b -f 65001 -i exercises/07_sales_reporting.sql
python verify_demo.py --server localhost
```

`-E` uses Windows authentication; `-b` returns a failing exit code for SQL errors; `-f 65001` reads UTF-8 scripts, including Persian literals. The verifier defaults to `lpc:localhost`, a local Windows shared-memory connection. For SQL authentication, use your own secure connection configuration; credentials are not included here.

If setup has already succeeded, rerun the exercises and verifier without rerunning setup. No source backups, customer data or course software are needed.

## What the synthetic example demonstrates

- **Six invoices and seven lines** provide a deliberately small, inspectable sales fixture.
- The final sales report produces **six reporting groups**, total quantity **14**, and gross line value **117** in arbitrary demo currency units.
- Two invoices for the same date/seller/product/channel collapse into one row with quantity **5** and amount **56**. Invoice number and customer are intentionally excluded from the requested grouping.
- Product **P002** has an active Marketplace variant and an active Retail variant; it must qualify for Exercise 6.
- Two customer identifiers share the same display name, demonstrating why name alone is not a reliable grouping key.
- A product with missing weight retains its sales and shows NULL total weight plus a missing-weight count. An unrelated ExtraData entity type must not multiply sales.
- Products with no sales and a customer with no orders exercise the anti-join cases.

The course handouts' larger row counts refer to their original databases, not this fixture. Do not compare those counts directly with the demo.

## Modeling and interpretation

### Customer and product relationships

```mermaid
erDiagram
    Customers ||--o{ Orders : places
    Orders ||--|{ OrderDetails : contains
    Products ||--o{ OrderDetails : appears_in
    Categories o|--o{ Products : classifies
    Suppliers ||--o{ Products : supplies
```

### Sales report relationships

```mermaid
erDiagram
    Invoice ||--o{ InvoiceItem : contains
    Item ||--o{ InvoiceItem : identifies
    Unit ||--o{ Item : measures
    SaleType o|--o{ Invoice : classifies
    User ||--o{ Invoice : creates
    Item ||--o{ ExtraData : may_have_metadata
```

**Measure definitions:** TotalQuantity sums invoice-line quantity. TotalAmount sums Quantity × Price and represents gross line value before discounts, taxes and returns. It must not be labeled net revenue or profit. TotalWeightKg sums quantity × unit weight, provided every relevant line has a known weight.

**Grain and joins:** Invoice-line rows are enriched with product, unit, channel, seller and item-weight information before aggregation. Duplicate weight metadata could multiply amounts, so the final report fails explicitly when more than one matching item-weight record exists. Missing optional channel/weight data is retained through LEFT JOINs. Missing product keys are outside the final query's declared, foreign-key-valid fixture assumptions.

**Units:** The fixture assumes quantity is already in base units and weight is kilograms per base unit. ConversionFactor is a demo schema field displayed for reference, not an independently verified field in the original Sepidar backup. Other source systems require explicit mapping of quantity, unit, conversion and weight semantics before use. Source field `IntegerColumn3` is represented as decimal in this fixture to permit small synthetic unit weights; that is a demo adaptation, not a claim about the original field type.

## Review corrections and original work

Original source scripts are preserved byte-for-byte as non-executable `.sql.txt` references, with SHA-256 hashes in [the source manifest](reference/source_manifest.json). Exercise 5 uses Windows-1256 in the original; revised scripts are UTF-8. [Review notes](REVIEW.md) distinguish source behavior, corrections and portfolio-only enhancements.

The reviewed scripts adapt the original `Hospital`, `NORTHWND`, `sepidar01` and unspecified database contexts into one self-contained demo database. This avoids dependence on licensed/proprietary backups. Original handouts and database backups are not redistributed. The schemas and rows in `00_setup_demo.sql` are newly authored synthetic teaching fixtures.

## Skills evidenced

T-SQL filtering and aggregation; relational joins; subqueries; conditional aggregation; Unicode text; date handling; customer/order/product reporting; data-grain reasoning; NULL handling; reversible updates; and business-rule validation.

**CV wording:** “Completed seven SQL coursework exercises covering customer and product joins, invoice distributions, conditional aggregation and multi-table sales reporting; documented and validated revised solutions against a synthetic SQL Server dataset.”

See [validation results and limitations](VALIDATION.md) for what was actually executed.
