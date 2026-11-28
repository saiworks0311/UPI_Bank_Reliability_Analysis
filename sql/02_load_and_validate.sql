-- Load check: row counts, months, banks, flag counts
-- Run after importing data/processed/*.csv into remitter_clean and beneficiary_clean. Expect 1750 rows and 35 months each; remitter 59 banks, beneficiary 61.

SELECT 'remitter' AS tbl, COUNT(*) AS rows, COUNT(DISTINCT month_date) AS months,
       COUNT(DISTINCT bank) AS banks FROM remitter_clean
UNION ALL
SELECT 'beneficiary', COUNT(*), COUNT(DISTINCT month_date),
       COUNT(DISTINCT bank) FROM beneficiary_clean;

SELECT COALESCE(data_flag, 'none') AS flag, COUNT(*) FROM remitter_clean GROUP BY 1 ORDER BY 2 DESC;
SELECT COALESCE(data_flag, 'none') AS flag, COUNT(*) FROM beneficiary_clean GROUP BY 1 ORDER BY 2 DESC;

SELECT bank, month_date, volume_mn, td_pct
FROM remitter_clean
WHERE bank = 'State Bank of India' AND month_date = '2022-04-01';

SELECT 'remitter' AS tbl, COUNT(*) AS row_count,
       COUNT(DISTINCT month_date) AS months, COUNT(DISTINCT bank) AS banks,
       COUNT(*) FILTER (WHERE data_flag IS NULL) AS no_flag,
       COUNT(*) FILTER (WHERE data_flag IS NOT NULL) AS flagged
FROM remitter_clean
UNION ALL
SELECT 'beneficiary', COUNT(*), COUNT(DISTINCT month_date), COUNT(DISTINCT bank),
       COUNT(*) FILTER (WHERE data_flag IS NULL),
       COUNT(*) FILTER (WHERE data_flag IS NOT NULL)
FROM beneficiary_clean;
