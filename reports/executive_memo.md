# UPI Bank Reliability: Where Technical Declines Come From and What to Fix First

**To:** Head of Product / Risk, payments company
**From:** Ravi Kumar Naik
**Data:** NPCI bank-wise UPI statistics, top-50 remitter and beneficiary banks, Jan 2022 to Nov 2024
**Measure:** Technical decline (TD) rate, the share of attempts that fail because of bank or network systems, not customer causes such as a wrong PIN. Estimated failed transactions = volume x TD%.

## Bottom line

UPI got much more reliable while it scaled: the system-wide TD rate fell from 1.45% in 2022 to 0.60% in 2024 even though monthly volume grew about 3.3 times. What remains is concentrated. Three banks (India Post Payment Bank, Central Bank of India, Baroda U.P. Bank) account for about 58% of the roughly 200 Mn failed transactions a year that sit above NPCI's 1% TD target. The largest absolute failure count still comes from a bank with a low rate, so the work splits into two different jobs.

## What the data shows

1. **Reliability improved at scale.** Volume-weighted TD fell from 1.449% (2022) to 1.014% (2023) to 0.597% (Jan to Nov 2024). Monthly volume rose from 4,927 Mn to 16,220 Mn, but estimated monthly failures rose only from 52.9 Mn to 75.9 Mn. The system was above 1% in 12 of 12 months in 2022, 5 of 12 in 2023 and 1 of 11 in 2024. *Implication: the system-level problem is shrinking, so effort should go to the remaining pockets, not general campaigns.*

2. **Bad months are driven by a few banks.** The worst months were Jun 2022 (2.31%) and Feb 2023 (2.17%, 174 Mn failures, the largest of the period). In spike months the five biggest failure contributors produced 73% to 80% of failures, against about 60% in a typical month. *Implication: incidents show up in a handful of banks, so bank-level alerting would catch most of them.*

3. **About 200 Mn failures a year are avoidable at a 1% target.** In the last 12 months (Dec 2023 to Nov 2024), about 1,044 Mn failures were estimated across 51 banks; roughly 200 Mn (19%) is the excess over a 1% TD rate. India Post Payment Bank accounts for 54 Mn (TD 2.39%, down from 5.26% in 2022), Central Bank of India 32 Mn (2.31%, from 4.20%) and Baroda U.P. Bank 30 Mn (11.68% on small volume, up from 9.00% in 2022). The top 10 banks hold about 86% of the avoidable total. *Implication: a short, named fix-first list covers most of the opportunity.*

4. **The biggest absolute count is a low-rate bank.** SBI produced about 248 Mn estimated failures (about 24% of the total) at only 0.555%, and six low-rate, high-volume banks together produced about 49%. SBI has also improved sharply, from 2.05% TD in 2022 to 0.555%. *Implication: small rate improvements at the largest banks matter as much as remediation at weak ones. Rankings by rate alone point at small banks and are misleading.*

5. **The remitter side fails more often than the beneficiary side.** Remitter TD was higher than beneficiary TD in all 35 months, at roughly 2.6 to 2.8 times (yearly averages of monthly rates: 1.44% vs 0.51% in 2022, 0.61% vs 0.23% in 2024). Spikes hit both sides in the same months. *Implication: start with remitter-side work; simultaneous spikes suggest shared causes such as network or switch issues, which this data cannot identify.*

6. **Watch list.** Indian Overseas Bank (1.22% to 1.49%, 35.6 Mn failures), RBL (1.72% to 3.45%), J&K Bank (above 1% in 34 of 35 months, with a step up to over 5% from Jul 2024).

## Recommendations

1. **Open remediation with India Post Payment Bank, Central Bank of India and Baroda U.P. Bank**, with a target of reaching 1% TD. Reaching it would remove about 117 Mn failures a year at these three.
2. **Add monitoring at the bank level**: alert when a bank's monthly TD passes 1% or when the top five banks exceed about 75% of failures. The 75% line is a judgement based on spike months and should be tuned.
3. **Run a separate low-rate, high-volume programme** for the largest banks, where each 0.1 percentage point matters at their volume.
4. **Request richer data** (TD by response code, by payment app and by value) to tell bank causes from network or app causes.

## How far to trust this

- Top-50 banks only, so banks drop in and out of the list, and trends are strongest for banks present in all months. Aggregate monthly data only.
- Volume, not rupee value. Failed counts are estimates from rounded TD% and are indicative.
- A technical decline can start in NPCI's own systems or the payment app, so findings are *associated with* a bank, not *caused by* it. The "avoidable 200 Mn" figure illustrates scale and is not a forecast.
- Four rows in the source carried a bank name that did not match their volume; they were excluded from per-bank analysis (under 0.3% of monthly volume). One entity (Tri O Tech Solutions) reports 100% approval and 0% TD in 17 of 18 months in the source itself; it is kept as published, is under 0.5% of recent volume, and should not be read as a reliability benchmark.
- The 1% target is NPCI's published TD goal.
