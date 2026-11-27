# KPI Catalogue

## KPI governance rules

- Measures are calculated from the target fact tables, not from visual-level implicit aggregations.
- Monetary measures use USD, per approved project business rule.
- Ratio metrics use ratios of totals where appropriate; source percentage fields are not summed.
- `Reported Profit` is the headline profit definition. `Calculated Profit` is a reconciliation measure.
- No load-factor target or benchmark is approved; load-factor measures are descriptive only.
- A blank denominator should normally return blank rather than a misleading numeric zero.
- The catalogue defines target canonical measures. Publish them to report visuals only after the refresh and validation tests in [validation_log.md](validation_log.md) pass.

## Core financial and operational measures

| KPI | Definition | Source / calculation | Whole-model source control |
| --- | --- | --- | --- |
| Total Revenue | Sum of supplied total revenue. | `SUM(FactFlight[Total_Revenue])` | $2,371,756,240.42 |
| Total Cost | Sum of supplied total cost. | `SUM(FactFlight[Total_Cost])` | $1,796,275,579.39 |
| Reported Profit | Sum of supplied reported profit. | `SUM(FactFlight[Profit])` | $575,480,660.99 |
| Calculated Profit | Revenue less total cost. | `[Total Revenue] - [Total Cost]` | $575,480,661.03 |
| Profit Reconciliation Variance | Difference between reported and calculated profit. | `[Reported Profit] - [Calculated Profit]` | -$0.04 |
| Profit Margin | Reported profit as a share of total revenue. | `DIVIDE([Reported Profit], [Total Revenue])` | 24.263904% |
| Total Flights | Distinct flight instances in filter context. | `DISTINCTCOUNT(FactFlight[Flight_Instance_Key])` | 7,974 |
| Total Routes | Distinct routes observed in the current fact-filter context. | `DISTINCTCOUNT(FactFlight[Route_Key])` | 30 |
| Total Passengers | Sum of supplied passengers. | `SUM(FactFlight[Passengers])` | 2,031,928 |
| Total Capacity | Sum of flight capacity. | `SUM(FactFlight[Aircraft_Capacity])` | 2,534,142 |
| Weighted Load Factor | Passenger volume divided by available capacity. | `DIVIDE([Total Passengers], [Total Capacity])` | 80.182089% |
| Average Reported Load Factor | Arithmetic average of the supplied flight-level load factor. | `AVERAGE(FactFlight[Load_Factor])` | 80.156970% |
| Total Flight Hours | Sum of supplied flight hours. | `SUM(FactFlight[Flight_Hours])` | 50,454.00 |
| Average Flight Duration | Average supplied flight hours. | `AVERAGE(FactFlight[Flight_Hours])` | 6.3273 hours |
| Revenue per Flight | Revenue divided by flight instances. | `DIVIDE([Total Revenue], [Total Flights])` | $297,436.20 |
| Cost per Flight | Cost divided by flight instances. | `DIVIDE([Total Cost], [Total Flights])` | $225,266.56 |
| Revenue per Passenger | Revenue divided by passengers. | `DIVIDE([Total Revenue], [Total Passengers])` | $1,167.24 |
| Cost per Passenger | Cost divided by passengers. | `DIVIDE([Total Cost], [Total Passengers])` | $884.03 |

## Data-quality and cost-coverage measures

| KPI | Definition | Whole-model source control | Interpretation |
| --- | --- | --- | --- |
| Missing Ancillary Revenue Rows | Flights where ancillary revenue is null. | 271 | Completeness control; not zero ancillary revenue. |
| Missing Catering Cost Rows | Flights where catering cost is null. | 265 | Completeness control; not zero catering cost. |
| Missing Handling Cost Rows | Flights where handling cost is null. | 256 | Completeness control; not zero handling cost. |
| Flights with Missing Cost Components | Flights with one or more nullable cost components. | 521 | Component-level coverage control. |
| Cost Component Data Coverage | Complete-component flights divided by total flights. | 93.4663% | Do not treat incomplete component rows as complete. |
| Observed Cost Components | Sum of non-null component values. | $1,793,685,336.49 | Observed components only; not the definition of total cost. |
| Cost Component Reconciliation Residual | Total source cost less observed component values. | $2,590,242.90 | Includes the effect of missing component values; it is not an estimate of their amount. |
| Total Cost on Flights with Missing Components | Total source cost on flights with at least one missing component. | $111,971,303.55 | Exposure context; not the missing amount. |

## Required visual labels

- Use **Weighted Load Factor** for passengers divided by capacity.
- Use **Average Reported Load Factor** for the mean of the supplied `Load_Factor` field.
- Use **Reported Profit** for the sum of source `Profit`.
- Use **Observed Cost Components** only when a visual clearly states that it excludes null component values.
- Do not show a load-factor target line until an authoritative benchmark has been supplied and approved.
- Do not label `Total_Revenue` as “Passenger Revenue” because the source includes ancillary revenue.
- Do not show a “Low Margin” category until a business threshold is formally approved.

## Validation standard

Validate every canonical KPI at whole-model, month, route, aircraft, missing-component, and loss-making-route contexts. Use a $0.05 USD tolerance for source financial reconciliations unless a documented business definition requires exact equality.
