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

## Model status

The project uses a PBIP structure so the report and semantic model can be reviewed in source form. A parameterised raw query, typed staging query, and source-quality audit queries are present. The target model is a direct star schema:

```text
DimDate       -> FactFlight <- DimRoute
                     ^
                     |------ DimAircraft

DimDate       -> FactFlightCost <- DimRoute
                     ^                  ^
                     |------ DimAircraft  |------ DimCostComponent
```

The production star schema, canonical DAX measures, direct report bindings, and an About & Data Quality page are implemented in the PBIP definition. The shareable PBIP source parameter is blank; use ignored `local.settings.json` and `scripts/set_local_source_path.ps1` to configure a local refresh. The structural validator currently checks eight model-table objects, 13 expressions, and 174 visual definitions.

As of 2026-11-26, Desktop refresh, whole-model KPI reconciliation (including exact Profit Margin), representative date/route/aircraft/cost-component filter tests, `FactFlightCost` grain and null preservation, the 366-day `DimDate`, all 30 source route categories, the Overview navigation action, and synchronized `DimRoute[Route]` slicers were verified. Evidence includes user-provided Power BI Desktop screenshots; see [docs/validation_log.md](docs/validation_log.md). The structural PBIP validator reported eight model-table objects, 13 expressions, and 175 visual definitions (174 visual objects plus one layout-only group). Manual accessibility checks confirm page alternate names, overview KPI labels, keyboard focus on route/navigation controls, and readable key text.

The listed model, refresh, KPI, and filter-context checks have been completed in Power BI Desktop. Accessibility checks confirmed descriptions on all 174 visual objects and logical keyboard traversal on all six pages. A static geometry review is recorded, but a full visual-density and runtime-performance assessment was not completed; the user chose to skip the remainder of that review. The Overview phone canvas contains some items, but a complete, saved mobile arrangement has not been verified, and other pages' mobile layouts have not been reviewed. Do not describe the report as fully mobile- or performance-validated. Desktop verification of the removed load-factor target and renamed cost residual interpretation also remains pending. See [docs/validation_log.md](docs/validation_log.md) for evidence and limitations. `DimDate` is the production date dimension, automatic date/time is disabled, and the legacy model has been retired from the source definition.

## Project structure

```text
airline_route_profitability.csv                         Immutable raw source
Airline Revenue & Route Profitability.pbip              Power BI project entry point
Airline Revenue & Route Profitability.Report/           Report definition
Airline Revenue & Route Profitability.SemanticModel/    Semantic-model definition
scripts/profile_data_quality.py                          Reproducible, read-only profiler
docs/                                                    Data, model, KPI, validation, and refresh documentation
```

## Reproduce the data-quality profile

1. Create and activate a Python 3.12 environment.
2. Install the declared dependency:

   ```powershell
   pip install -r requirements.txt
   ```

3. Run the read-only profile:

   ```powershell
   python scripts/profile_data_quality.py
   ```

The script reads the raw CSV and writes the documented profile to `docs/data_quality_report.md`. It does not modify the source CSV.

## Refresh the Power BI project

1. Open `Airline Revenue & Route Profitability.pbip` in Power BI Desktop.
2. Copy `local.settings.template.json` to ignored `local.settings.json`, set the local raw-data path, then run `scripts/set_local_source_path.ps1`.
3. Refresh the staging and model queries.
4. Run the source controls in [docs/validation_log.md](docs/validation_log.md).
5. Test date, route, aircraft, demand, and cost-component slicers before relying on visuals.

Do not commit a personal absolute file path. Run `scripts/set_local_source_path.ps1 -Reset` before committing. The detailed, safe procedure is in [docs/refresh_runbook.md](docs/refresh_runbook.md).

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
