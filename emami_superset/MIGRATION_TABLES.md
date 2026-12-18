# KPI Migration Tables

The Gold report models are scoped to visit dates from 2026-01-01 through the current date.

## Already present in `Emami_OneApp_Migration`

- `T_StoreCoverage`
- `T_StockSingleKPI`
- `T_ShareOfShelfHeader`
- `T_ShareOfShelfChild`
- `Mapping_StoreShareOfShelfTarget`
- `Mapping_JourneyPlan`
- `Master_ShareOfShelfDefinition`
- `Master_NonWorkingReason`
- `T_AdditionalVisibility`
- `Master_Display`
- Shared store and employee dimension inputs: `Master_Store`, `Master_City`, `Master_State`, `Master_Region`, `Master_Country`, `Master_Channel`, `Master_Chain`, `Master_StoreType`, `Master_StoreCategory`, `Master_StoreClass`, `Master_Distributor`, `Master_SalesTerritoryLayerOne`, `Master_SalesTerritoryLayerTwo`, `Master_SalesTerritoryLayerThree`, `Master_SalesTerritoryLayerFour`, `AspNetUsers`, `Master_Designation`, and `Right_Master`.

## Required source objects to move into `Emami_OneApp_Migration`

### Paid Visibility

- `T_Visibility`
- `Master_VisibilityDefinition`
- `Master_Menu`
- `Master_Visibility`
- `T_VisibilityImages`
- `Master_VisibilityReason`
- `T_VisibilityQuestion`
- `Master_VisibilityQuestion`
- `Master_Category`
- `Master_SubCategory`
- `Master_Brand`
- `Master_SubBrand`

`T_VisibilityStock` is intentionally excluded: the legacy query does not use its fields, and joining it can multiply Paid Visibility rows.

Stock Details currently uses the `ProductId` already present in `T_StockSingleKPI` and derives an ID-only `dim_product` from observed stock rows. The current ClickHouse source list has no product-name lookup, so this report can group by product ID but cannot show product names or product hierarchy.

## Gold tables for Superset

- `Emami_DashBoard.rpt_sos_lines` - store/date/category actual SOS, target SOS, and achieved flag.
- `Emami_DashBoard.rpt_sos_monthly` - monthly actual SOS %, target SOS %, compliance counts, and compliance %.
- `Emami_DashBoard.rpt_store_coverage` - existing planned/covered/executed coverage rows, filtered to the requested date range.
- `Emami_DashBoard.fct_stock_details` - observed product IDs and store/visit/product stock facts.
- `Emami_DashBoard.rpt_paid_visibility` - Superset-ready Paid Visibility report dataset.
- `Emami_DashBoard.fct_paid_visibility` and `Emami_DashBoard.fct_paid_visibility_answer` - supporting paid visibility fact and separate question/answer detail.
- `Emami_DashBoard.rpt_additional_visibility` - Superset-ready Additional Visibility item-level report for present rows.
- `Emami_DashBoard.fct_additional_visibility` - supporting Additional Visibility fact with store, employee, brand, and display attributes.

The silver dimensions are `Emami_BI.dim_product`, `Emami_BI.dim_visibility_definition`, `Emami_BI.dim_visibility_reason`, `Emami_BI.dim_brand`, and `Emami_BI.dim_display`. Other supporting silver tables are `Emami_BI.int_stock_lines`, `Emami_BI.int_visibility_value`, `Emami_BI.int_paid_visibility`, and `Emami_BI.int_additional_visibility`. These are dbt outputs, not additional SQL Server source objects to move.
