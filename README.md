# UPI Bank Reliability Analysis


![Python](https://img.shields.io/badge/Python-Pandas%20%7C%20Matplotlib-3776AB?style=flat-square)
![Database](https://img.shields.io/badge/PostgreSQL-SQL%20Views-336791?style=flat-square)
![BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?style=flat-square&logoColor=black)

## 2. Project Overview

UPI Bank Reliability Analysis evaluates monthly bank-wise technical decline (TD) rates across the top-50 remitter and beneficiary banks in India's Unified Payments Interface (UPI) ecosystem from January 2022 to November 2024 (35 months).

A technical decline occurs when a payment attempt fails due to bank or network infrastructure issues (such as connectivity timeouts or switch unavailability) rather than customer-side causes like an incorrect PIN. Because UPI operates at billions of transactions per month, even small percentage-point increases in TD translate into tens of millions of failed payments. Payments product teams, bank risk/operations teams, and ecosystem analysts can use this analysis to separate chronic reliability issues from short-lived spikes and prioritize remediation where it removes the most failed transactions.

## 3. Business Problem

As UPI transaction volume scaled rapidly between 2022 and 2024, headline system averages can mask bank-level bottlenecks. Ranking banks purely by raw TD percentage highlights small banks with modest volume, while ranking solely by total failure count highlights the largest banks even when their rates are already low.

This project answers four operational questions:
1. Has overall UPI technical reliability improved or degraded while monthly volume scaled?
2. Are severe system-wide failure months caused by broad ecosystem slowdowns or concentrated spikes at a handful of banks?
3. Which banks represent the largest avoidable failure volume above NPCI's 1% TD target?
4. How does remitter-side (payer bank) reliability compare with beneficiary-side (receiver bank) reliability over time?

## 4. Project Objectives

- Clean, standardize, and audit raw monthly NPCI bank-wise CSV exports without altering source files.
- Resolve bank naming inconsistencies and flag anomalous duplicate bank-month rows transparently.
- Build a validated PostgreSQL analytical layer using views, window functions (`RANK`, `LAG`), and volume-weighted aggregations.
- Cross-check SQL outputs independently in Python and generate executive-ready charts.
- Deliver a 3-page Power BI dashboard and a concise executive decision memo identifying a prioritized "fix-first" bank list.

## 5. Dataset Information

| File | Location | Verified Dimensions | Description |
| --- | --- | --- | --- |
| `combined_RemitterBanks_data.csv` | `data/raw/` | 1,750 rows, 9 cols | Monthly top-50 remitter banks (Jan 2022 – Nov 2024): volume (Mn), Approved %, BD %, TD %, debit reversal count (Mn), debit reversal success % |
| `combined_BeneficiaryBanks_data.csv` | `data/raw/` | 1,750 rows, 10 cols | Monthly top-50 beneficiary banks (Jan 2022 – Nov 2024): volume (Mn), Approved %, BD %, TD %, Deemed Approved % |
| `combined_UPI_apps_data.csv` | `data/raw/` | 2,425 rows, 11 cols | Monthly UPI app volume (Mn) and value (Cr) for context only; excluded from bank-level joins because it lacks a bank column |
| `remitter_clean.csv` | `data/processed/` | 1,750 rows, 12 cols | Cleaned remitter table with standardized names, `date`, and `data_flag` |
| `beneficiary_clean.csv` | `data/processed/` | 1,750 rows, 12 cols | Cleaned beneficiary table with `approved_includes_deemed` regime flag and `data_flag` |
| `bank_month.csv` | `data/powerbi/` | 3,496 rows, 7 cols | Combined Power BI export (`Remitter` + `Beneficiary`, excluding 4 unidentified duplicate rows) |
| `fix_first.csv` | `data/powerbi/` | 51 rows, 9 cols | Remitter scorecard and avoidable-failure ranking (Dec 2023 – Nov 2024) |

- **Source:** National Payments Corporation of India (NPCI) monthly UPI ecosystem statistics. Exact download URL and access terms are noted as a placeholder in the original README and should be added before public redistribution.
- **Data Limitations:** Covers top-50 banks per month only (59 distinct remitter names and 61 beneficiary names across 1,750 monthly slots); contains aggregate monthly totals with no rupee value, response-code cause, merchant, region, or app-per-bank breakdown; failed counts are estimated from rounded TD percentages (`volume_mn * td_pct / 100`).

## 6. Technology Stack

| Category | Tools | Purpose |
| --- | --- | --- |
| Programming | Python 3, Jupyter Notebook | Raw file profiling, data cleaning, SQL cross-checking, chart generation |
| Database | PostgreSQL | Table DDL with uniqueness constraints, load validation, analytical views |
| Data Processing | `pandas`, `numpy` | Whitespace stripping, percentage parsing, bank name standardization, flagging |
| Analytics | SQL (CTEs, `RANK`, `LAG`, `FILTER`) | Volume-weighted TD%, concentration ratios, bank scorecards, fix-first ranking |
| Visualization | Power BI Desktop, `matplotlib` | 3-page interactive dashboard (`UPI_Midnight_Theme.json`) and memo figures |
| Automation / AI | Not applicable | Not used in this project |

## 7. Project Workflow / Methodology

1. **Raw Inspection & Cleaning (`notebooks/01_cleaning.ipynb`)**: Strip hidden tab/whitespace characters in headers, parse percentages, construct `month_date`, apply documented bank-name merges, isolate mismatched duplicate rows as `UNIDENTIFIED`, add `approved_includes_deemed`, and save cleaned CSVs to `data/processed/`.
2. **Database Loading & Integrity Checks (`sql/01_create_tables.sql`, `sql/02_load_and_validate.sql`)**: Create `remitter_clean` and `beneficiary_clean` with `UNIQUE (bank, month_date)` constraints, import cleaned CSVs, and verify row counts (1,750 rows and 35 months per table) and flag counts.
3. **Analytical Modelling (`sql/03_analysis.sql`, `sql/04_scorecard.sql`)**: Create SQL views (`v_remitter_bank`, `v_beneficiary_bank`, `v_scorecard`, `v_fix_first`) computing estimated failed volume, monthly rank, lag changes, system volume-weighted TD%, failure concentration, and excess failures above 1%.
4. **Power BI Export & Python Cross-Check (`sql/05_powerbi_exports.sql`, `notebooks/02_deep_dive.ipynb`, `scripts/make_charts.py`)**: Export `bank_month.csv` and `fix_first.csv`, independently recompute system TD and fix-first totals in Python, and generate memo figures.
5. **Visualization & Executive Reporting (`powerbi/`, `reports/`)**: Build a 3-page Power BI dashboard and document findings, trade-offs, and recommendations in `reports/executive_memo.md`, `reports/cleaning_log.md`, and `reports/analysis_decisions.md`.

```mermaid
flowchart LR
    A[Raw NPCI CSVs] --> B[Python Cleaning<br/>01_cleaning.ipynb]
    B --> C[Processed CSVs]
    C --> D[PostgreSQL<br/>Validation & Views]
    D --> E[Power BI Exports<br/>bank_month & fix_first]
    D --> F[Python Cross-Check<br/>make_charts.py]
    E --> G[Power BI Dashboard<br/>3 Pages]
    F --> H[Executive Memo<br/>& Figures]
```

## 8. Data Analysis and Technical Implementation

- **Data Cleaning & Auditability (`reports/cleaning_log.md`):**
  - Merged 3 non-overlapping bank spelling variants (`The South Indian Bank Limited` -> `South Indian Bank`, `The Jammu And Kashmir Bank` -> `Jammu and Kashmir Bank`, `The Cosmos Co-Operative Bank Ltd` -> `Cosmos Bank`) while keeping `bank_raw` and setting `name_standardised`.
  - Kept `Sarva UP Gramin Bank` and `Sarva Haryana Gramin Bank` separate because similar names across different states do not prove identity.
  - Relabeled 4 mismatched bank-month duplicate rows (`HDFC` Dec 2023 and Jun 2024, `AU Small Finance Bank` Jul 2024 on remitter; `YES Bank` Oct 2022 on beneficiary) as `UNIDENTIFIED (labelled <name>)`—excluded from per-bank views (resulting in `3,496` rows in `bank_month.csv` instead of `3,500`) while kept in system totals (<0.3% of monthly volume).
  - Left 13 undefined `Debit Reversal Success %` blanks as `NaN` and flagged percentage-sum anomalies (e.g., Tamilnad Mercantile Bank Sep 2024 Approved % = `124.22%`) without mutating published TD% values.
  - Preserved Tri O Tech Solutions as published (`100.00%` Approved, `0.00%` TD in 17 of 18 months; ~607 Mn recent volume) and documented it as non-comparable to typical banks.
- **SQL Analytical Layer:**
  - Enforced `UNIQUE (bank, month_date)` on both tables to catch duplicate regressions.
  - Computed `est_failed_mn = volume_mn * td_pct / 100` and volume-weighted system TD% (`SUM(est_failed_mn) / SUM(volume_mn)`) to prevent tiny banks from distorting averages.
  - Ranked banks per side and month using `RANK() OVER (PARTITION BY side, month_date ORDER BY td_pct DESC)` in `sql/05_powerbi_exports.sql`.
  - Classified banks in `v_scorecard` and `v_fix_first` using excess failures above 1% TD over the recent 12-month window (Dec 2023 – Nov 2024, minimum 6 months present) compared against 2022.
- **Dashboard & Theme:**
  - Built 3 Power BI pages: (1) System trend with Remitter/Beneficiary slicer, (2) Bank league table defaulting to Nov 2024, and (3) Remitter-side top offenders and improvers using `powerbi/UPI_Midnight_Theme.json`.

## 9. Key Findings and Insights

All metrics below are drawn from `reports/executive_memo.md` and cross-checked against `data/powerbi/fix_first.csv`.

1. **System reliability improved substantially during rapid growth.** Volume-weighted TD% declined from `1.449%` (2022) to `1.014%` (2023) to `0.597%` (Jan–Nov 2024), even as monthly volume grew ~3.3x (`4,927 Mn` to `16,220 Mn`). Months above 1% dropped from 12/12 (2022) to 5/12 (2023) to 1/11 (2024).
2. **Failure spikes are heavily concentrated.** Worst months were Jun 2022 (`2.31%`) and Feb 2023 (`2.17%`, `174 Mn` estimated failures). In spike months, the top 5 failure contributors accounted for `73%–80%` of failures versus ~`60%` in a typical month (`53.6%` for a fixed top-5 set over 35 months).
3. **Avoidable failures concentrate in a short fix-first list.** Over Dec 2023 – Nov 2024 across 51 remitter banks (`~1,044 Mn` estimated failures), roughly `200 Mn` (`19%`) sit above NPCI's 1% TD target. The top 10 banks hold ~`86%` of avoidable failures, and the top 3 banks account for `117.0 Mn` (~`58%`):

| Rank | Bank | Recent Vol (Mn) | Est. Failed (Mn) | Recent TD% | 2022 TD% | Change (pp) | Excess >1% (Mn) | Tier |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| 1 | India Post Payment Bank | 3,903 | 93.2 | 2.387% | 5.260% | -2.873 | 54.2 | 1 Fix first |
| 2 | Central Bank of India | 2,459 | 56.9 | 2.315% | 4.195% | -1.880 | 32.3 | 1 Fix first |
| 3 | Baroda U.P. Bank | 286 | 33.4 | 11.678% | 9.001% | +2.677 | 30.5 | 1 Fix first |
| 4 | Jammu and Kashmir Bank | 744 | 20.5 | 2.755% | 4.082% | -1.327 | 13.1 | 1 Fix first |
| 5 | Indian Overseas Bank | 2,391 | 35.6 | 1.487% | 1.217% | +0.271 | 11.7 | 1 Fix first |

4. **Volume vs. rate creates two distinct remediation tracks.** SBI generated ~`248 Mn` estimated failures (~`24%` of total) despite a low `0.555%` TD rate (down from `2.05%` in 2022). Six low-rate, high-volume banks accounted for ~`49%` of total failures.
5. **Remitter TD consistently exceeds beneficiary TD.** Remitter TD was `2.6x–2.8x` higher than beneficiary TD across all 35 months (monthly-rate yearly averages: `1.44%` vs `0.51%` in 2022; `0.61%` vs `0.23%` in 2024), with spikes occurring simultaneously on both sides.

## 10. Dashboard / Application Preview

### Analytical Figures

![System TD vs Volume](reports/figures/system_td_vs_volume.png)

![Fix-First Excess Failures](reports/figures/fix_first_excess_failures.png)

### Power BI Dashboard Screenshots

![Power BI Page 1](powerbi/screenshots/Screenshot%202026-11-28%20214632.png)

![Power BI Page 2](powerbi/screenshots/Screenshot%202026-11-28%20214642.png)

![Power BI Page 3](powerbi/screenshots/Screenshot%202026-11-28%20214652.png)

### Key Deliverables & Quick Links

| Deliverable | File |
| --- | --- |
| Power BI Dashboard | [`powerbi/UPI_Bank_Reliability_Dashboard.pbix`](powerbi/UPI_Bank_Reliability_Dashboard.pbix) |
| Power BI Theme | [`powerbi/UPI_Midnight_Theme.json`](powerbi/UPI_Midnight_Theme.json) |
| Executive Decision Memo | [`reports/executive_memo.md`](reports/executive_memo.md) |
| Cleaning & Audit Log | [`reports/cleaning_log.md`](reports/cleaning_log.md) |
| Analysis Decisions | [`reports/analysis_decisions.md`](reports/analysis_decisions.md) |
| SQL Views & Scorecard | [`sql/03_analysis.sql`](sql/03_analysis.sql) · [`sql/04_scorecard.sql`](sql/04_scorecard.sql) · [`sql/05_powerbi_exports.sql`](sql/05_powerbi_exports.sql) |
| Notebooks & Script | [`notebooks/01_cleaning.ipynb`](notebooks/01_cleaning.ipynb) · [`notebooks/02_deep_dive.ipynb`](notebooks/02_deep_dive.ipynb) · [`scripts/make_charts.py`](scripts/make_charts.py) |

## 11. Business Recommendations / Practical Applications

The following recommendations are operational proposals derived from the verified findings above (not confirmed causal diagnoses):

1. **Prioritize targeted remediation at the top three excess-failure banks:** Work with India Post Payment Bank, Central Bank of India, and Baroda U.P. Bank toward the 1% TD benchmark (associated with ~`117 Mn` avoidable failures/year in the illustrative scenario).
2. **Deploy bank-level incident alerting:** Trigger operational alerts when a bank's monthly TD exceeds 1% or when the top 5 contributors exceed ~75% of monthly failures (threshold based on observed spike months and requires calibration).
3. **Run a separate track for high-volume, low-rate banks:** Engage major banks where even a 0.1 percentage-point reduction materially lowers total failed attempts.
4. **Collect granular diagnostic data:** Obtain response-code breakdowns, app-level splits, and transaction values to distinguish bank-internal issues from NPCI switch or payment-app causes.

## 12. Project Structure

```text
UPI_Bank_Reliability_Analysis/
├── data/
│   ├── raw/                        # Original NPCI CSV files (untouched)
│   ├── processed/                  # Cleaned remitter and beneficiary CSVs
│   └── powerbi/                    # Exported bank_month.csv and fix_first.csv
├── notebooks/
│   ├── 01_cleaning.ipynb           # Raw audit, cleaning rules, validation
│   └── 02_deep_dive.ipynb          # Python SQL cross-check and chart export
├── powerbi/
│   ├── UPI_Bank_Reliability_Dashboard.pbix
│   ├── UPI_Midnight_Theme.json
│   └── screenshots/                # 3 dashboard page screenshots
├── reports/
│   ├── analysis_decisions.md       # 17 documented analytical choices & trade-offs
│   ├── cleaning_log.md             # 17 cleaning rules & unresolved anomalies
│   ├── executive_memo.md           # Decision memo and recommendations
│   └── figures/                    # Memo PNG charts
├── scripts/
│   └── make_charts.py              # Standalone chart rebuild & cross-check
├── sql/
│   ├── 01_create_tables.sql        # PostgreSQL DDL with UNIQUE constraints
│   ├── 02_load_and_validate.sql    # Post-load reconciliation queries
│   ├── 03_analysis.sql             # Remitter/beneficiary views & concentration
│   ├── 04_scorecard.sql            # Scorecard tiers & fix-first ranking views
│   └── 05_powerbi_exports.sql      # Queries generating Power BI CSVs
├── requirements.txt
└── README.md
```

## 13. How to Run the Project

### Prerequisites
- Python 3.x with Jupyter
- PostgreSQL (and pgAdmin or `psql`)
- Power BI Desktop (to open `.pbix`)

### Setup & Execution
1. Install Python dependencies:
   ```bash
   pip install -r requirements.txt
   ```
   (Pinned versions in `requirements.txt`: `pandas==3.1.1`, `numpy==2.4.6`, `matplotlib==3.11.2`, `ipykernel`, `jupyter`.)
2. Run `notebooks/01_cleaning.ipynb` from `notebooks/` to regenerate `data/processed/remitter_clean.csv` and `data/processed/beneficiary_clean.csv` from `data/raw/`.
3. Create a PostgreSQL database named `upi_reliability` and execute `sql/01_create_tables.sql`.
4. Import the two cleaned CSVs into `remitter_clean` and `beneficiary_clean` (with headers enabled).
5. Run SQL scripts in order: `02_load_and_validate.sql` (expect `1,750` rows and `35` months per table; `59` remitter banks, `61` beneficiary banks), `03_analysis.sql`, `04_scorecard.sql`, and `05_powerbi_exports.sql`.
6. From the repository root, cross-check totals and regenerate memo charts:
   ```bash
   python scripts/make_charts.py
   ```
   (or run `notebooks/02_deep_dive.ipynb`).
7. Open `powerbi/UPI_Bank_Reliability_Dashboard.pbix` in Power BI Desktop (sourced from `data/powerbi/`).

No API keys or `.env` files are required for this project.

## 14. Challenges and Key Design Decisions

- **Volume-weighted vs. simple-average TD%:** A simple average treats small banks equally with SBI (e.g., Jan 2022: `2.05%` simple vs. `1.07%` weighted). Using volume-weighted TD% prevents distortion.
- **Approved % regime shift on beneficiary data:** In 19 of 35 months (Aug–Sep 2022 and Jul 2023–Nov 2024), Approved % already includes Deemed Approved %. Adding `approved_includes_deemed` prevents misleading trend comparisons across regimes.
- **Conservative entity resolution:** Duplicate bank-month labels were quarantined as `UNIDENTIFIED` rather than summed or averaged, and similar-sounding regional banks were kept separate without volume continuity evidence.
- **Dual reporting of concentration:** Both dynamic monthly top-5 (`~60%` average, `43%–80%` range) and fixed 35-month top-5 (`53.6%`) shares are tracked because they answer different operational questions.
- **Documented author discrepancy:** `reports/executive_memo.md` currently lists `From: Ravi Kumar Naik`, whereas the repository README attributes the project to Sai Divyashree.B.

## 15. Limitations and Future Improvements

### Current Limitations
- Top-50 bank selection causes banks to enter and exit across months, weakening multi-year trends for smaller banks.
- Aggregate monthly data only (no rupee value, app, merchant, or response-code breakdowns).
- Failed transaction counts are estimates based on rounded 2-decimal TD percentages.
- Findings represent statistical association, not proven root-cause attribution.
- Exact NPCI source URL and license terms are not yet recorded in the repository.

### Future Improvements
- Add exact NPCI source citation, access date, and terms of use.
- Rename Power BI screenshots from timestamp names to descriptive filenames (e.g., `page1_system_trend.png`).
- Reconcile the `From:` line in `reports/executive_memo.md` with the repository author attribution.
- Incorporate response-code or app-level uptime data if published to distinguish bank vs. network/app declines.

## 16. Skills Demonstrated

- Data quality auditing, anomaly flagging, and reproducible ETL logging
- Python data wrangling (`pandas`, `numpy`) and publication-ready charting (`matplotlib`)
- PostgreSQL schema constraints, validation checks, CTEs, and window functions (`RANK`, `LAG`)
- Independent SQL-to-Python numerical reconciliation
- Power BI star/analytical table consumption, custom JSON theming, and interactive dashboarding
- Analytical decision documentation and executive memo writing

## 17. Author

**Sai Divyashree.B**  
GitHub: [https://github.com/saiworks0311](https://github.com/saiworks0311)
