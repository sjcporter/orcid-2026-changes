-- Do reviewers sharing an AIP review identifier also share the journal and completion year (as reviewers of one manuscript would)?
WITH h AS (
  SELECT rid, COUNT(DISTINCT id) reviewers, COUNT(DISTINCT issn) journals, COUNT(DISTINCT yr) years,
    COUNT(DISTINCT CONCAT(CAST(yr AS STRING), '-', IFNULL(mo, ''))) months, COUNT(DISTINCT created) created_days
  FROM `your-project.your_dataset.aip_review_items_2026` GROUP BY 1)
SELECT reviewers, COUNT(1) rids, ROUND(100 * COUNTIF(journals = 1) / COUNT(1), 1) pct_one_journal,
  ROUND(100 * COUNTIF(years = 1) / COUNT(1), 1) pct_one_year, ROUND(100 * COUNTIF(months = 1) / COUNT(1), 1) pct_one_month,
  ROUND(100 * COUNTIF(created_days = 1) / COUNT(1), 1) pct_same_created_day
FROM h GROUP BY 1 ORDER BY 1
