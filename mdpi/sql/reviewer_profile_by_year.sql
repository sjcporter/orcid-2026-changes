-- MDPI reviewers by the year their review was completed: volume, newcomers, career age at review, country mix.
WITH r AS (
  SELECT i.id, i.yr FROM `your-project.your_dataset.mdpi_items_2026` i
  WHERE i.kind = 'peer_review' AND i.yr BETWEEN 2018 AND 2026),
first_rev AS (SELECT id, MIN(yr) first_yr FROM r GROUP BY id),
y AS (
  SELECT r.yr, r.id, COUNT(1) n, ANY_VALUE(f.first_yr) first_yr, ANY_VALUE(p.first_pub_yr) first_pub_yr, ANY_VALUE(p.country) country
  FROM r JOIN first_rev f USING (id) LEFT JOIN `your-project.your_dataset.mdpi_people_2026` p USING (id)
  GROUP BY 1, 2)
SELECT yr, COUNT(1) reviewers, SUM(n) reviews, ROUND(SUM(n)/COUNT(1),2) reviews_per_reviewer,
  ROUND(COUNTIF(first_yr = yr)/COUNT(1),3) new_reviewers,
  APPROX_QUANTILES(IF(first_pub_yr <= yr, yr - first_pub_yr, NULL), 2)[OFFSET(1)] median_career_at_review,
  ROUND(AVG(IF(first_pub_yr <= yr, yr - first_pub_yr, NULL)),1) mean_career_at_review,
  ROUND(COUNTIF(first_pub_yr <= yr AND yr - first_pub_yr <= 5)/COUNTIF(first_pub_yr <= yr),3) early_career_le5,
  ROUND(COUNTIF(n > 20)/COUNT(1),3) over20_in_year,
  ROUND(COUNTIF(country='CN')/COUNTIF(country IS NOT NULL),3) cn, ROUND(COUNTIF(country='US')/COUNTIF(country IS NOT NULL),3) us,
  ROUND(COUNTIF(country='IT')/COUNTIF(country IS NOT NULL),3) it, ROUND(COUNTIF(country='ES')/COUNTIF(country IS NOT NULL),3) es,
  ROUND(COUNTIF(country='PL')/COUNTIF(country IS NOT NULL),3) pl, ROUND(COUNTIF(country='IN')/COUNTIF(country IS NOT NULL),3) in_,
  ROUND(COUNTIF(country IN ('SA','EG','PK','IR','IQ','TR','MY','TH','ID','BD','VN','NG'))/COUNTIF(country IS NOT NULL),3) emerging12,
  ROUND(COUNTIF(country IS NULL)/COUNT(1),3) no_country
FROM y GROUP BY yr ORDER BY yr
