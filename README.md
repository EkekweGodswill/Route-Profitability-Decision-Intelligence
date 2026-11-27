# Airline Revenue & Route Profitability

## Purpose

This Power BI portfolio project analyses a 2024 flight-level airline dataset to support descriptive analysis of revenue, cost, reported profit, passenger demand, capacity utilisation, aircraft type, and route performance.

The project is deliberately scoped as a **route-profitability diagnostic**, not a complete airline operations-control system. The source supports historical analysis of the supplied records; it does not support route-entry or exit decisions, pricing decisions, punctuality management, network optimisation, or customer strategy without additional data.

## Business questions

- Which supplied routes contribute the most reported profit, revenue, and cost?
- How do passenger volume, capacity, aircraft type, season, and demand level vary across the supplied flights?
- Which cost components are observable in the source, and where is component-level coverage incomplete?
- How do reported profit, calculated profit, and profit margin reconcile?

## Dataset at a glance

- Grain: one source flight record.
- Period: 2024-01-01 to 2024-12-31.
- Records: 7,974.
- Routes and destinations: 30 each.
- Origin: DXB.
- Aircraft types: 6.
- Currency: USD, per the approved project business rule.
- Raw source: `airline_route_profitability.csv`.

The raw CSV is treated as immutable. Its recorded SHA-256 is `ca2b563840c3c8aa374e28c9535ee57a6952a0a5ec0a815de6c75143d9333abb`.

## Short portfolio project description

Built a validated Power BI route-profitability analysis for a 2024, 7,974-flight airline dataset. Reconciled $2.371 billion in revenue, $1.796 billion in cost, and $575.481 million in reported profit, with exact route, date, aircraft, and cost-component controls. The project demonstrates governed KPI design, star-schema modelling, data-quality controls, dashboard implementation, accessibility, and transparent interpretation boundaries.

## Detailed portfolio case study

### Business problem

A route portfolio team needs to distinguish financially strong routes from loss-making routes and understand the contribution of passengers, capacity, aircraft, season, demand, and cost components. The supplied one-year, single-origin dataset does not establish causal drivers or support route-entry and exit decisions, but it can support descriptive investigation and portfolio-level reconciliation.

### Approach

- Replaced an ambiguous legacy model with `DimDate`, `DimRoute`, `DimAircraft`, `DimCostComponent`, `FactFlight`, and `FactFlightCost`.
- Added canonical DAX measures for revenue, cost, reported profit, profit margin, passengers, capacity, weighted load factor, data coverage, and reconciliation checks.
- Preserved 111,636 flight-component observations in `FactFlightCost`, including null catering and handling amounts.
- Tested whole-model and representative date, route, aircraft, and cost-component contexts in Power BI Desktop.
- Added alt text to all 174 visual objects and completed logical keyboard traversal checks across all six pages.
- Documented the source, cleaning rules, KPI definitions, limitations, refresh process, and verification evidence.

### Verified outcomes

- 7,974 flight records across 366 dates and 30 routes.
- $2,371,756,240.42 total revenue.
- $1,796,275,579.39 total cost.
- $575,480,660.99 reported profit.
- 24.263904% exact profit margin, displayed as 24.26%.
- 2,031,928 passengers against 2,534,142 capacity.
- 80.182089% weighted load factor.
- 521 flights with at least one missing cost component.
- 265 missing catering and 256 missing handling values preserved as null.

These values describe the supplied dataset. They are not realized growth, savings, or commercial impact.


## Documentation

- [Data quality report](docs/data_quality_report.md)
- [Data dictionary](docs/data_dictionary.md)
- [Cleaning and star-schema plan](docs/cleaning_and_star_schema_plan.md)
- [KPI catalogue](docs/kpi_catalog.md)
- [Refresh runbook](docs/refresh_runbook.md)
- [Validation log](docs/validation_log.md)
- [Limitations and decision boundaries](docs/limitations.md)
- [Career and recruitment positioning](docs/career_positioning.md)
- [Hiring manager assessment](docs/hiring_manager_assessment.md)

## Portfolio quality standards

- Every headline KPI is validated against source controls before publication.
- Source nulls remain null; missing monetary values are never converted to zero without an approved business rule.
- Reported profit is the headline profit measure. Revenue less total cost is retained as a reconciliation.
- Weighted load factor and average source-reported load factor are separate metrics and are labelled accordingly.
- No load-factor target or benchmark is approved; the report must not imply one.
- Observed cost components must not be presented as a complete explanation of total cost where component values are missing.
