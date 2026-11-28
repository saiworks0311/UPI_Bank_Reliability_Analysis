-- Goal 7: reliability scorecard and fix-first ranking
-- Recent window = Dec 2023 to Nov 2024, early window = 2022, banks need 6+ recent months. Avoidable failures = failed minus 1% of volume.

-- Goal 7: reliability scorecard (remitter side, with beneficiary TD% for context)
CREATE OR REPLACE VIEW v_scorecard AS
WITH rem AS (
    SELECT bank,
           COUNT(*) FILTER (WHERE month_date >= '2023-12-01')                    AS m_recent,
           COUNT(*) FILTER (WHERE month_date <= '2022-12-01')                    AS m_early,
           SUM(volume_mn)     FILTER (WHERE month_date >= '2023-12-01')          AS vol_recent,
           SUM(est_failed_mn) FILTER (WHERE month_date >= '2023-12-01')          AS failed_recent,
           SUM(volume_mn)     FILTER (WHERE month_date <= '2022-12-01')          AS vol_early,
           SUM(est_failed_mn) FILTER (WHERE month_date <= '2022-12-01')          AS failed_early,
           COUNT(*) FILTER (WHERE month_date >= '2023-12-01' AND td_pct > 1)     AS months_above_1_recent
    FROM v_remitter_bank
    GROUP BY bank
),
ben AS (
    SELECT bank,
           100.0 * SUM(est_failed_mn) / NULLIF(SUM(volume_mn), 0) AS ben_td_recent
    FROM v_beneficiary_bank
    WHERE month_date >= '2023-12-01'
    GROUP BY bank
),
s AS (
    SELECT rem.bank, rem.m_recent, rem.m_early, rem.vol_recent, rem.failed_recent,
           100.0 * rem.failed_recent / NULLIF(rem.vol_recent, 0) AS td_recent,
           100.0 * rem.failed_early  / NULLIF(rem.vol_early, 0)  AS td_early,
           rem.months_above_1_recent,
           ben.ben_td_recent
    FROM rem LEFT JOIN ben USING (bank)
    WHERE rem.m_recent >= 6
)
SELECT bank, m_recent, m_early,
       ROUND(vol_recent, 0)             AS vol_recent_mn,
       ROUND(failed_recent, 1)          AS failed_recent_mn,
       ROUND(td_recent, 3)              AS td_recent,
       ROUND(td_early, 3)               AS td_early,
       ROUND(td_recent - td_early, 3)   AS change_pp,
       months_above_1_recent,
       ROUND(ben_td_recent, 3)          AS ben_td_recent,
       CASE WHEN td_recent >= 1 AND failed_recent >= 20 THEN '1 Fix first'
            WHEN td_recent >= 1                          THEN '2 High rate, small volume'
            WHEN failed_recent >= 40                     THEN '3 Low rate, high volume'
            ELSE '4 OK' END             AS tier
FROM s;

SELECT * FROM v_scorecard ORDER BY tier, failed_recent_mn DESC;

-- Goal 7b: rank banks by failures avoidable if each reached TD <= 1%
CREATE OR REPLACE VIEW v_fix_first AS
SELECT bank, vol_recent_mn, failed_recent_mn, td_recent, td_early, change_pp,
       ROUND(GREATEST(failed_recent_mn - vol_recent_mn * 0.01, 0), 1) AS excess_failed_mn,
       RANK() OVER (ORDER BY GREATEST(failed_recent_mn - vol_recent_mn * 0.01, 0) DESC) AS fix_rank,
       tier
FROM v_scorecard;

SELECT * FROM v_fix_first ORDER BY fix_rank LIMIT 12;

SELECT ROUND(SUM(excess_failed_mn), 1) AS total_excess_mn,
       ROUND(SUM(failed_recent_mn), 1) AS total_failed_mn,
       ROUND(100.0 * SUM(excess_failed_mn) / SUM(failed_recent_mn), 1) AS excess_pct
FROM v_fix_first;
