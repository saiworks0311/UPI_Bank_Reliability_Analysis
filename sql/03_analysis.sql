-- Analysis goals 1 to 6: failed transactions, RANK and LAG, system TD, concentration, chronic vs spike, early vs recent, remitter vs beneficiary
-- Run in order. v_remitter_bank and v_beneficiary_bank exclude UNIDENTIFIED rows.

-- Goal 1: estimated failed transactions per bank (view, then top 10 by total failures)
CREATE OR REPLACE VIEW v_remitter_bank AS
SELECT bank,
       month_date,
       volume_mn,
       td_pct,
       ROUND(volume_mn * td_pct / 100, 3) AS est_failed_mn
FROM remitter_clean
WHERE bank NOT LIKE 'UNIDENTIFIED%';

SELECT bank,
       COUNT(*)                                          AS months,
       ROUND(SUM(volume_mn), 1)                          AS total_volume_mn,
       ROUND(SUM(est_failed_mn), 2)                      AS total_est_failed_mn,
       ROUND(100.0 * SUM(est_failed_mn) / SUM(volume_mn), 3) AS weighted_td_pct,
       ROUND(AVG(td_pct), 3)                             AS simple_avg_td_pct
FROM v_remitter_bank
GROUP BY bank
ORDER BY total_est_failed_mn DESC
LIMIT 10;

SELECT * FROM v_remitter_bank
WHERE bank = 'State Bank of India' AND month_date = '2022-04-01';

-- Goal 3: system-wide TD% by month (top-50 remitter banks, excl. UNIDENTIFIED)
SELECT month_date,
       COUNT(*)                                              AS banks,
       ROUND(SUM(volume_mn), 1)                              AS total_volume_mn,
       ROUND(SUM(est_failed_mn), 2)                          AS total_est_failed_mn,
       ROUND(100.0 * SUM(est_failed_mn) / SUM(volume_mn), 3) AS weighted_td_pct,
       ROUND(AVG(td_pct), 3)                                 AS simple_avg_td_pct
FROM v_remitter_bank
GROUP BY month_date
ORDER BY month_date;

-- Goal 2: rank remitter banks by TD% within a month, with MoM change
WITH ranked AS (
    SELECT bank, month_date, volume_mn, td_pct, est_failed_mn,
           RANK()  OVER (PARTITION BY month_date ORDER BY td_pct DESC) AS td_rank,
           LAG(td_pct)     OVER (PARTITION BY bank ORDER BY month_date) AS prev_td_pct,
           LAG(month_date) OVER (PARTITION BY bank ORDER BY month_date) AS prev_month_date
    FROM v_remitter_bank
)
SELECT td_rank, bank, volume_mn, td_pct, prev_td_pct,
       ROUND(td_pct - prev_td_pct, 2) AS mom_change_pp,
       prev_month_date, est_failed_mn
FROM ranked
WHERE month_date = '2024-11-01'
ORDER BY td_rank
LIMIT 15;

-- Goal 4a: share of system failures from the 5 banks with the most failures, per month
WITH monthly AS (
    SELECT month_date, bank, est_failed_mn,
           RANK() OVER (PARTITION BY month_date ORDER BY est_failed_mn DESC) AS fail_rank,
           SUM(est_failed_mn) OVER (PARTITION BY month_date)                 AS month_total
    FROM v_remitter_bank
)
SELECT month_date,
       ROUND(SUM(est_failed_mn) FILTER (WHERE fail_rank <= 5), 2) AS top5_failed_mn,
       ROUND(MAX(month_total), 2)                                 AS total_failed_mn,
       ROUND(100.0 * SUM(est_failed_mn) FILTER (WHERE fail_rank <= 5)
             / MAX(month_total), 1)                               AS top5_share_pct
FROM monthly
GROUP BY month_date
ORDER BY month_date;

-- Goal 4b: whole-period share from the 5 banks with the most failures
WITH bank_totals AS (
    SELECT bank, SUM(est_failed_mn) AS failed
    FROM v_remitter_bank
    GROUP BY bank
),
ranked AS (
    SELECT bank, failed, RANK() OVER (ORDER BY failed DESC) AS rk
    FROM bank_totals
)
SELECT ROUND(100.0 * SUM(failed) FILTER (WHERE rk <= 5) / SUM(failed), 1) AS top5_share_pct,
       STRING_AGG(bank, ', ' ORDER BY failed DESC) FILTER (WHERE rk <= 5) AS top5_banks
FROM ranked;

-- Goal 5: chronic vs spike profile per remitter bank (min 12 months)
SELECT bank,
       COUNT(*)                                                    AS months_present,
       ROUND(100.0 * SUM(est_failed_mn) / SUM(volume_mn), 3)       AS weighted_td_pct,
       ROUND(STDDEV_SAMP(td_pct), 2)                               AS td_stddev,
       MAX(td_pct)                                                 AS max_td_pct,
       COUNT(*) FILTER (WHERE td_pct > 1)                          AS months_above_1pct,
       ROUND(100.0 * COUNT(*) FILTER (WHERE td_pct > 1) / COUNT(*), 0) AS pct_months_above_1
FROM v_remitter_bank
GROUP BY bank
HAVING COUNT(*) >= 12
ORDER BY pct_months_above_1 DESC, weighted_td_pct DESC
LIMIT 20;

-- Goal 5b: early (2022) vs recent (Dec 2023 - Nov 2024) weighted TD% per bank
WITH base AS (
    SELECT bank, month_date, volume_mn, est_failed_mn,
           CASE WHEN month_date <= '2022-12-01' THEN 'early'
                WHEN month_date >= '2023-12-01' THEN 'recent' END AS period
    FROM v_remitter_bank
),
agg AS (
    SELECT bank,
           COUNT(*) FILTER (WHERE period = 'early')  AS m_early,
           COUNT(*) FILTER (WHERE period = 'recent') AS m_recent,
           100.0 * SUM(est_failed_mn) FILTER (WHERE period = 'early')
                 / NULLIF(SUM(volume_mn) FILTER (WHERE period = 'early'), 0)  AS td_early,
           100.0 * SUM(est_failed_mn) FILTER (WHERE period = 'recent')
                 / NULLIF(SUM(volume_mn) FILTER (WHERE period = 'recent'), 0) AS td_recent,
           SUM(est_failed_mn) FILTER (WHERE period = 'recent') AS failed_recent_mn
    FROM base
    WHERE period IS NOT NULL
    GROUP BY bank
)
SELECT bank, m_early, m_recent,
       ROUND(td_early, 3)            AS td_early,
       ROUND(td_recent, 3)           AS td_recent,
       ROUND(td_recent - td_early, 3) AS change_pp,
       ROUND(failed_recent_mn, 1)    AS failed_recent_mn
FROM agg
WHERE m_early >= 6 AND m_recent >= 6
ORDER BY td_recent DESC
LIMIT 20;

CREATE OR REPLACE VIEW v_beneficiary_bank AS
SELECT bank, month_date, volume_mn, td_pct,
       ROUND(volume_mn * td_pct / 100, 3) AS est_failed_mn
FROM beneficiary_clean
WHERE bank NOT LIKE 'UNIDENTIFIED%';

-- Goal 6: system-wide TD% by side, per month
WITH r AS (
    SELECT month_date, SUM(volume_mn) AS vol, SUM(est_failed_mn) AS failed
    FROM v_remitter_bank GROUP BY month_date
),
b AS (
    SELECT month_date, SUM(volume_mn) AS vol, SUM(est_failed_mn) AS failed
    FROM v_beneficiary_bank GROUP BY month_date
)
SELECT r.month_date,
       ROUND(r.vol, 0)                                     AS rem_vol_mn,
       ROUND(b.vol, 0)                                     AS ben_vol_mn,
       ROUND(100.0 * r.failed / r.vol, 3)                  AS rem_td_pct,
       ROUND(100.0 * b.failed / b.vol, 3)                  AS ben_td_pct,
       ROUND(100.0 * b.failed / b.vol - 100.0 * r.failed / r.vol, 3) AS gap_pp
FROM r JOIN b USING (month_date)
ORDER BY r.month_date;
