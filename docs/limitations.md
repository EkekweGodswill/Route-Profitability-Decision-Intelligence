# Limitations and Decision Boundaries

## Dataset limitations

- The extract covers 2024 only. It cannot support year-over-year analysis, multi-year seasonality analysis, or trend benchmarking.
- All records originate at DXB. The extract is a single-origin route portfolio, not a complete network dataset.
- The source contains no target, budget, forecast, or benchmark fields. Variance-to-plan analysis is not available.
- No official load-factor target or benchmark is approved; load factor is descriptive, not a target-attainment measure.
- The source contains no delay, cancellation, turnaround, schedule, connection, load-factor forecast, or other punctuality fields. It cannot support service reliability or operations-control decisions.
- The source contains no distance, ASK, RPK, fuel volume, fuel price, emissions, cargo, or utilisation fields. Unit economics and sustainability analysis are limited.
- The source contains no booking date, fare class, fare paid, sales channel, customer, loyalty, competition, or market-demand fields. It cannot support pricing, yield management, customer, or competitive strategy conclusions.

## Data-quality limitations

- `Ancillary_Revenue` is null for 271 flights.
- `Catering_Cost` is null for 265 flights.
- `Handling_Cost` is null for 256 flights.
- There are 521 flights with at least one missing cost component. The total source cost for those flights is an exposure measure, not the value of the missing components.
- The source `Profit_Margin` is stored in percentage points. It must not be summed or used as the portfolio profit-margin calculation.
- The aggregate source `Profit` total differs from `Total_Revenue - Total_Cost` by $0.04 because of source rounding. Reported profit remains the approved headline metric.

## Interpretation boundaries

- A loss-making route in this extract is a prompt for investigation, not evidence that the route should be exited.
- Outliers are review candidates, not automatically data errors or exclusions.
- Route and cost-component conclusions require the corrected star schema and successful slicer validation before use in a report.
- Association in this extract does not establish cause. Do not attribute profit changes to season, demand, aircraft, or route category without additional evidence.

## Minimum data needed for expanded decisions

| Decision area | Additional evidence required |
| --- | --- |
| Route entry or exit | Network role, strategic connectivity, multi-period financials, forecast demand, competitive data, and scenario analysis. |
| Pricing and yield | Booking curve, fare class, ticket price, channel, customer segment, and competitor fares. |
| Operational reliability | Schedule, actual departure/arrival, delay reason, cancellation, turnaround, and disruption data. |
| Unit economics | Route distance, available seat kilometres, revenue passenger kilometres, fuel volume/price, and cargo data. |
| Customer experience | NPS or satisfaction, complaint, baggage, connection, and service data. |
