# Aden Retail — PL-300 expansion (PostgreSQL)

## Installation order
1. Create an EMPTY PostgreSQL database `aden_retail`.
2. Run `01_schema.sql` (DESTRUCTIVE: drops `training` schema).
3. Run `02_seed.sql` (only once on fresh tables).
4. Run `03_powerbi_views.sql` (legacy flattened view).
5. Run `04_expansion.sql` (additional fields and analytical star-schema views).
6. Run `05_dirty_data.sql` (isolated intentionally messy lab tables).
7. Run `06_validation.sql` (checks counts and joins).

**Important:** Run in a new training-only database. The seed is deterministic, synthetic, and not a realistic statistical representation of actual customers or demand. Do not use for business forecasting. No real personal data is present; emails use `example.test`.

## Power BI connection
Home > Get Data > PostgreSQL database. Server: `localhost` (or your configured host), Database: `aden_retail`. Start with Import mode. Select views in `analytics` and optionally lab tables. Power BI Desktop generally requires a Windows environment; on Mac, use a Windows VM or Windows machine. Import the star schema as described in STAR_SCHEMA.md.

## Files
- `04_expansion.sql`: extra columns, conformed dimensions, 3 fact views, RLS demo mapping
- `05_dirty_data.sql`: intentionally messy Power Query lab inputs
- `06_validation.sql`: counts and referential checks
- `STAR_SCHEMA.md`: relationship design and caveats
- `POWER_QUERY_LABS.md`: 12 guided transformations
- `DAX_LABS.md`: measures and 10 exam scenarios
- `COURSE_MAP.md`: lessons mapped to the dataset

## Teaching note
Sales dates cover 2023–2025 in the original seed. The calendar extends through 2027 to allow later examples. Return amounts are reversed at original order date, and inventory is a current snapshot. For realistic operational data modeling, later modules can add actual shipment/return dates, stock movements, and slowly changing dimensions.
