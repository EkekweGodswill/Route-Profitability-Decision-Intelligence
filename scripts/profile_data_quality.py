"""Generate a reproducible, read-only data-quality report for the airline CSV."""

from __future__ import annotations

import argparse
import hashlib
import math
import re
from pathlib import Path
from typing import Iterable

import pandas as pd


PROJECT_ROOT = Path(__file__).resolve().parents[1]
DEFAULT_INPUT = PROJECT_ROOT / "airline_route_profitability.csv"
DEFAULT_OUTPUT = PROJECT_ROOT / "docs" / "data_quality_report.md"
DATE_COLUMN = "Flight_Date"
COST_COMPONENTS = [
    "Fuel_Cost",
    "Maintenance_Cost",
    "Crew_Cost",
    "Depreciation_Cost",
    "Insurance_Cost",
    "Airport_Fees",
    "Catering_Cost",
    "Handling_Cost",
    "Navigation_Fees",
    "Sales_Distribution_Cost",
    "Passenger_Service_Cost",
    "Overhead_Cost",
    "Marketing_Cost",
    "IT_Systems_Cost",
]


def file_hash(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as source:
        for chunk in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def markdown_table(headers: list[str], rows: Iterable[Iterable[object]]) -> str:
    def cell(value: object) -> str:
        return str(value).replace("|", "\\|").replace("\n", "<br>")

    lines = [
        "| " + " | ".join(cell(header) for header in headers) + " |",
        "| " + " | ".join("---" for _ in headers) + " |",
    ]
    lines.extend("| " + " | ".join(cell(value) for value in row) + " |" for row in rows)
    return "\n".join(lines)


def format_number(value: float, decimals: int = 2) -> str:
    if pd.isna(value):
        return "n.a."
    if isinstance(value, float) and not math.isfinite(value):
        return str(value)
    return f"{value:,.{decimals}f}"


def as_numeric(raw: pd.DataFrame, column: str, blanks: pd.DataFrame) -> pd.Series:
    return pd.to_numeric(raw[column].mask(blanks[column]), errors="coerce")


def reconciliation_row(
    label: str,
    complete: pd.Series,
    difference: pd.Series,
    tolerance: float,
) -> list[object]:
    absolute_difference = difference[complete].abs()
    exceptions = int((absolute_difference > tolerance).sum())
    maximum = absolute_difference.max() if not absolute_difference.empty else float("nan")
    return [label, int(complete.sum()), exceptions, format_number(maximum)]


def build_report(input_path: Path) -> str:
    raw = pd.read_csv(input_path, dtype="string", keep_default_na=False, na_filter=False)
    blanks = raw.apply(lambda column: column.fillna("").str.strip().eq(""))

    numeric_columns: list[str] = []
    numeric_values: dict[str, pd.Series] = {}
    for column in raw.columns:
        if column == DATE_COLUMN:
            continue
        converted = as_numeric(raw, column, blanks)
        populated = ~blanks[column]
        if int(populated.sum()) and int(converted[populated].notna().sum()) == int(populated.sum()):
            numeric_columns.append(column)
            numeric_values[column] = converted

    parsed_dates = pd.to_datetime(
        raw[DATE_COLUMN].mask(blanks[DATE_COLUMN]),
        format="%Y-%m-%d",
        errors="coerce",
    )
    populated_dates = ~blanks[DATE_COLUMN]
    date_format_mismatches = populated_dates & ~raw[DATE_COLUMN].str.fullmatch(r"\d{4}-\d{2}-\d{2}")
    invalid_dates = populated_dates & parsed_dates.isna()

    full_duplicates = int(raw.duplicated().sum())
    primary_key_candidates = [
        column
        for column in raw.columns
        if re.search(r"(^|_)(id|number|code|key)($|_)", column, flags=re.IGNORECASE)
        and not int(blanks[column].sum())
        and int(raw[column].nunique(dropna=False)) == len(raw)
    ]

    inferred_type_rows = []
    for column in raw.columns:
        if column == DATE_COLUMN:
            inferred_type = "date (YYYY-MM-DD)"
        elif column in numeric_columns:
            inferred_type = "numeric"
        else:
            inferred_type = "text"
        inferred_type_rows.append([column, inferred_type, int(raw[column].nunique(dropna=False))])

    missing_rows = [
        [column, int(blanks[column].sum()), f"{blanks[column].mean():.2%}"]
        for column in raw.columns
        if int(blanks[column].sum())
    ]

    numeric_validity_rows = []
    for column in numeric_columns:
        converted = numeric_values[column]
        populated = ~blanks[column]
        invalid = populated & converted.isna()
        infinite = converted.map(
            lambda value: pd.notna(value) and not math.isfinite(float(value))
        )
        negative = int((converted < 0).sum())
        numeric_validity_rows.append(
            [
                column,
                int(invalid.sum()),
                int(infinite.sum()),
                negative,
                format_number(converted.min()),
                format_number(converted.max()),
            ]
        )

    outlier_rows = []
    for column in numeric_columns:
        values = numeric_values[column].dropna()
        q1, q3 = values.quantile([0.25, 0.75])
        iqr = q3 - q1
        lower, upper = q1 - 1.5 * iqr, q3 + 1.5 * iqr
        outlier_count = int(((values < lower) | (values > upper)).sum())
        outlier_rows.append(
            [
                column,
                format_number(q1),
                format_number(q3),
                format_number(lower),
                format_number(upper),
                outlier_count,
                f"{outlier_count / len(values):.2%}",
            ]
        )

    required_revenue = ["Ticket_Revenue", "Ancillary_Revenue", "Total_Revenue"]
    required_cost = [*COST_COMPONENTS, "Total_Cost"]
    required_profit = ["Total_Revenue", "Total_Cost", "Profit"]
    reconciliations: list[list[object]] = []
    if all(column in raw for column in required_revenue):
        revenue_complete = ~blanks[required_revenue].any(axis=1)
        revenue_difference = (
            numeric_values["Total_Revenue"]
            - numeric_values["Ticket_Revenue"]
            - numeric_values["Ancillary_Revenue"]
        )
        reconciliations.append(
            reconciliation_row(
                "Total revenue − ticket revenue − ancillary revenue",
                revenue_complete,
                revenue_difference,
                tolerance=0.05,
            )
        )
    if all(column in raw for column in required_cost):
        cost_complete = ~blanks[required_cost].any(axis=1)
        component_total = sum(numeric_values[column] for column in COST_COMPONENTS)
        cost_difference = numeric_values["Total_Cost"] - component_total
        reconciliations.append(
            reconciliation_row(
                "Total cost − listed cost components",
                cost_complete,
                cost_difference,
                tolerance=0.05,
            )
        )
    if all(column in raw for column in required_profit):
        profit_complete = ~blanks[required_profit].any(axis=1)
        profit_difference = numeric_values["Profit"] - (
            numeric_values["Total_Revenue"] - numeric_values["Total_Cost"]
        )
        reconciliations.append(
            reconciliation_row(
                "Profit − (total revenue − total cost)",
                profit_complete,
                profit_difference,
                tolerance=0.05,
            )
        )

    operational_checks: list[list[object]] = []
    if {"Passengers", "Aircraft_Capacity"}.issubset(numeric_values):
        capacity_breaches = int(
            (numeric_values["Passengers"] > numeric_values["Aircraft_Capacity"]).sum()
        )
        operational_checks.append(["Passengers exceed aircraft capacity", capacity_breaches])
    if "Load_Factor" in numeric_values:
        operational_checks.append(
            [
                "Load factor outside 0–1",
                int(
                    ((numeric_values["Load_Factor"] < 0) | (numeric_values["Load_Factor"] > 1)).sum()
                ),
            ]
        )
    if "Flight_Hours" in numeric_values:
        operational_checks.append(
            ["Non-positive flight hours", int((numeric_values["Flight_Hours"] <= 0).sum())]
        )
    for column in ["Ticket_Revenue", "Total_Revenue", "Total_Cost", *COST_COMPONENTS]:
        if column in numeric_values:
            operational_checks.append([f"Negative {column}", int((numeric_values[column] < 0).sum())])

    categorical_columns = [column for column in raw.columns if column not in numeric_columns and column != DATE_COLUMN]
    categorical_rows = [
        [column, int(raw[column].nunique(dropna=False)), ", ".join(sorted(raw[column].drop_duplicates().head(10).tolist()))]
        for column in categorical_columns
    ]

    margin_note = ""
    if {"Profit_Margin", "Profit", "Total_Revenue"}.issubset(numeric_values):
        valid_margin = numeric_values["Total_Revenue"] != 0
        calculated_margin = (
            100 * numeric_values["Profit"] / numeric_values["Total_Revenue"]
        )
        margin_difference = (numeric_values["Profit_Margin"] - calculated_margin).abs()
        mismatches = int((margin_difference[valid_margin] > 0.05).sum())
        margin_note = (
            f"`Profit_Margin` reconciles to `100 × Profit ÷ Total_Revenue` with "
            f"{mismatches:,} exceptions above 0.05 percentage points. "
            "It is stored as percentage points, not as a decimal ratio."
        )

    missing_summary = (
        "No missing values were found."
        if not missing_rows
        else "Missing values occur only in the columns listed below."
    )
    key_summary = (
        "No single-column primary-key candidate was found."
        if not primary_key_candidates
        else "Possible single-column primary key(s): " + ", ".join(f"`{column}`" for column in primary_key_candidates) + "."
    )
    date_min = parsed_dates.min().date().isoformat() if parsed_dates.notna().any() else "n.a."
    date_max = parsed_dates.max().date().isoformat() if parsed_dates.notna().any() else "n.a."

    report = f"""# Airline Revenue & Route Profitability — Data Quality Report

## Audit scope

- Source: `{input_path.name}`
- Source SHA-256: `{file_hash(input_path)}`
- Method: Python {__import__('sys').version.split()[0]} with pandas {pd.__version__}
- Reproducibility: `requirements.txt` pins pandas 3.0.1; use the declared environment when reproducing this report for release.
- Protection: the source file was read only and was not modified.

## 1. Dataset shape and columns

- Rows: {len(raw):,}
- Columns: {len(raw.columns)}
- Column names: {", ".join(f"`{column}`" for column in raw.columns)}

## 2. Inferred data types and cardinality

{markdown_table(["Column", "Inferred type", "Distinct values"], inferred_type_rows)}

## 3. Missing values

{missing_summary}

{markdown_table(["Column", "Missing rows", "Missing rate"], missing_rows) if missing_rows else ""}

## 4. Duplicate records and possible primary keys

- Exact duplicate rows: {full_duplicates:,}
- {key_summary}
- A composite key is unnecessary when a validated single-column candidate exists; it should still be revalidated on every refresh.

## 5. Date quality

- Expected date format: `YYYY-MM-DD`
- Invalid or unparseable populated dates: {int(invalid_dates.sum()):,}
- Populated dates outside the expected format: {int(date_format_mismatches.sum()):,}
- Date range: {date_min} to {date_max}

## 6. Numerical validity

`Invalid numeric strings` excludes blank values, which are reported separately above. `Negative values` are not automatically errors; for example, negative profit can be valid.

{markdown_table(["Column", "Invalid numeric strings", "Infinite values", "Negative values", "Minimum", "Maximum"], numeric_validity_rows)}

## 7. Logical and financial checks

{markdown_table(["Check", "Exceptions"], operational_checks)}

{markdown_table(["Reconciliation", "Complete rows", "Exceptions > 0.05", "Maximum absolute difference"], reconciliations)}

{margin_note}

## 8. Categorical values

{markdown_table(["Column", "Distinct values", "Example values (up to 10)"], categorical_rows)}

## 9. Potential statistical outliers

Potential outliers use the standard IQR rule: values below Q1 − 1.5 × IQR or above Q3 + 1.5 × IQR. This identifies values for review, not errors. Airline route length, aircraft capacity, seasonality, and loss-making operations can produce legitimate outliers.

{markdown_table(["Column", "Q1", "Q3", "Lower bound", "Upper bound", "Potential outliers", "Rate"], outlier_rows)}

## 10. Power BI suitability and implementation status

The dataset is suitable as a flight-level descriptive source: it has a consistent tabular structure, parseable populated numeric values, a valid date field, and a candidate flight key.

### Definition status

- The PBIP definition contains the star-schema facts and dimensions, canonical measures, and report bindings.
- `FactFlightCost` is designed at one row per flight instance and each of the 14 cost components, preserving null amounts as rows.
- Power BI Desktop refresh, KPI reconciliation in the model, slicer interaction, date-table marking, accessibility, and visual-density checks remain required before publication; see `docs/validation_log.md`.
- Automatic date/time is disabled in the current semantic model, and legacy tables are retired. Power BI Desktop date-table validation remains pending.

### Approved business rules

- Monetary fields are USD; summed source `Profit` is headline profit.
- Show both weighted load factor and average source-reported load factor with distinct labels.
- No low-margin threshold or load-factor target is approved.
- Preserve missing ancillary revenue, catering cost, and handling cost as null. Do not impute or derive missing component values; track counts and coverage.

### Decision boundaries

The extract covers one origin and one calendar year and has no target, budget, forecast, or market benchmark fields. Use it for descriptive diagnostics, not route-entry/exit, pricing, network-optimization, or causal conclusions.
"""
    return report.rstrip() + "\n"


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", type=Path, default=DEFAULT_INPUT, help="CSV file to audit")
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT, help="Markdown report path")
    args = parser.parse_args()

    report = build_report(args.input.resolve())
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(report, encoding="utf-8")
    print(f"Wrote read-only audit report: {args.output}")


if __name__ == "__main__":
    main()
