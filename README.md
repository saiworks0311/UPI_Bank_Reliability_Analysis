# UPI Bank Reliability Analysis

Which UPI remitter banks have the worst technical decline (TD) rates relative to their volume, has that improved over time, and how many failed transactions does it represent?

**Audience:** a product or risk head at a payments company.
**Tools:** PostgreSQL, Python (Pandas, Matplotlib), Power BI, Git.
**Period:** Jan 2022 to Nov 2024 (35 months), top-50 banks per month.

## Key findings

| # | Finding | Business implication |
|---|---|---|
| 1 | System-wide weighted TD fell from **1.45% (2022)** to **1.01% (2023)** to **0.60% (2024, Jan to Nov)** while monthly volume grew about **3.3x** (4,927 to 16,220 Mn) | Reliability improved at scale; focus on remaining pockets |
| 2 | Estimated failures grew only about 1.4x (52.9 to 75.9 Mn a month). The system was above NPCI's 1% TD target in 12/12 months in 2022, 5/12 in 2023, 1/11 in 2024 | Failure rate, not just count, is the right yardstick |
| 3 | About **200 Mn failed transactions** in the last 12 months sit above a 1% TD target (about 19% of ~1,044 Mn). **India Post Payment Bank, Central Bank of India and Baroda U.P. Bank** account for about 117 Mn (58%) | A short fix-first list covers most of the opportunity |
| 4 | **SBI** produced about 248 Mn estimated failures (24%) at only 0.555% TD (down from 2.05% in 2022); six low-rate, high-volume banks produced 49% of the total | Rate rankings alone mislead; large banks need a separate programme |
| 5 | Monthly top-5 failure contributors produce about 60% of failures on average and **73 to 80%** in spike months | Spikes are bank-driven; bank-level alerting would catch most |
| 6 | Remitter-side TD is higher than beneficiary-side TD in **all 35 months** (about 2.6 to 2.8x) and spikes hit both sides together | Start with remitter side; shared causes likely, not identifiable here |

Full write-up: [`reports/executive_memo.md`](reports/executive_memo.md)

![System TD vs volume](reports/figures/system_td_vs_volume.png)
![Where to fix first](reports/figures/fix_first_excess_failures.png)

Dashboard: `powerbi/UPI_Bank_Reliability_Dashboard.pbix`, 3 pages in Power BI Desktop: (1) system trend with a Remitter/Beneficiary slicer, (2) bank league table with month and side slicers, (3) top offenders and improvers (remitter side). Optional colour theme: `powerbi/UPI_Midnight_Theme.json`. Screenshots in `powerbi/screenshots/`.

## Data

| File | Contents |
|---|---|
| `combined_RemitterBanks_data.csv` | Monthly volume (Mn), approved %, BD %, TD %, debit reversal data per remitter bank |
| `combined_BeneficiaryBanks_data.csv` | Monthly volume, approved %, BD %, TD %, deemed approved % per beneficiary bank |
| `combined_UPI_apps_data.csv` | Monthly volume and value per UPI app (context only, not used in the bank analysis) |

**Original source:** National Payments Corporation of India (NPCI), UPI ecosystem statistics. *[Add the exact page or compiled source you downloaded from, and its access terms, before publishing.]*

Raw files are kept untouched in `data/raw/`.

## Key terms (plain language)

- **Remitter bank:** the payer's bank, which debits the account. **Beneficiary bank:** the receiver's bank, which credits it.
- **Technical decline (TD):** declined because of technical shortcomings such as connectivity problems or switch unavailability. **Business decline (BD):** declined because of a business decision or customer-side condition such as a wrong PIN or limit. NPCI defines both on its Declined (BD/TD) and Uptime statistics page. Some BD codes are bank-induced, so BD is not purely customer behaviour.
- **Deemed approved:** NPCI's state for a transaction whose outcome is unclear (for example a timeout); the beneficiary bank must reconcile it later. In the beneficiary file it appears as a separate bucket in some months and is already inside Approved % in others (see cleaning rule 12).
- **Debit reversal:** returning a debit when the payer's account was debited but the payment did not complete. Not used in the TD analysis.
- **PSP / TPAP:** the payment service provider or third-party app (for example Google Pay, PhonePe) that sits between the payer and the bank. App traffic can influence a bank's numbers, but the bank tables here have no app breakdown.

## Method

1. **Clean** (`notebooks/`, `data/processed/`): fix headers, convert percentages, build dates, standardise bank names, flag problem rows. Every rule is in [`reports/cleaning_log.md`](reports/cleaning_log.md).
2. **Store and analyse** (`sql/`): PostgreSQL tables and views. Estimated failed = volume x TD% / 100; monthly RANK and LAG; volume-weighted system TD; concentration of failures; chronic vs spike profile; remitter vs beneficiary; scorecard.
3. **Deep-dive** (`scripts/make_charts.py`): reproduces the SQL totals in Python (cross-check) and builds the memo charts.
4. **Dashboard** (`powerbi/`): three pages.
5. **Memo** (`reports/executive_memo.md`).

Analysis choices (thresholds, windows, minimum months) are in [`reports/analysis_decisions.md`](reports/analysis_decisions.md).

## Limitations

- **Top-50 banks only.** 59 remitter names fill the 1,750 monthly slots, so banks drop in and out; trends are strongest for banks present all 35 months.
- **Aggregate monthly data:** no region, merchant or app breakdown per bank.
- **Volume, not value:** the bank tables have no rupee amounts.
- **Estimates:** failed counts are volume x rounded TD%.
- **Association, not cause:** a technical decline can originate in NPCI's systems or the payment app, so findings are "associated with" a bank.
- **Data quality:** 4 source rows had a bank name inconsistent with their volume and are excluded from per-bank analysis; one beneficiary row has Approved % above 100; one entity (Tri O Tech Solutions) reports 100% approval and 0% TD in almost every month in the source itself. All are flagged, not edited.

## How to reproduce

1. Create a Python environment and run `pip install -r requirements.txt`.
2. Put the raw CSVs in `data/raw/` and run `notebooks/01_cleaning.ipynb` to create `data/processed/`.
3. In PostgreSQL create a database named `upi_reliability`, run `sql/01_create_tables.sql`, then import the two processed CSVs into `remitter_clean` and `beneficiary_clean` (pgAdmin: right-click the table, Import/Export Data, Header on).
4. Run `sql/02_load_and_validate.sql` (expect 1,750 rows and 35 months per table), then `03_analysis.sql`, `04_scorecard.sql` and `05_powerbi_exports.sql`.
5. Run `notebooks/02_deep_dive.ipynb` (or `python scripts/make_charts.py` from the project root) to cross-check the SQL totals and rebuild the charts.
6. Open `powerbi/UPI_Bank_Reliability_Dashboard.pbix` in Power BI Desktop. It contains the data model; the source files are in `data/powerbi/`.

## Author

Sai Divyashree.B, Bengaluru. Data Analyst portfolio project.
