-- Publication age of MDPI-written works and per-record spans
WITH w AS (SELECT * FROM `your-project.your_dataset.mdpi_items_2026` WHERE kind='work' AND yr BETWEEN 1990 AND 2026)
SELECT 'works' level, COUNT(1) n, ROUND(AVG(2026-yr),2) mean_age, APPROX_QUANTILES(2026-yr,4)[OFFSET(2)] median_age,
  ROUND(AVG(SAFE_CAST(SUBSTR(created,1,4) AS INT64)-yr),2) mean_lag_created_minus_pub,
  ROUND(COUNTIF(SAFE_CAST(SUBSTR(created,1,4) AS INT64)-yr <= 0)/COUNT(1),3) share_written_same_year
FROM w
UNION ALL
SELECT 'records', COUNT(1), ROUND(AVG(2026-latest),2), APPROX_QUANTILES(2026-latest,4)[OFFSET(2)], ROUND(AVG(latest-first),2), ROUND(COUNTIF(n=1)/COUNT(1),3)
FROM (SELECT id, MIN(yr) first, MAX(yr) latest, COUNT(1) n FROM w GROUP BY id);
