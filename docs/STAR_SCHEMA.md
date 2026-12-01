# Star schema and relationships

```mermaid
erDiagram
  DimDate ||--o{ FactSales : order_date
  DimCustomer ||--o{ FactSales : customer_id
  DimProduct ||--o{ FactSales : product_id
  DimStore ||--o{ FactSales : store_id
  DimEmployee ||--o{ FactSales : employee_id
  DimStore ||--o{ FactTargets : store_id
  DimDate ||--o{ FactTargets : month_start
  DimStore ||--o{ FactInventory : store_id
  DimProduct ||--o{ FactInventory : product_id
```

- FactSales grain: one sale item (`sale_item_id`), not one order. `sale_id` repeats.
- FactTargets grain: store + month. FactInventory grain: store + product, CURRENT snapshot.
- Dimension keys are unique. Set relationships 1:* and Single filter direction from dimensions to facts.
- `DimEmployee[home_store_id]` is an attribute, not an additional active relationship to DimStore; avoid ambiguous filter paths.
- `DimDate[date_key]` is continuous. Mark it as Date Table in Desktop. `FactTargets[month_start]` relates to DimDate only on the first of each month. This is suitable for monthly visuals but not automatic daily allocation.
- Use `DimStore[region]` for RLS, e.g. `DimStore[region] = "West"` for a static role. For dynamic RLS, import `lab.region_access` as RegionAccess and use a carefully tested lookup on `USERPRINCIPALNAME()`; assign members in Service.
- For multi-fact reporting, use conformed dimensions, not fact-to-fact relationships.
- Some versions of Power BI may display database views as tables when imported; rename in the model.
