# Career & Recruitment Positioning

## Professional GitHub repository name

**Route Profitability Decision Intelligence**

Alternative: **Airline Route Profitability: 2024 Decision Analysis**

The name emphasizes the business decision and analytical outcome rather than the Power BI technology.

## Repository description

Analyses a 2024 airline flight portfolio to reconcile revenue, cost, profit, passengers, capacity, and route profitability; documents star-schema design, governed KPIs, data-quality findings, Power BI implementation, validation evidence, and decision limitations.

## GitHub topics

- `power-bi`
- `business-intelligence`
- `route-profitability`
- `airline-analytics`
- `data-quality`
- `financial-analytics`
- `decision-intelligence`
- `dax`
- `power-query`
- `python`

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

## LinkedIn project description

**Route Profitability Decision Intelligence | Power BI, DAX, Power Query**

Developed an evidence-led airline route-profitability dashboard using a 2024 flight-level dataset. Built a direct star schema, reconciled financial and operational KPIs, preserved null cost-component records, tested representative Desktop filter contexts, and documented limitations for decision use.

Verified whole-model results include $575.48M reported profit, 24.26% profit margin, 30 routes, 7,974 flights, and 80.18% weighted load factor. The project is deliberately limited to descriptive and diagnostic analysis: the source has no targets, forecasts, route economics, or operational delays, so route exits and commercial interventions require additional evidence.

## LinkedIn project launch post

I completed a Power BI portfolio project on airline route profitability.

The project started with a business question: which routes and operating contexts deserve further financial investigation in the supplied 2024 flight portfolio?

I built a direct star schema, governed DAX measures, and a six-page report for route, financial, passenger, fleet, and data-quality analysis. The project reconciled $575.48M of reported profit and 24.26% profit margin, while preserving 521 flights with missing cost-component values.

Key project principles:

- Use source-reconciled measures rather than visual-level calculations.
- Preserve nulls instead of converting missing costs to zero.
- Separate weighted load factor from average reported load factor.
- Distinguish observed findings from causal claims.
- Document what the data cannot support.

The repository includes the PBIP project, source profile, data dictionary, KPI catalogue, refresh runbook, validation log, limitations, and supporting documentation.

## CV bullets

1. Built a six-page Power BI route-profitability solution from 7,974 flight records, using a direct star schema and governed DAX measures to reconcile $2.372B revenue, $1.796B cost, and $575.481M reported profit.

2. Designed portable Power Query transformations and a 111,636-row flight-cost fact while preserving null catering and handling values and validating missing-component coverage.

3. Reconciled exact profit margin, 366 contiguous dates, 30 route categories, representative route and aircraft filter contexts, and 174 visual alt-text descriptions in Power BI Desktop.

4. Documented data-quality limitations, KPI formulas, refresh procedures, interpretive boundaries, and a release-ready validation log.

5. Produced accessible, navigable report pages with synchronized route filters and logical keyboard traversal, while recording remaining mobile and performance verification gaps.

## 30-second interview elevator pitch

I built a route-profitability decision intelligence project using a 2024 airline flight dataset. It uses a star schema and governed DAX measures to reconcile financial and operational KPIs across dates, routes, aircraft, and cost components. It shows $575.48 million in reported profit and a 24.26 percent profit margin, but I was careful not to turn those numbers into unsupported growth or cost-saving claims. The project also demonstrates that I think about data quality, interpretation boundaries, refresh reproducibility, and who can use the analysis.

## Two-minute interview explanation

The project began with the business question of where a route portfolio appears profitable or loss-making and where further investigation is justified. The source contains 7,974 flight records at a flight-level grain, with 2024 dates, 30 routes, and an origin of DXB.

I first profiled the source and identified missing cost-component values, reconciliation differences, duplicate records, date quality, and the grain of `FactFlight`. I then designed a direct star schema with `DimDate`, `DimRoute`, `DimAircraft`, and `DimCostComponent` filtering fact and cost facts. I used DAX for portfolio KPIs and ratio-of-totals calculations, while the cost fact preserved every flight-component pair, including nulls.

I tested the model in Power BI Desktop against source controls. The model reconciles to $575.48066099 million in reported profit, 24.263904 percent profit margin, 80.182089 percent weighted load factor, and 2,031,928 passengers. I also checked representative month, route, aircraft, and missing-component contexts.

The output is not a causal or route-exit recommendation. The dataset has no booking behavior, fare class, competition, route distance, budgets, forecasts, targets, or operational reliability fields. Loss-making routes are therefore prompts for investigation. The portfolio demonstrates both technical and decision-quality maturity: it has a defensible model and clear limitations, rather than overclaiming a business impact.

## STAR interview response

**Situation:** The airline portfolio extract contained 7,974 flight records and mixed descriptive fields, financial fields, route identifiers, capacity, and nullable cost components. A prior report structure did not provide enough confidence that the model, null handling, and profit definitions were decision-ready.

**Task:** Build a reproducible route-profitability analysis that preserves source truth, reconciles portfolio KPIs, and distinguishes observed financial results from unsupported route recommendations.

**Action:** I profiled the source, implemented a star schema and conformed route/date/aircraft/cost-component dimensions, created governed DAX measures, constructed `FactFlightCost` at 111,636 flight-component rows, and preserved missing cost components as null. I reconciled whole-model and filtered contexts in Power BI Desktop, added alt text and logical tab traversal, and recorded evidence and limitations in Markdown documentation.

**Result:** The project reconciles to $2.371756 billion in revenue, $1.796276 billion in cost, $575.480661 million in reported profit, and 24.263904 percent profit margin. It also identifies 521 flights with missing cost components without presenting the $2.590243 million reconciliation residual as missing-cost value.

**Learning:** A credible analytics project requires explicit decision boundaries. One year of historical descriptive data can support route investigation, but it cannot justify route exits, causal explanations, or commercial impact estimates without additional evidence.

## Role fit

- **Strongest evidence:** Business Intelligence Analyst, Senior Data Analyst, Business Operations Analyst, Commercial Analyst, and Strategy & Performance Analyst.
- **Moderate evidence:** Analytics Consultant and Financial Analytics Analyst, provided the role emphasizes descriptive and reconciliation analysis rather than forecasting or optimization.
- **Not currently demonstrated:** Production data science, predictive modeling, machine learning engineering, experimentation, optimization, or prescriptive automation.
- No current job-description text was provided, so competency alignment should be tested against a specific vacancy before use in applications.
