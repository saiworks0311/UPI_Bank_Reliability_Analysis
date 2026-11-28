# Analysis Decisions

Choices a reviewer should be able to challenge. Each states what was chosen and why.

| # | Decision | Reason | Effect if changed |
|---|---|---|---|
| 1 | Use **TD%** (not BD%) as the reliability signal | TD comes from bank or network systems; BD is mostly customer-side. Some BD codes are bank-induced, so BD is not purely customer behaviour | Using BD would mix customer behaviour with bank reliability |
| 2 | Estimated failed = **volume x TD% / 100** | Bank tables give volume and rate only; TD% is rounded to 2 decimals, so counts are approximate | Rounding error is small at system level and larger for tiny banks |
| 3 | System-wide rate is **volume-weighted** (sum of failed / sum of volume) | A simple average lets a tiny bank count as much as SBI (e.g. Jan 2022: 2.05% simple vs 1.07% weighted) | Simple average overstates the system TD rate |
| 4 | Exclude `UNIDENTIFIED` rows from per-bank analysis, keep them in system totals | They are real transactions but cannot be attributed (under 0.3% of monthly volume) | Including them would attach another bank's numbers to the wrong name |
| 5 | **Threshold 1% TD** as the benchmark | NPCI's published TD target | A looser threshold would shrink the fix-first list |
| 6 | **Recent window = Dec 2023 to Nov 2024; early window = 2022** | 12 months each smooths single-month spikes | Shorter windows are noisier |
| 7 | Minimum **6 months** in a window to compare a bank, **12 months** to label chronic or spike | Banks drop in and out of the top 50 | Lower minimums add banks with thin evidence |
| 8 | "Worst 5" for concentration means the **5 banks with the most estimated failures** | The business question asks how many failed transactions; rate and count give different lists | Ranking by rate would list small banks |
| 9 | Report two concentration figures: monthly top-5 (about 60% average, 43% to 80%) and a fixed top-5 over 35 months (53.6%) | They answer different questions; the fixed set cannot match a best-fit-each-month set | Mixing them would overstate or understate concentration |
| 10 | Chronic proposal: at least 75% of months above 1% **and** weighted TD of at least 2% (35-month view) | Separates persistent from one-off problems | Scorecard tiers use the recent window instead |
| 11 | Scorecard tiers: 1 Fix first (recent TD at least 1% and at least 20 Mn failed), 2 High rate small volume, 3 Low rate high volume (at least 40 Mn failed), 4 OK | Descriptive labels; thresholds are judgement calls | Moving 20 Mn to 40 Mn would drop IDBI, Bank of Maharashtra, J&K and Indian Overseas out of tier 1 |
| 12 | **Fix-first ranking uses avoidable failures** = failed minus 1% of volume (floored at 0) | One number that combines rate and volume with one assumption, no cutoffs | Illustrative of scale, not a forecast |
| 13 | Remitter vs beneficiary compared on **system-wide weighted TD** | Beneficiary volume is 91% to 97% of remitter volume; the two lists are not identical | Assumes TD means the same on both sides |
| 14 | Do not trend beneficiary **Approved %** across months | Its definition differs between months (deemed approved inside or outside it) | TD% is unaffected by this |
| 15 | Name merges only with evidence (no overlap, continuous coverage, smooth volume); similar names alone are not merged | Merging separate banks is worse than leaving two spellings | See `cleaning_log.md` rules 9, 14, 15 |
| 16 | Tri O Tech Solutions kept as published | Raw file shows 100% approval and 0% TD for nearly every month; excluding it would be an unexplained edit, but it is not a reliability benchmark | Effect on system TD under 0.5% of volume |
| 17 | Dashboard: month slicer defaults to Nov 2024; page 3 is remitter only | Latest month is the natural league-table view; fix-first data is remitter-side | Page 3 does not respond to the side slicer |

## Not done (scope)

- UPI apps file not analysed: no bank column, so it cannot be joined to bank tables.
- Causes of declines cannot be tested with this data (no response codes, no app or region breakdown).
- Paytm Payments Bank's exit from the list (after Mar 2024 on the beneficiary side) is noted but not explained.
