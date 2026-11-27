# Data Dictionary

## Source and grain

| Item | Definition |
| --- | --- |
| Source | `airline_route_profitability.csv` |
| Raw grain | One supplied flight record |
| Source period | 2024-01-01 to 2024-12-31 |
| Candidate source key | `Flight_Number` is nonblank and unique in the current extract; revalidate on every refresh. |
| Resilient model key | `Flight_Instance_Key = Flight_Number | Flight_Date | Route_Key` in the target staging/model design. |
| `FactFlightCost` grain | One row per flight instance and each of the 14 listed cost components, including rows whose source amount is null. |
| Currency | USD, per approved project business rule. |

## Identifiers, date, and route fields

| Column | Type | Definition | Model treatment |
| --- | --- | --- | --- |
| `Flight_Number` | Text | Supplied flight identifier. | Retain in `FactFlight`; validate uniqueness. |
| `Flight_Date` | Date | Supplied flight date in `YYYY-MM-DD`. | Foreign key to `DimDate[Date]`. |
| `Origin` | Text | Supplied origin airport code. | Attribute of `DimRoute`. |
| `Destination` | Text | Supplied destination airport code. | Attribute of `DimRoute`. |
| `Route` | Text | Supplied route label, currently equivalent to `Origin-Destination`. | Attribute of `DimRoute`. |
| `Route_Category` | Text | Supplied route category. | Attribute of `DimRoute`; never replace with hard-coded logic. |

## Aircraft, capacity, and operational fields

| Column | Type | Definition | Model treatment |
| --- | --- | --- | --- |
| `Aircraft_Type` | Text | Supplied aircraft type. | Foreign key to `DimAircraft`. |
| `Aircraft_Capacity` | Whole number | Supplied aircraft seat capacity. | Retain in `FactFlight` for weighted capacity calculations; also an attribute of `DimAircraft` after dependency validation. |
| `Passengers` | Whole number | Supplied passengers on the flight. | Additive fact. |
| `Load_Factor` | Decimal ratio | Supplied reported load factor, stored as a decimal ratio. | Use only in `Average Reported Load Factor`; do not sum. |
| `Flight_Hours` | Decimal number | Supplied flight duration in hours. | Additive for total flight hours; average for average duration. |
| `Season` | Text | Supplied season label. | Keep as a low-cardinality `FactFlight` attribute unless future source attributes justify a dimension. |
| `Demand_Level` | Text | Supplied demand label. | Keep as a low-cardinality `FactFlight` attribute unless future source attributes justify a dimension. |

## Revenue and profit fields

| Column | Type | Definition | Null policy / model treatment |
| --- | --- | --- | --- |
| `Ticket_Revenue` | Decimal currency | Supplied ticket revenue. | Retain as a fact value. |
| `Ancillary_Revenue` | Decimal currency | Supplied ancillary revenue. | 271 values are null; retain nulls and expose coverage. |
| `Total_Revenue` | Decimal currency | Supplied total revenue. | Canonical `Total Revenue` source. |
| `Profit` | Decimal currency | Supplied reported profit. | Canonical `Reported Profit` source. |
| `Profit_Margin` | Decimal percentage points | Supplied `100 x Profit / Total_Revenue`. | Source-audit field only; do not sum or average as the portfolio KPI. |

## Cost fields

All cost-component fields are decimal currency values. In `FactFlightCost`, create one row for every flight and listed component before expanding the component values. This preserves rows with null amounts; a plain Power Query `Table.Unpivot` omits those rows. Keep `Cost Amount` nullable and flag nulls without replacing them.

| Column | Meaning | Null policy |
| --- | --- | --- |
| `Fuel_Cost` | Supplied fuel cost. | No source nulls documented. |
| `Maintenance_Cost` | Supplied maintenance cost. | No source nulls documented. |
| `Crew_Cost` | Supplied crew cost. | No source nulls documented. |
| `Depreciation_Cost` | Supplied depreciation cost. | No source nulls documented. |
| `Insurance_Cost` | Supplied insurance cost. | No source nulls documented. |
| `Airport_Fees` | Supplied airport fees. | No source nulls documented. |
| `Catering_Cost` | Supplied catering cost. | 265 values are null; do not replace with zero. |
| `Handling_Cost` | Supplied handling cost. | 256 values are null; do not replace with zero. |
| `Navigation_Fees` | Supplied navigation fees. | No source nulls documented. |
| `Sales_Distribution_Cost` | Supplied sales and distribution cost. | No source nulls documented. |
| `Passenger_Service_Cost` | Supplied passenger service cost. | No source nulls documented. |
| `Overhead_Cost` | Supplied overhead cost. | No source nulls documented. |
| `Marketing_Cost` | Supplied marketing cost. | No source nulls documented. |
| `IT_Systems_Cost` | Supplied IT systems cost. | No source nulls documented. |
| `Total_Cost` | Supplied total cost. | Canonical `Total Cost` source; not a substitute for missing component-level values. |

## Transformations and field lineage

| Derived field | Definition | Purpose |
| --- | --- | --- |
| `Route_Key` | `Origin & "-" & Destination` | Stable route relationship key; current source confirms this matches `Route`. |
| `Flight_Instance_Key` | `Flight_Number & "|" & Flight_Date & "|" & Route_Key` | Resilient fact-row identifier if a future extract reuses flight numbers. |
| `Cost Component` | Name of one of the 14 source cost columns, generated once per flight-component pair. | Foreign key to `DimCostComponent`. |
| `Cost Amount` | Source value for that flight-component pair. | Nullable fact value; not coerced to zero. |
| `Is Missing Cost Amount` | True when the corresponding source cost value is null. | Data-quality control, not a financial value. |

See [data_quality_report.md](data_quality_report.md) for profiling evidence and [cleaning_and_star_schema_plan.md](cleaning_and_star_schema_plan.md) for the implemented-on-disk model design and remaining Desktop validation gate.
