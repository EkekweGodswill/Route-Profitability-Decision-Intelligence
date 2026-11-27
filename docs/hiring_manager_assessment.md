# Hiring Manager Assessment

## Overall assessment

**Final verified score: 68/100**

**Band: Intermediate / Above average, not yet professional publication-ready**

The score reflects completed source, model, KPI, Desktop reconciliation, report-interaction, alt-text, and tab-order work. It does not award points for the skipped visual-density/performance assessment, unverified mobile layouts, missing production README story, incomplete analytical enhancements, or rendered Desktop checks that were not performed.

## 10-second first impression

**Assessment: Mixed**

The title and repository should lead with route-profitability decisions, not with “Power BI dashboard.” The current README has a clear purpose and source context, but it is too technical in some sections and still needs verified headline findings near the top. A recruiter should see the business question, 2024 scope, 7,974 flights, route portfolio, and principal financial metrics without first reading model implementation details.

## 30-second business credibility

**Assessment: Stronger than average**

Relevant evidence includes:

- $2,371,756,240.42 total revenue.
- $1,796,275,579.39 total cost.
- $575,480,660.99 reported profit.
- 24.263904% profit margin.
- 30 routes and 7,974 flights.
- Explicit limits on route-entry, exit, pricing, and causal claims.

The financial evidence is credible because it was reconciled against the source and in representative Desktop contexts. It does not demonstrate that management should act without additional route economics, forecasts, capacity costs, competitors, or multi-period evidence.

## Two-minute analytical credibility

**Assessment: Professional model foundation with incomplete executive interpretation**

Completed technical strengths include:

- Direct star schema.
- Separate flight and flight-component facts.
- One active date dimension.
- Conformed route, aircraft, and cost-component dimensions.
- Canonical measures rather than visual-level calculation.
- Exact profit-margin governance.
- Preserved null cost-component rows.
- 366 contiguous dates and 30 route categories verified in Desktop.
- 111,636 cost-fact rows verified in Desktop.
- Source and model reconciliation controls.

The assessment is held back by missing:

- Three-to-five structured, evidence-based executive findings.
- Diagnostic variance or route Pareto analysis.
- Strategic recommendations and impact-versus-effort prioritization.
- A complete final dashboard redesign and executive narrative.
- Full runtime and mobile verification.
- A publication-ready README with the requested recruiter structure.

## Detailed review scorecard

| Dimension | Weight | Score | Evidence and rationale |
| --- | ---: | ---: | --- |
| Business problem and relevance | 15 | 10 | Route-profitability is relevant, but the README and supporting docs do not yet define a complete stakeholder/decision framework. |
| Strategic insights and recommendations | 20 | 7 | Verified metrics exist, but evidence-based recommendations and decision priorities are incomplete. |
| Analytical depth and methodology | 15 | 9 | Strong reconciliation and dimensional analysis; limited diagnostic depth and no justified predictive work. |
| Technical implementation | 10 | 8 | Star schema and canonical measures are strong; local runtime, mobile, and full visual validation remain incomplete. |
| Dashboard and visual storytelling | 15 | 8 | Six pages and accessibility checks exist; executive information hierarchy and redesign evidence are incomplete. |
| Data quality and reliability | 10 | 8 | Profiling and reconciliations are strong; mobile and performance gaps do not invalidate model data. |
| Documentation and reproducibility | 10 | 7 | Validation, refresh, and data documentation are substantial; README and reproduction workflow need final tightening. |
| Professional presentation | 5 | 3 | Repository presentation is credible, but public recruitment assets and final verification have not been fully completed. |
| **Total** | **100** | **68** | **Intermediate / Above average** |

## Would the candidate be shortlisted?

**Conditional yes for a junior or intermediate Business Intelligence Analyst role; no for senior or data-science roles based on this project alone.**

The candidate should be shortlisted when the role emphasizes Power BI, financial reconciliation, dimensional modelling, DAX, Power Query, data-quality controls, and transparent documentation.

The candidate should not be preferred over stronger competitors for an Analytics Manager, Senior Data Scientist, Forecasting, optimization, or predictive-ML role based on this project alone. The project contains no validated predictive model and should not be presented as evidence of machine-learning competence.

## Evidence supporting a shortlist

- Strong source and financial reconciliation controls.
- Actual 111,636-row cost fact with null preservation.
- Verified 366-date date dimension and 30 route categories.
- Exact profit-margin calculation using a governed ratio.
- Accessibility alt text and keyboard traversal.
- Clear limitations and no unsupported causal or commercial impact claims.
- Portable local source parameter and reproducible refresh instructions.
- Direct star schema rather than a single fact-table dashboard.

## What would prevent a recommendation

- The README does not yet present a complete decision-oriented executive story.
- Missing 3–5 strongest findings with comparison baselines and management actions.
- Visual-density, runtime performance, and mobile layouts are incomplete or skipped.
- The rendered 85% load-factor target removal and cost-residual card label were not verified.
- No executive recommendations, roadmap, or transparent scenario model.
- No screenshot or dashboard preview with verified repository paths.
- No current GitHub job-description comparison because no job description was supplied.
- Current performance timing evidence is limited to a single Route-page run and cannot establish a bottleneck.

## Interview questions

1. Why did you use a separate `FactFlightCost` fact at 111,636 rows instead of keeping component columns in `FactFlight`?
2. How does `FactFlightCost` preserve missing component values, and why can’t missing values be converted to zero?
3. Why is `Profit Margin` calculated as reported profit divided by revenue instead of averaging the source percentage?
4. How did you resolve the $0.04 difference between source reported profit and revenue less total cost?
5. Why is weighted load factor different from average reported load factor?
6. How does `DimDate` filter both facts, and why is automatic date/time disabled?
7. What cardinality and cross-filter behavior should exist in this star schema?
8. How would you test a month, route, aircraft, and missing-cost-component filter context?
9. Why can the $2,590,242.90 cost reconciliation residual not be described as missing cost?
10. What does the $111,971,303.55 total cost on missing-component flights represent?
11. Why can’t a loss-making route be recommended for exit from this dataset alone?
12. Which variables are missing that prevent causal route-profitability analysis?
13. How would you distinguish correlation from contribution in a route analysis?
14. What additional data would enable forecasting or route-entry optimization?
15. What public-verification and publication gates remain before you would call this recruitment-ready?

## Additional work that would significantly improve competitiveness

### Critical

- Complete a one-page, recruiter-readable README with verified headline findings and dashboard screenshots.
- Resolve the mobile, rendered gauge, rendered cost-residual, and remaining visual/performance checks or retain prominent limitations.
- Remove the developer-specific local source path and verify the portable refresh procedure.
- Complete the pre-publication repository, dependency, link, and secret audit.

### High priority

- Produce 3–5 structured findings with numerical baselines, business implications, actions, and confidence levels.
- Add a route-level Pareto or contribution analysis and identify loss-making routes only as investigation candidates.
- Add an executive KPI and decision framework.
- Develop route, fleet, and cost-component diagnostic pages or adjust existing pages to support decisions.
- Run a small reproducible validation suite on refresh and source reconciliation.

### Medium priority

- Add a clean dashboard wireframe and redesign the page hierarchy around decisions.
- Add transparent methodology and analytical-decision documentation.
- Create a screenshot-based README preview for the actual report.
- Add a project case study and implementation roadmap.

### Optional

- Add justified descriptive forecasting or regression only after multi-period or route-level time-series data is available.
- Consider optimization only after network, constraints, fares, distance, fuel, and capacity economics are supplied.
- Add automated Power BI testing only if stable CI or a supported Desktop environment is available.

## Differentiation from typical beginner portfolios

- Preserves raw data and explicitly documents the difference between source, staged, model-ready, and publication assets.
- Uses a reconciled star schema rather than dashboard-only visuals.
- Distinguishes weighted load factor from average reported load factor.
- Rejects unsupported 85% and low-margin thresholds.
- Documents 111,636 cost-fact rows and missing values.
- Records exact reconciliation evidence, not only visual appearance.
- States decision boundaries for route exits and causal claims.

## Remaining tutorial or academic assignment signals

- The README still contains substantial technical implementation detail before a complete executive business narrative.
- A set of report pages has not yet been converted into a decision workflow.
- The project lacks 3–5 prioritized business findings and recommendations.
- It does not yet include a public dashboard preview and complete reproduction evidence.
- Performance testing is partial and mobile verification is incomplete.
- No validated advanced analytical model is included; this is appropriate until additional data and a clear prediction decision are available.

## Score required for higher bands

Before assigning a professional score:

- Complete final README and screenshot publication.
- Verify or explicitly freeze the mobile and runtime limitations.
- Complete rendered Desktop checks for the gauge and cost-residual card.
- Produce evidence-based executive findings and recommendations.
- Complete repository reproduction and secret/path checks.
- Confirm the refresh against the blank portable source parameter.

With those gates completed and no unsupported claims introduced, the project could reasonably move into the 80–89 band. It could reach 90 or higher only with stronger diagnostic or decision-support depth, completed across multi-period or better-operational data, and validated executive insights.
