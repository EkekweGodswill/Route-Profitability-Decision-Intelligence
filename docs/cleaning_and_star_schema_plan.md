# Airline Revenue & Route Profitability — Cleaning and Star-Schema Plan

## Status and scope

This document records approved business rules and the target model; it does not by itself prove that every release check has passed. The star-schema definitions and report bindings are implemented in the PBIP project. Desktop refresh, date-table, KPI, filter-interaction, alt-text, and tab-order checks have been verified as recorded in [validation_log.md](validation_log.md). Mobile layouts remain incompletely reviewed, the user chose to skip the remaining visual-density and runtime-performance assessment, and final release checks remain pending. The numbered implementation steps below originated as a build plan and should be read alongside this status section.

### Definition-level implementation status

- `FactFlight`, `FactFlightCost`, `DimDate`, `DimRoute`, `DimAircraft`, and `DimCostComponent` are implemented from the typed staging layer.
- `FactFlightCost` has one row per flight instance and each of the 14 source cost components, including null amounts; the query constructs component rows before expansion rather than relying on `Table.Unpivot`.
- The new relationships use conformed dimensions and do not include a fact-to-fact relationship.
- Canonical measures in `DAX_Measures` and report visual bindings now target the new model objects.
- The legacy tables, measures, relationships, and generated date tables have been retired from the production definition after report bindings were remapped and statically validated.
- `DimDate` is the production time dimension (`dataCategory: Time`) and automatic date/time is disabled. The user verified in Power BI Desktop on 2026-11-26 that `DimDate[Date]` is recognised and contains 366 unique, contiguous dates.
- The user reported a successful run of `scripts/validate_pbip_structure.ps1 -AllowLocalSourcePath` on 2026-11-27. It is a structural test, not a substitute for Desktop refresh or slicer testing.

The raw source contains 7,974 flight records for 2024. It has a valid snapshot-level `Flight_Number` candidate key, 30 routes, six aircraft types, and 33 source columns. The plan uses those observed characteristics and must be revalidated on every refresh.

## Approved business rules

- Monetary source fields are USD.
- Headline profit is the sum of the source `Profit` field. `Total_Revenue - Total_Cost` remains a reconciliation measure, not the headline.
- Show both load-factor views with distinct labels: the average of source `Load_Factor` and weighted load factor (`Passengers / Aircraft_Capacity`).
- No load-factor target or benchmark is approved. Do not display a target line without an authoritative, approved benchmark.
- No low-margin threshold is approved. Do not classify routes as `Low-Margin` until one is approved.
- Preserve missing `Ancillary_Revenue`, `Catering_Cost`, and `Handling_Cost` as null. Do not replace them with zero or derive component amounts. Track missing-value counts and coverage. Total cost on affected flights is an exposure measure, not the amount of missing cost.
- Use `Unclassified` only when a component label itself is missing. It must not be used to turn a missing amount into a value.

## Objectives

1. Make the source connection portable and traceable.
2. Preserve the raw CSV unchanged.
3. Create a clean, direct star schema with correct Date, Route, Aircraft, and Cost Component filtering.
4. Separate source-supplied fields from calculated portfolio KPIs.
5. Validate every KPI and visual against documented source controls before retirement of legacy objects.

## What is being corrected

- The pre-migration fact query used a hard-coded Downloads path and only promoted headers and assigned types. The checked-in staging layer now uses the portable parameter, but a successful Desktop refresh must be recorded before it is treated as operationally validated.
- `route_details` keeps one row per destination and calculates route category from a hard-coded destination list. That logic differs from the source `Route_Category` in 4,157 records.
- The current date path runs through `route_details`; it does not filter the flight fact directly.
- `Cost_Breakdown` relates directly to the flight fact through `Flight_Number`, instead of sharing dimensions with a dedicated cost fact.
- Raw `Profit_Margin` stores percentage points rather than a decimal ratio and must not be summed.

## Step 1 — Create a portable, raw Power Query layer

Create one Power Query parameter named `pRawDataFilePath`. Its value is set by each developer or refresh environment; do not embed a personal Downloads path in query code.

Create `Raw_AirlineRouteProfitability` as a connection-only query.

- Read the CSV through `pRawDataFilePath`.
- Promote the existing 33 headers.
- Keep values as source text at this layer.
- Do not filter rows, remove duplicates, trim values, fill blanks, or load the query to the model.

This query is the reusable source-fidelity layer. It protects the raw data while allowing all later queries to reference one controlled entry point.

## Step 2 — Create the typed staging query

Create `Stg_AirlineFlight` as a reference to `Raw_AirlineRouteProfitability`, also connection-only.

Apply these transformations in this order:

1. Trim text columns and convert empty strings to `null`.
2. Apply source-aligned types:
   - Date: `Flight_Date`
   - Whole number: `Aircraft_Capacity`, `Passengers`
   - Decimal number: `Load_Factor`, `Flight_Hours`, all revenue fields, all cost fields, `Profit`, and `Profit_Margin`
   - Text: flight identifier, route attributes, aircraft type, season, route category, and demand level
3. Create `Route_Key` from `Origin` and `Destination` in Power Query. The current source confirms that `Route` equals this combination.
4. Create `Flight_Instance_Key` from `Flight_Number`, `Flight_Date`, and `Route_Key`. The current `Flight_Number` is unique, but the composite key is more resilient if future files reuse a flight number on another date or route.
5. Retain all source financial values without imputation.

### Null policy

Keep these source blanks as `null` in the staging layer:

- `Ancillary_Revenue`: 271 rows
- `Catering_Cost`: 265 rows
- `Handling_Cost`: 256 rows

Keep the source values null until verified. Do not derive or impute component amounts. If a business process later verifies a value, record it in a separate, explicitly named field with documented lineage; never overwrite the source field.

## Step 3 — Add terminal audit queries

Create connection-only audit queries. They observe data but do not feed business measures or model tables.

- `Audit_FlightKey`: verifies nonblank, unique `Flight_Number` and `Flight_Instance_Key` values.
- `Audit_MissingFinancialValues`: counts the three known blank financial fields.
- `Audit_Reconciliations`: calculates source residuals for total revenue, total cost, profit, and profit margin.
- `Audit_DimensionUniqueness`: verifies one source route category per route and one aircraft capacity per aircraft type.

The audit queries must preserve the difference between a missing value, a true zero, and a calculated residual. They do not convert an incomplete record into a valid zero record.

## Step 4 — Build the model-ready facts

### FactFlight

Grain: one source flight instance, identified by `Flight_Instance_Key`.

Keep these fields in the reporting fact:

- `Flight_Instance_Key`, `Flight_Number`, `Flight_Date`, `Route_Key`, `Aircraft_Type`
- `Season`, `Demand_Level`
- `Aircraft_Capacity`, `Passengers`, `Load_Factor`
- `Ticket_Revenue`, `Ancillary_Revenue`, `Total_Revenue`
- `Total_Cost`, `Profit`

Do not retain the 14 individual cost component columns in `FactFlight` after the cost fact is validated. Retain them in staging for lineage and audit. Keep raw `Profit_Margin` only as a hidden source-audit field if it remains loaded; report users should use a measure instead.

### FactFlightCost

Grain: one flight instance and one cost component, including rows where the source amount is null.

Create a row for every flight instance and each of the 14 component names before expanding the source amount. This explicit scaffold preserves null amounts; do not use `Table.Unpivot`, which omits null-valued rows. Retain the flight, date, route, and aircraft keys from `Stg_AirlineFlight`, and use these source columns:

`Fuel_Cost`, `Maintenance_Cost`, `Crew_Cost`, `Depreciation_Cost`, `Insurance_Cost`, `Airport_Fees`, `Catering_Cost`, `Handling_Cost`, `Navigation_Fees`, `Sales_Distribution_Cost`, `Passenger_Service_Cost`, `Overhead_Cost`, `Marketing_Cost`, and `IT_Systems_Cost`.

Retain nullable `Cost Amount` and add an explicit missing-cost flag for the source blanks. Do not coerce a null cost amount to zero.

## Step 5 — Build the dimensions

### DimDate

Grain: one continuous calendar date from the minimum to maximum staged `Flight_Date`.

Include Date, Year, Quarter Number, Quarter Label, Month Number, Month Name, and Year-Month. `DimDate` is tagged as the production time dimension and automatic date/time is disabled. Confirm 366 unique, contiguous dates in Power BI Desktop after refresh.

### DimRoute

Grain: one `Route_Key` made from `Origin` and `Destination`.

Include `Route_Key`, `Route`, `Origin`, `Destination`, and the source `Route_Category`. This replaces the destination-only `route_details` query and removes the hard-coded category logic.

### DimAircraft

Grain: one `Aircraft_Type`.

Include `Aircraft_Type` and `Aircraft_Capacity` as an attribute. The current extract has six aircraft types, each with one capacity. Revalidate that dependency on every refresh, while retaining capacity in the flight fact for weighted seat calculations.

### DimCostComponent

Grain: one cost-component label from `FactFlightCost`.

Include a documented display sort order only after agreeing the intended business presentation. Do not invent broader cost categories without a source definition.

### Season and demand

Keep `Season` and `Demand_Level` as low-cardinality fields in `FactFlight` for now. The source supplies no additional attributes or hierarchy for either, so separate dimensions would add complexity without analytical value.

## Step 6 — Create direct star-schema relationships

Use active, one-to-many, single-direction relationships from dimensions to facts:

```text
DimDate       ──> FactFlight <── DimRoute
                     ^
                     └────────── DimAircraft

DimDate       ──> FactFlightCost <── DimRoute
                     ^                  ^
                     └──── DimAircraft  └──── DimCostComponent
```

More precisely:

- `DimDate[Date]` to `FactFlight[Flight_Date]`
- `DimRoute[Route_Key]` to `FactFlight[Route_Key]`
- `DimAircraft[Aircraft_Type]` to `FactFlight[Aircraft_Type]`
- The same Date, Route, and Aircraft dimensions directly to `FactFlightCost`
- `DimCostComponent[Cost Component]` to `FactFlightCost[Cost Component]`

Do not create a fact-to-fact relationship between `FactFlight` and `FactFlightCost`. Shared dimensions provide correct filter propagation for Date, Route, Aircraft, and Cost Component analysis.

## Step 7 — Rebuild and simplify DAX

Use the canonical, clearly named measures in the dedicated measures table. The legacy measures were retired after report bindings were remapped and statically validated.

- `Total Revenue` from `FactFlight[Total_Revenue]`
- `Total Cost` from `FactFlight[Total_Cost]`
- `Reported Profit` from `FactFlight[Profit]`
- `Calculated Profit` as `[Total Revenue] - [Total Cost]`
- `Profit Reconciliation Variance` as `[Reported Profit] - [Calculated Profit]`
- `Profit Margin` as `DIVIDE([Reported Profit], [Total Revenue])`
- `Total Passengers` and `Total Capacity`
- `Weighted Load Factor` as `DIVIDE([Total Passengers], [Total Capacity])`
- `Average Reported Load Factor` as the average of the supplied `Load_Factor`, clearly labeled as source-supplied
- Flight, route, revenue-per-flight, cost-per-flight, revenue-per-passenger, and cost-per-passenger measures
- Data-quality measures for missing values and reconciliation residuals

The audited source has a $0.04 aggregate difference between reported profit and revenue less cost. Use reported profit as the headline and retain revenue less cost as a reconciliation. Show both load-factor measures with the approved labels. Do not present a low-margin status while its threshold is unapproved.

Consolidate duplicate measures only after report visuals have been remapped. Route status may distinguish loss-making, break-even, and profitable routes from reported profit; do not show a low-margin category until its threshold is approved.

## Step 8 — Validate before changing visuals or retiring legacy objects

Use these source controls for the first acceptance test:

- Rows and current flight numbers: 7,974
- Routes and destinations: 30 each
- Total revenue: $2,371,756,240.42 USD
- Total cost: $1,796,275,579.39 USD
- Reported profit: $575,480,660.99 USD
- Revenue less total cost: $575,480,661.03 USD
- Total passengers: 2,031,928
- Total capacity: 2,534,142
- Weighted load factor: 80.182089%
- Average reported load factor: 80.156970%
- Profit margin from reported profit and total revenue: 24.263904%
- Missing ancillary, catering, and handling values: 271, 265, and 256
- Flights with any missing cost component: 521; complete-component coverage: 93.4663%

Validate each KPI at all-data level and under one month, one route, one aircraft type, blank-component flights, and loss-making routes. Confirm that Date, Route, Aircraft, Demand Level, and Cost Component slicers filter the correct facts. Use a $0.05 USD tolerance unless the business definition requires exact equality.

## Step 9 — Cut over safely

1. Capture a rollback point for the current PBIP definition and report visual bindings.
2. Add the raw, staging, audit, fact, and dimension queries without removing existing queries.
3. Create the new direct relationships and measures.
4. Validate the source controls and slicer behavior.
5. Remap visuals one at a time, testing each visual after its fields change.
6. Search for references to legacy tables and measures.
7. Only after all tests pass, hide or retire `route_details`, the current `Dim_Date`, generated local date tables, the current `Cost_Breakdown`, duplicate measures, and obsolete relationships.
8. Refresh again, rerun the pandas data-quality audit, render key report pages, and record reconciliation evidence.

## Remaining business decision

- Will future extracts reuse flight numbers across dates or routes?
