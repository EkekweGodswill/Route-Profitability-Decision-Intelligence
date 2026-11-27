# Validation Log

## Status legend

- **Passed:** independently checked against the supplied source snapshot.
- **Pending:** requires a refresh, Power BI Desktop check, or report-visual check after model changes.
- **Not applicable:** the source cannot support the requested test.

## Source-profile controls

| Test | Expected result | Status | Evidence |
| --- | --- | --- | --- |
| Raw source integrity | SHA-256 `ca2b563840c3c8aa374e28c9535ee57a6952a0a5ec0a815de6c75143d9333abb`. | Passed | `data_quality_report.md` |
| Dataset shape | 7,974 rows and 33 columns. | Passed | `data_quality_report.md` |
| Duplicate records | 0 exact duplicate rows. | Passed | `data_quality_report.md` |
| Candidate key | `Flight_Number` is nonblank and unique in this snapshot. | Passed | `data_quality_report.md` |
| Date quality | 366 continuous dates from 2024-01-01 to 2024-12-31; no invalid populated dates. | Passed | `data_quality_report.md` |
| Revenue reconciliation | 7,703 complete rows; 0 exceptions above $0.05. | Passed | `data_quality_report.md` |
| Cost reconciliation | 7,453 complete rows; 0 exceptions above $0.05. | Passed | `data_quality_report.md` |
| Profit reconciliation | 7,974 rows; 0 exceptions above $0.05. | Passed | `data_quality_report.md` |

## Whole-model source controls

| KPI | Expected source value | Status |
| --- | ---: | --- |
| Total Revenue | $2,371,756,240.42 | Passed in source profile and Desktop model reconciliation on 2026-11-26. |
| Total Cost | $1,796,275,579.39 | Passed in source profile and Desktop model reconciliation on 2026-11-26. |
| Reported Profit | $575,480,660.99 | Passed in source profile and Desktop model reconciliation on 2026-11-26. |
| Calculated Profit | $575,480,661.03 | Passed in source profile and Desktop model reconciliation on 2026-11-26. |
| Profit reconciliation variance | -$0.04 | Passed in source profile and Desktop model reconciliation on 2026-11-26. |
| Total Passengers | 2,031,928 | Passed in source profile and Desktop model reconciliation on 2026-11-26. |
| Total Capacity | 2,534,142 | Passed in source profile and Desktop model reconciliation on 2026-11-26. |
| Weighted Load Factor | 80.182089% | Passed in source profile and Desktop model reconciliation on 2026-11-26; displayed as 80.18%. |
| Average Reported Load Factor | 80.156970% | Passed in source profile and Desktop model reconciliation on 2026-11-26; displayed as 80.16%. |
| Profit Margin | 24.263904% | Passed in source profile and exact Desktop measure reconciliation on 2026-11-26; report displays 24.26%. |
| Missing ancillary / catering / handling | 271 / 265 / 256 | Passed in source profile and Desktop model reconciliation on 2026-11-26. |
| Flights with missing cost components | 521 | Passed in source profile and Desktop model reconciliation on 2026-11-26. |
| Cost component data coverage | 93.4663% | Passed in source profile and Desktop model reconciliation on 2026-11-26; displayed as 93.47%. |

## Semantic-model and visual tests

| Test | Status | Required evidence before publication |
| --- | --- | --- |
| PBIP structural validation | Passed for local test configuration | Verified 2026-11-26: eight production tables, 13 expressions, and 175 visual definitions (174 actual visual objects plus one layout-only group) with no structural errors. User reported a successful rerun on 2026-11-27 using `scripts/validate_pbip_structure.ps1 -AllowLocalSourcePath`; detailed console output was not provided. |
| Power BI Desktop refresh smoke test | Passed | 2026-11-26: PBIP refreshed successfully and all seven production tables were visible. Exact whole-model controls and representative filter contexts were reconciled in Desktop; exact evidence is listed below and in the session validation record. |
| Portable local source parameter | Passed | `pRawDataFilePath` is blank in the committed PBIP. The ignored `local.settings.json` retains the developer-local path; run `scripts/set_local_source_path.ps1` to configure a local refresh and `scripts/set_local_source_path.ps1 -Reset` before sharing. |
| Cost fact preserves null component rows | Passed | User verified in Power BI Desktop on 2026-11-26: `FactFlightCost` contains 111,636 rows (7,974 flights × 14 components) and preserves 265 missing catering and 256 missing handling amounts. Screenshot evidence was supplied by the user and is not stored in the repository. |
| Unsupported load-factor target | Removed from report definition; Desktop review pending (user skipped rendered check on 2026-11-27) | No source or approved business benchmark supports the former 85% target. Static PBIR inspection found the `Passenger and Seat Capacity Analysis` gauge on `Passenger Trends & Insights` binds `Weighted Load Factor`, has a 0–1 axis, and has no target binding. The user skipped rendered Desktop confirmation. |
| Cost residual interpretation | PBIP definition reviewed; rendered Desktop check skipped by user on 2026-11-27 | `DAX_Measures[Cost Component Reconciliation Residual]` is total cost less observed cost components. The `About & Data Quality` visual binds this measure, and the KPI catalogue states the residual includes the effect of missing component values; it is not an estimate of their amount. The rendered card label remains unverified. |
| `DimDate` directly filters the flight fact | Passed | User verified in Power BI Desktop on 2026-11-26; January 2024 controls match source for flights, revenue, cost, reported profit, passengers, and capacity. |
| `DimDate` production date configuration | Passed | User verified in Power BI Desktop on 2026-11-26: `DimDate[Date]` is recognised and contains 366 unique, contiguous dates. The definition tags `DimDate` as Time and disables automatic date/time. |
| `DimRoute` uses source `Route_Category` | Passed | User verified all 30 route categories in Power BI Desktop on 2026-11-26. |
| Flight and cost facts share conformed dimensions | Passed for tested contexts | User verified date, route, aircraft, and cost-component filters in Desktop on 2026-11-26, including the `DXB-BKK` route and `Airbus A320` aircraft controls. |
| Canonical DAX measures return source controls | Passed for documented controls | User verified whole-model financial, operations, data-quality, and exact Profit Margin controls in Desktop on 2026-11-26. Representative month, route, aircraft, and cost-component contexts also reconciled to source. |
| Report visuals use governed measures | Passed structurally and by Desktop spot checks | Visual bindings no longer reference legacy entities. Remaining aggregations only support Top N ordering of observed cost components; key page visuals were checked in Desktop. |
| Five-page visual interaction test | Passed | 2026-11-17: one slicer was tested on each principal report page after the PBIP was saved. Every tested visual responded to its page filter context. |
| Navigation and filter persistence work | Passed | 2026-11-26: the replacement `Overview` action on `Route Performance Analysis` navigates successfully. A synchronized `DimRoute[Route]` slicer is visible on `Airline Business Overview` and `Route Performance Analysis`; DXB-BKK filtered Overview to about $94.96M revenue, and DXB-CAI filtered Overview reported profit to about -$8.19M. |
| Accessibility and visual-density review | Alt text and tab-order checks passed; static geometry review completed; mobile review and runtime performance remain pending | 2026-11-26: all 174 visual objects have alt text (none missing or over 250 characters); one representative chart description was confirmed visible in Desktop. Keyboard traversal was confirmed logical on all six report pages. Four standalone decorative shapes were removed from tab order and saved; the Overview shape was already excluded, and the About page has no shape. On 2026-11-27, a user screenshot showed existing items on the Overview phone canvas (including navigation/title elements and slicers), but did not establish that the full analytical set is arranged or saved. The user asked to skip further Overview mobile-layout work for now. Static PBIR geometry review counted 34, 34, 32, 4, 36, and 34 visual objects across the six pages. Apparent overlaps are mostly layered headings, navigation, and backgrounds. A Route-page screenshot shows the `Route Ranking View[View]` control in the header area of the `Route Profit Ranking` clustered bar chart; it does not visibly obscure the bars. On 2026-11-27, the user started Performance Analyzer recording and refreshed the Route page. The `Route Profit Ranking` breakdown showed 4,171 ms total (427 ms DAX query, 2 ms visual display, 3,742 ms Other); `Reported Profit` showed 3,525 ms total (173 ms DAX query, 3 ms visual display, 3,349 ms Other); and `Profit Driver Explorer` showed 4,159 ms total (385 ms DAX query, 1 ms visual display, 3,773 ms Other). The same capture showed `Revenue v Cost by Route` at 4,187 ms (360 ms DAX query, 2 ms visual display, 3,825 ms Other), `Route Profitability vs Load Factor` at 3,197 ms (258 ms DAX query, 4 ms visual display, 2,935 ms Other), and `Route Profit View` at 3,884 ms (274 ms DAX query, 2 ms visual display, 3,608 ms Other). A Card visual showed 3,719 ms total (212 ms DAX query, 3 ms visual display, 3,503 ms Other); its displayed components sum to 3,718 ms, 1 ms below the displayed total. These are single-run results; the high Other component has no established cause. The user explicitly skipped further visual-density and runtime-performance work on 2026-11-27; remaining Route visuals and other report pages are untested. |

## Sign-off rule

Do not label the report complete or decision-ready until all semantic-model and visual tests above have passed, or the remaining limitation is stated prominently in the report and README.
