-- Queries behind the Power BI files in data/powerbi/
-- bank_month.csv = first query (3,496 rows); fix_first.csv = second query (51 rows). Export each with the pgAdmin download button.

-- bank_month.csv
SELECT side, bank, month_date, volume_mn, td_pct, est_failed_mn,
       RANK() OVER (PARTITION BY side, month_date ORDER BY td_pct DESC) AS td_rank
FROM (
    SELECT 'Remitter' AS side, bank, month_date, volume_mn, td_pct, est_failed_mn
    FROM v_remitter_bank
    UNION ALL
    SELECT 'Beneficiary', bank, month_date, volume_mn, td_pct, est_failed_mn
    FROM v_beneficiary_bank
) t
ORDER BY side, month_date, td_rank;

SELECT * FROM v_fix_first ORDER BY fix_rank;
