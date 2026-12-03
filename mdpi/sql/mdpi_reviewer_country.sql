-- Countries of reviewers on MDPI's feed, with their share of Web of Science reviewers and of MDPI authors
WITH t AS (SELECT COUNTIF(rev_mdpi AND country IS NOT NULL) rm, COUNTIF(rev_wos AND country IS NOT NULL) rw, COUNTIF(mdpi_author AND country IS NOT NULL) au FROM `your-project.your_dataset.mdpi_people_2026`)
SELECT country, COUNTIF(rev_mdpi) mdpi_reviewers, ROUND(100*COUNTIF(rev_mdpi)/ANY_VALUE(t.rm),1) pct_mdpi_rev,
  ROUND(100*COUNTIF(rev_wos)/ANY_VALUE(t.rw),1) pct_wos_rev, ROUND(100*COUNTIF(mdpi_author)/ANY_VALUE(t.au),1) pct_mdpi_authors,
  ROUND(AVG(IF(rev_mdpi, 2026-first_pub_yr, NULL)),1) mdpi_rev_mean_age
FROM `your-project.your_dataset.mdpi_people_2026`, t WHERE country IS NOT NULL GROUP BY 1 ORDER BY mdpi_reviewers DESC LIMIT 25
