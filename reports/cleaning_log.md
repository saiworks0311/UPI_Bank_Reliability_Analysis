# Cleaning Log

Every rule applied to the raw NPCI files. Raw files in `data/raw/` are never edited. Cleaned output goes to `data/processed/`. Each problem row is flagged in `data_flag` and the original bank spelling is kept in `bank_raw`.

| # | Rule | Evidence / reason |
|---|---|---|
| 1 | Dropped `Column 8` from the beneficiary file | Empty in all 1,750 rows (export artifact) |
| 2 | Stripped whitespace and tabs from column headers | Headers `BD %\t` and `\tTD%` contained hidden tab characters |
| 3 | Converted `-` in remitter debit reversal count to NaN (not 0) | One dash (Tri O Tech, Jul 2024) made the column text; a dash means "not reported", and 0 would claim no reversals |
| 4 | Dropped beneficiary `Sr.No.` | It is a within-month rank (1 to 50), restarting every month; derivable, so nothing is lost |
| 5 | Built a `date` / `month_date` column (first day of month) from Year and Month | Needed for time-series and window functions |
| 6 | Converted percentage text ("2.83%") to numbers stored as percentage points (2.83 = 2.83%) | Failed transactions = volume_mn x td_pct / 100 |
| 7 | Validated structure: 35 months (Jan 2022 to Nov 2024), exactly 50 rows per month, both files | 35 x 50 = 1,750 rows each |
| 8 | Left 13 blank `Debit Reversal Success %` values as NaN | 5 have a reversal count of 0 (0/0 is undefined); the rest are not reported. Not used in the TD analysis |
| 9 | Merged `The South Indian Bank Limited` into `South Indian Bank`, and `The Jammu And Kashmir Bank` into `Jammu and Kashmir Bank` | Zero overlapping months, each pair covers all 35 months together, volume continuous across the handover |
| 10 | Bank-month duplicates relabelled `UNIDENTIFIED (labelled <name>)`: remitter HDFC Dec 2023, HDFC Jun 2024, AU Small Finance Bank Jul 2024; beneficiary YES Bank Oct 2022 | Two rows under one label had very different volumes (e.g. HDFC 1,040.77 Mn vs 19.02 Mn). The largest row keeps the name; the other is another bank under a wrong label. Excluded from per-bank analysis, kept in system totals (under 0.3% of monthly volume). Not averaged or summed |
| 11 | Renamed columns to snake_case | Consistency |
| 12 | Added `approved_includes_deemed` (beneficiary) per month | In Aug to Sep 2022 and Jul 2023 to Nov 2024 (19 months), Approved + BD + TD is about 100 and Approved already includes deemed approved; in other months Deemed Approved is a separate bucket. Do not trend Approved % across the two regimes. TD% is unaffected |
| 13 | Standardised `Telangana grameena bank` to `Telangana Grameena Bank` | Casing |
| 14 | Kept `Sarva UP Gramin Bank` and `Sarva Haryana Gramin Bank` separate | Different states; similar names are not evidence of the same bank |
| 15 | Merged `The Cosmos Co-Operative Bank Ltd` into `Cosmos Bank` | No overlap, volume fits one series; moderate evidence (the spelling flips back the next month), flagged |
| 16 | Renamed rows carry flag `name_standardised`; `bank_raw` keeps the original | Reversible and auditable |
| 17 | PostgreSQL tables use `month_date` (not `date`) and `UNIQUE (bank, month_date)` | The constraint would reject any duplicate bank-month that slipped through |

## Anomalies flagged but not changed
- Tamilnad Mercantile Bank, Sep 2024 (beneficiary): Approved % = 124.22, impossible. TD% (0.29) left as published.
- Beneficiary percentage-sum exceptions: CITI Dec 2022, Karnataka Vikas Grameena Dec 2022 and Sep 2022, RBL Apr 2023, Fino Mar 2023.
- HDFC Debit Reversal Success % of 36.91% and 23.54% in Jun 2024 (outside the TD analysis).
- Tri O Tech Solutions (remitter): checked against the raw file. It is published as 100.00% approved, 0.00% BD and 0.00% TD in 17 of 18 months (99.80% approved, 0.20% BD, 0.00% TD in Jul 2024), so the 0.000% TD is as published and not a cleaning error. Kept as is; not comparable to normal banks; about 607 Mn of recent volume (under 0.5%), no effect on the fix-first ranking. On the beneficiary side the same entity shows ordinary values (TD 0.00% to 0.60%).
- Row order is sorted by volume in only 31 of 35 months, so all queries sort explicitly.

## Known data limits
Top-50 banks only (59 remitter names fill 1,750 slots, so banks drop in and out of the list); aggregate data only; volume, not value; failed counts are estimates from rounded TD%; TD can include NPCI-side causes, so findings are "associated with", not "caused by".
