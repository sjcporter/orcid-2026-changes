-- When was the iD created relative to MDPI's first write, and how much of each record MDPI supplies
WITH f AS (SELECT id, MIN(created) first_mdpi FROM `your-project.your_dataset.mdpi_items_2026` GROUP BY id),
r AS (SELECT r.*, DATE_DIFF(DATE(f.first_mdpi), DATE(r.record_created), DAY) d FROM `your-project.your_dataset.mdpi_records_2026` r JOIN f USING (id))
SELECT COUNT(1) n,
  ROUND(AVG(2026 - CAST(SUBSTR(record_created,1,4) AS INT64)),2) mean_record_age,
  ROUND(COUNTIF(d BETWEEN 0 AND 30)/COUNT(1),3) id_made_within_30d_before_first_mdpi,
  ROUND(COUNTIF(d BETWEEN 0 AND 365)/COUNT(1),3) within_1y,
  ROUND(COUNTIF(n_emp = 0)/COUNT(1),3) no_employment,
  ROUND(COUNTIF(n_mdpi_items = n_work_items)/COUNTIF(n_mdpi_items>0),3) mdpi_only_works,
  ROUND(COUNTIF(n_work_items - n_mdpi_items - n_self_items = 0 AND n_mdpi_items>0)/COUNTIF(n_mdpi_items>0),3) mdpi_only_non_self_source,
  ROUND(SUM(n_mdpi_items)/SUM(n_work_items),3) mdpi_share_of_work_items
FROM r;
