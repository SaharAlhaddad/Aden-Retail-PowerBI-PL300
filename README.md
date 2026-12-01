# Aden Retail — Power BI PL-300 Training Database

A **free, fictional PostgreSQL retail dataset** for hands-on Power BI and Microsoft PL-300 exam preparation. Designed for an Arabic-language video course using English technical terms.

> **Safety:** Install in a **new, empty training database only**. `01_schema.sql` drops the `training` schema and all objects in it. Never run against a production database.

## Requirements
- PostgreSQL (a supported recent version, e.g. 16 or 17)
- pgAdmin or `psql`
- Power BI Desktop on Windows (a Windows VM is an option for Mac users)

## Install using pgAdmin
1. Download this repository using **Code → Download ZIP** and extract it.
2. In pgAdmin, create an empty database named `aden_retail`.
3. Connect to **aden_retail**, open **Query Tool**.
4. Open and execute the files in this **exact order**, one at a time:

   1. `database/01_schema.sql` — creates operational tables (**destructive**)
   2. `database/02_seed.sql` — generates synthetic data
   3. `database/03_powerbi_views.sql` — reporting view
   4. `database/04_expansion.sql` — analytical star-schema views
   5. `database/05_dirty_data.sql` — intentionally messy practice data
   6. `database/06_validation.sql` — checks

5. Verify data:

```sql
SELECT COUNT(*) AS sales_rows FROM training.sales;
SELECT COUNT(*) AS fact_rows FROM analytics.fact_sales;
SELECT * FROM analytics.dim_product LIMIT 10;
SELECT * FROM lab.dirty_sales_import LIMIT 10;
```

**Run seed scripts once on a fresh database.** If you need to reset, recreate the training database and run all scripts in order. SQL scripts generate data locally; no CSV import or real customer information is required.

## Connect Power BI
1. Open **Power BI Desktop → Get Data → PostgreSQL database**.
2. Server: `localhost` (or your PostgreSQL host); Database: `aden_retail`.
3. Choose **Import** for the introductory lessons.
4. Select views from the `analytics` schema; use the `lab` schema for Power Query cleaning exercises.
5. Configure relationships according to [`docs/STAR_SCHEMA.md`](docs/STAR_SCHEMA.md).

PostgreSQL authentication, local networking and any provider prerequisites depend on your setup. If Desktop runs in a VM, `localhost` refers to the VM, not the Mac host; use an accessible host address instead.

## Learning resources
- [Star Schema](docs/STAR_SCHEMA.md)
- [Power Query Labs](docs/POWER_QUERY_LABS.md)
- [DAX Labs](docs/DAX_LABS.md)
- [Course Map](docs/COURSE_MAP.md)
- [Expanded Setup Notes](docs/README_EXPANSION.md)
- [Official PL-300 certification](https://learn.microsoft.com/en-us/credentials/certifications/data-analyst-associate/)

## Dataset notes
All records are **synthetic** and intended for teaching, not real-world business forecasting. Dates and financial values are illustrative. The lab data deliberately contains errors and inconsistencies. This repository is an independent educational resource, not an official Microsoft exam question bank or Microsoft-endorsed project.

## License
MIT License — see [LICENSE](LICENSE).
