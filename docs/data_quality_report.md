# Airline Revenue & Route Profitability — Data Quality Report

## Audit scope

- Source: `airline_route_profitability.csv`
- Source SHA-256: `ca2b563840c3c8aa374e28c9535ee57a6952a0a5ec0a815de6c75143d9333abb`
- Method: Python 3.13.14 with pandas 2.3.0
- Reproducibility: `requirements.txt` pins pandas 3.0.1; use the declared environment when reproducing this report for release.
- Protection: the source file was read only and was not modified.

## 1. Dataset shape and columns

- Rows: 7,974
- Columns: 33
- Column names: `Flight_Number`, `Flight_Date`, `Origin`, `Destination`, `Route`, `Aircraft_Type`, `Aircraft_Capacity`, `Passengers`, `Load_Factor`, `Flight_Hours`, `Season`, `Route_Category`, `Demand_Level`, `Ticket_Revenue`, `Ancillary_Revenue`, `Total_Revenue`, `Fuel_Cost`, `Maintenance_Cost`, `Crew_Cost`, `Depreciation_Cost`, `Insurance_Cost`, `Airport_Fees`, `Catering_Cost`, `Handling_Cost`, `Navigation_Fees`, `Sales_Distribution_Cost`, `Passenger_Service_Cost`, `Overhead_Cost`, `Marketing_Cost`, `IT_Systems_Cost`, `Total_Cost`, `Profit`, `Profit_Margin`

## 2. Inferred data types and cardinality

| Column | Inferred type | Distinct values |
| --- | --- | --- |
| Flight_Number | text | 7974 |
| Flight_Date | date (YYYY-MM-DD) | 366 |
| Origin | text | 1 |
| Destination | text | 30 |
| Route | text | 30 |
| Aircraft_Type | text | 6 |
| Aircraft_Capacity | numeric | 6 |
| Passengers | numeric | 388 |
| Load_Factor | numeric | 2959 |
| Flight_Hours | numeric | 21 |
| Season | text | 4 |
| Route_Category | text | 3 |
| Demand_Level | text | 2 |
| Ticket_Revenue | numeric | 7973 |
| Ancillary_Revenue | numeric | 7696 |
| Total_Revenue | numeric | 7974 |
| Fuel_Cost | numeric | 7960 |
| Maintenance_Cost | numeric | 54 |
| Crew_Cost | numeric | 53 |
| Depreciation_Cost | numeric | 51 |
| Insurance_Cost | numeric | 54 |
| Airport_Fees | numeric | 7915 |
| Catering_Cost | numeric | 7687 |
| Handling_Cost | numeric | 7648 |
| Navigation_Fees | numeric | 7931 |
| Sales_Distribution_Cost | numeric | 7970 |
| Passenger_Service_Cost | numeric | 7934 |
| Overhead_Cost | numeric | 7968 |
| Marketing_Cost | numeric | 7956 |
| IT_Systems_Cost | numeric | 7892 |
| Total_Cost | numeric | 7974 |
| Profit | numeric | 7972 |
| Profit_Margin | numeric | 5692 |

## 3. Missing values

Missing values occur only in the columns listed below.

| Column | Missing rows | Missing rate |
| --- | --- | --- |
| Ancillary_Revenue | 271 | 3.40% |
| Catering_Cost | 265 | 3.32% |
| Handling_Cost | 256 | 3.21% |

## 4. Duplicate records and possible primary keys

- Exact duplicate rows: 0
- Possible single-column primary key(s): `Flight_Number`.
- A composite key is unnecessary when a validated single-column candidate exists; it should still be revalidated on every refresh.

## 5. Date quality

- Expected date format: `YYYY-MM-DD`
- Invalid or unparseable populated dates: 0
- Populated dates outside the expected format: 0
- Date range: 2024-01-01 to 2024-12-31

## 6. Numerical validity

`Invalid numeric strings` excludes blank values, which are reported separately above. `Negative values` are not automatically errors; for example, negative profit can be valid.

| Column | Invalid numeric strings | Infinite values | Negative values | Minimum | Maximum |
| --- | --- | --- | --- | --- | --- |
| Aircraft_Capacity | 0 | 0 | 0 | 180.00 | 517.00 |
| Passengers | 0 | 0 | 0 | 104.00 | 491.00 |
| Load_Factor | 0 | 0 | 0 | 0.58 | 0.95 |
| Flight_Hours | 0 | 0 | 0 | 1.20 | 16.50 |
| Ticket_Revenue | 0 | 0 | 0 | 14,812.34 | 1,303,644.62 |
| Ancillary_Revenue | 0 | 0 | 0 | 1,616.62 | 192,921.91 |
| Total_Revenue | 0 | 0 | 0 | 16,650.02 | 1,496,566.53 |
| Fuel_Cost | 0 | 0 | 0 | 2,592.62 | 191,047.78 |
| Maintenance_Cost | 0 | 0 | 0 | 1,380.00 | 72,500.00 |
| Crew_Cost | 0 | 0 | 0 | 936.00 | 29,000.00 |
| Depreciation_Cost | 0 | 0 | 0 | 2,040.00 | 87,000.00 |
| Insurance_Cost | 0 | 0 | 0 | 336.00 | 14,500.00 |
| Airport_Fees | 0 | 0 | 0 | 2,000.79 | 11,998.99 |
| Catering_Cost | 0 | 0 | 0 | 1,398.40 | 17,079.70 |
| Handling_Cost | 0 | 0 | 0 | 2,000.04 | 5,999.98 |
| Navigation_Fees | 0 | 0 | 0 | 483.57 | 13,166.36 |
| Sales_Distribution_Cost | 0 | 0 | 0 | 2,143.11 | 222,595.18 |
| Passenger_Service_Cost | 0 | 0 | 0 | 1,750.11 | 14,601.28 |
| Overhead_Cost | 0 | 0 | 0 | 3,750.19 | 144,736.04 |
| Marketing_Cost | 0 | 0 | 0 | 608.62 | 78,018.07 |
| IT_Systems_Cost | 0 | 0 | 0 | 923.26 | 7,354.16 |
| Total_Cost | 0 | 0 | 0 | 28,019.38 | 835,108.70 |
| Profit | 0 | 0 | 2688 | -250,914.85 | 972,133.76 |
| Profit_Margin | 0 | 0 | 2688 | -236.27 | 64.96 |

## 7. Logical and financial checks

| Check | Exceptions |
| --- | --- |
| Passengers exceed aircraft capacity | 0 |
| Load factor outside 0–1 | 0 |
| Non-positive flight hours | 0 |
| Negative Ticket_Revenue | 0 |
| Negative Total_Revenue | 0 |
| Negative Total_Cost | 0 |
| Negative Fuel_Cost | 0 |
| Negative Maintenance_Cost | 0 |
| Negative Crew_Cost | 0 |
| Negative Depreciation_Cost | 0 |
| Negative Insurance_Cost | 0 |
| Negative Airport_Fees | 0 |
| Negative Catering_Cost | 0 |
| Negative Handling_Cost | 0 |
| Negative Navigation_Fees | 0 |
| Negative Sales_Distribution_Cost | 0 |
| Negative Passenger_Service_Cost | 0 |
| Negative Overhead_Cost | 0 |
| Negative Marketing_Cost | 0 |
| Negative IT_Systems_Cost | 0 |

| Reconciliation | Complete rows | Exceptions > 0.05 | Maximum absolute difference |
| --- | --- | --- | --- |
| Total revenue − ticket revenue − ancillary revenue | 7703 | 0 | 0.01 |
| Total cost − listed cost components | 7453 | 0 | 0.03 |
| Profit − (total revenue − total cost) | 7974 | 0 | 0.01 |

`Profit_Margin` reconciles to `100 × Profit ÷ Total_Revenue` with 0 exceptions above 0.05 percentage points. It is stored as percentage points, not as a decimal ratio.

## 8. Categorical values

| Column | Distinct values | Example values (up to 10) |
| --- | --- | --- |
| Flight_Number | 7974 | EK1737, EK2566, EK3114, EK3653, EK3960, EK4543, EK7529, EK8367, EK8561, EK8960 |
| Origin | 1 | DXB |
| Destination | 30 | BKK, CDG, DEL, DOH, HKG, HYD, IST, KWI, ORD, RUH |
| Route | 30 | DXB-BKK, DXB-CDG, DXB-DEL, DXB-DOH, DXB-HKG, DXB-HYD, DXB-IST, DXB-KWI, DXB-ORD, DXB-RUH |
| Aircraft_Type | 6 | Airbus A320, Airbus A350-900, Airbus A380, Boeing 737-800, Boeing 777-300ER, Boeing 787-9 |
| Season | 4 | Low, Normal, Peak, Shoulder |
| Route_Category | 3 | Long Haul, Medium Haul, Short Haul |
| Demand_Level | 2 | High, Medium |

## 9. Potential statistical outliers

Potential outliers use the standard IQR rule: values below Q1 − 1.5 × IQR or above Q3 + 1.5 × IQR. This identifies values for review, not errors. Airline route length, aircraft capacity, seasonality, and loss-making operations can produce legitimate outliers.

| Column | Q1 | Q3 | Lower bound | Upper bound | Potential outliers | Rate |
| --- | --- | --- | --- | --- | --- | --- |
| Aircraft_Capacity | 296.00 | 396.00 | 146.00 | 546.00 | 0 | 0.00% |
| Passengers | 180.25 | 302.00 | -2.38 | 484.62 | 57 | 0.71% |
| Load_Factor | 0.74 | 0.87 | 0.53 | 1.08 | 0 | 0.00% |
| Flight_Hours | 3.20 | 7.50 | -3.25 | 13.95 | 1285 | 16.11% |
| Ticket_Revenue | 56,429.51 | 412,696.93 | -477,971.62 | 947,098.06 | 107 | 1.34% |
| Ancillary_Revenue | 7,234.40 | 51,234.98 | -58,766.45 | 117,235.83 | 120 | 1.56% |
| Total_Revenue | 63,502.39 | 463,800.24 | -536,944.39 | 1,064,247.03 | 104 | 1.30% |
| Fuel_Cost | 16,137.58 | 74,832.96 | -71,905.50 | 162,876.04 | 163 | 2.04% |
| Maintenance_Cost | 7,040.00 | 30,800.00 | -28,600.00 | 66,440.00 | 227 | 2.85% |
| Crew_Cost | 3,840.00 | 13,000.00 | -9,900.00 | 26,740.00 | 227 | 2.85% |
| Depreciation_Cost | 10,240.00 | 39,000.00 | -32,900.00 | 82,140.00 | 227 | 2.85% |
| Insurance_Cost | 1,920.00 | 6,800.00 | -5,400.00 | 14,120.00 | 109 | 1.37% |
| Airport_Fees | 3,197.34 | 6,562.85 | -1,850.93 | 11,611.12 | 125 | 1.57% |
| Catering_Cost | 3,962.54 | 7,494.68 | -1,335.67 | 12,792.89 | 204 | 2.65% |
| Handling_Cost | 2,991.38 | 4,974.31 | 16.97 | 7,948.72 | 0 | 0.00% |
| Navigation_Fees | 1,602.47 | 5,084.90 | -3,621.18 | 10,308.54 | 337 | 4.23% |
| Sales_Distribution_Cost | 9,690.98 | 68,973.71 | -79,233.12 | 157,897.81 | 117 | 1.47% |
| Passenger_Service_Cost | 4,002.20 | 7,018.97 | -522.97 | 11,544.14 | 183 | 2.29% |
| Overhead_Cost | 13,955.15 | 54,205.34 | -46,420.14 | 114,580.63 | 131 | 1.64% |
| Marketing_Cost | 2,942.40 | 20,226.53 | -22,983.80 | 46,152.72 | 186 | 2.33% |
| IT_Systems_Cost | 2,063.49 | 3,576.80 | -206.46 | 5,846.75 | 182 | 2.28% |
| Total_Cost | 83,612.37 | 355,441.00 | -324,130.59 | 763,183.96 | 23 | 0.29% |
| Profit | -9,052.49 | 116,046.09 | -196,700.35 | 303,693.95 | 659 | 8.26% |
| Profit_Margin | -10.75 | 33.28 | -76.79 | 99.32 | 319 | 4.00% |

## 10. Power BI suitability and implementation status

The dataset is suitable as a flight-level descriptive source: it has a consistent tabular structure, parseable populated numeric values, a valid date field, and a candidate flight key.

### Definition status

- The PBIP definition contains the star-schema facts and dimensions, canonical measures, and report bindings.
- `FactFlightCost` is designed at one row per flight instance and each of the 14 cost components, preserving null amounts as rows.
- Power BI Desktop refresh, documented KPI reconciliations, slicer interaction, date-table configuration, visual alt text, and tab order have been verified as detailed in `docs/validation_log.md`. Mobile layouts remain incompletely reviewed, and the user chose to skip the remaining visual-density and runtime-performance assessment; these limitations must be considered before publication.
- Automatic date/time is disabled in the current semantic model, and legacy tables are retired. The user verified in Power BI Desktop on 2026-11-26 that `DimDate[Date]` is recognised and contains 366 unique, contiguous dates.

### Approved business rules

- Monetary fields are USD; summed source `Profit` is headline profit.
- Show both weighted load factor and average source-reported load factor with distinct labels.
- No low-margin threshold or load-factor target is approved.
- Preserve missing ancillary revenue, catering cost, and handling cost as null. Do not impute or derive missing component values; track counts and coverage.

### Decision boundaries

The extract covers one origin and one calendar year and has no target, budget, forecast, or market benchmark fields. Use it for descriptive diagnostics, not route-entry/exit, pricing, network-optimization, or causal conclusions.
