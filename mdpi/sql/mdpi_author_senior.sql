-- Share of MDPI authors who don't review that are past the reviewers' median (14 years), by country
WITH a AS (SELECT IFNULL(country,'(none)') country, rev_mdpi, mdpi_author AND NOT rev_mdpi AND NOT rev_wos auth_only, 2026-first_pub_yr age
           FROM `your-project.your_dataset.mdpi_people_2026` WHERE first_pub_yr IS NOT NULL)
SELECT country, COUNTIF(auth_only) authors, ROUND(100*COUNTIF(auth_only AND age>14)/COUNTIF(auth_only),1) pct_authors_gt14,
  COUNTIF(rev_mdpi) mdpi_reviewers, ROUND(SAFE_DIVIDE(COUNTIF(auth_only AND age>14), COUNTIF(rev_mdpi)),1) senior_authors_per_reviewer
FROM a GROUP BY ROLLUP(country) HAVING COUNTIF(auth_only) >= 10000 OR country IS NULL ORDER BY authors DESC
