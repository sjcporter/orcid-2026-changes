-- Years since first publication for reviewers (MDPI feed, Web of Science) and MDPI authors who don't review
WITH c AS (
  SELECT 'MDPI reviewers (MDPI feed)' grp, * FROM `your-project.your_dataset.mdpi_people_2026` WHERE rev_mdpi UNION ALL
  SELECT 'MDPI-journal reviewers (Web of Science)', * FROM `your-project.your_dataset.mdpi_people_2026` WHERE rev_wos UNION ALL
  SELECT 'MDPI authors, not reviewers', * FROM `your-project.your_dataset.mdpi_people_2026` WHERE mdpi_author AND NOT rev_mdpi AND NOT rev_wos)
SELECT grp, COUNT(1) n, COUNTIF(first_pub_yr IS NOT NULL) with_pub,
  ROUND(AVG(2026-first_pub_yr),1) mean_age_now, APPROX_QUANTILES(2026-first_pub_yr,2)[OFFSET(1)] median_age_now,
  ROUND(COUNTIF(2026-first_pub_yr <= 5)/COUNTIF(first_pub_yr IS NOT NULL),3) le5y,
  ROUND(COUNTIF(2026-first_pub_yr > 15)/COUNTIF(first_pub_yr IS NOT NULL),3) gt15y
FROM c GROUP BY 1 ORDER BY 1
