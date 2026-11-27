# Power BI Refresh Runbook

## Purpose

This runbook refreshes the project without modifying the immutable raw CSV or committing a developer-specific absolute path.

## Prerequisites

- Power BI Desktop compatible with the PBIP project.
- A local copy of `airline_route_profitability.csv`.
- Write access to the local project workspace.
- A Python environment with `pandas==3.0.1` if the data-quality profile will be re-run.

## Safe local parameter configuration

1. Copy `local.settings.template.json` to `local.settings.json`. The latter is ignored by Git.
2. Set `rawDataFilePath` to the full path of your local `airline_route_profitability.csv`.
3. Run:

   ```powershell
   .\scripts\set_local_source_path.ps1
   ```

4. Open `Airline Revenue & Route Profitability.pbip` in Power BI Desktop and refresh.
5. Confirm the path points to the intended immutable source file.

The checked-in parameter should not contain a personal path. Before committing the project definition, restore the portable blank value:

```powershell
.\scripts\set_local_source_path.ps1 -Reset
```

If PowerShell execution policy blocks either project script, do not weaken or bypass the policy. Use an approved execution environment or have the project administrator perform the script step, then verify the source parameter is blank before release.

## Refresh sequence

1. Refresh `Raw_AirlineRouteProfitability` and confirm the CSV headers are promoted unchanged.
2. Refresh `Stg_AirlineFlight` and check typed columns, `Route_Key`, and `Flight_Instance_Key`.
3. Refresh terminal audit queries:
   - `Audit_FlightKey`
   - `Audit_MissingFinancialValues`
   - `Audit_Reconciliations`
   - `Audit_DimensionUniqueness`
4. Refresh model tables.
5. Confirm `FactFlightCost` contains one row for each flight-component pair, including null amounts. For the supplied snapshot, expect 111,636 rows (7,974 flights × 14 components).
6. Re-run the Python profiler:

   ```powershell
   python scripts/profile_data_quality.py
   ```

7. Complete the checks in [validation_log.md](validation_log.md).

## Required post-refresh controls

| Control | Expected result |
| --- | --- |
| Raw SHA-256 | `ca2b563840c3c8aa374e28c9535ee57a6952a0a5ec0a815de6c75143d9333abb` for the supplied source snapshot. |
| Fact rows | 7,974. |
| Routes and destinations | 30 each. |
| Total revenue | $2,371,756,240.42. |
| Total cost | $1,796,275,579.39. |
| Reported profit | $575,480,660.99. |
| Weighted load factor | 80.182089%. |
| Missing ancillary/catering/handling | 271 / 265 / 256. |
| Missing cost-component flights | 521. |
| `FactFlightCost` rows | 111,636, including 265 missing catering and 256 missing handling amounts. |

## Required filter tests

After each model refresh, test the following before publishing:

1. A single month filters `FactFlight` directly and produces source-reconcilable results.
2. A single route filters revenue, total cost, reported profit, passengers, and cost components consistently.
3. A single aircraft type filters both flight and cost facts.
4. A selected cost component changes observed-component analysis without changing the definition of total source cost.
5. Flights with missing components remain distinguishable from genuine zero costs.
6. A loss-making route can be identified without adding an unapproved margin threshold.
7. The weighted-load-factor visual has no target line unless an approved benchmark has been documented.

`DimDate` is tagged as the production time dimension and automatic date/time is disabled in the source definition. In Power BI Desktop, confirm `DimDate[Date]` is recognised as the date column and verify its unique, contiguous dates before publication.

## Failure handling and rollback

- If a refresh produces an unexpected record count, key failure, or material reconciliation variance, do not publish or overwrite the validated report state.
- Capture the error and filter context in the validation log.
- Restore the last validated project definition through version control once it is established.
- Never resolve a refresh error by editing the raw CSV or replacing a null financial value with zero.
