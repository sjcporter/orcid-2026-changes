-- Reviewers by publisher and year the review was completed: volume, newcomers, career age at review, country mix.
WITH r AS (SELECT * FROM `your-project.your_dataset.pub_review_items_2026` WHERE yr BETWEEN 2018 AND 2026),
first_rev AS (SELECT publisher, id, MIN(yr) first_yr FROM r GROUP BY 1, 2),
y AS (
  SELECT r.publisher, r.yr, r.id, COUNT(1) n, ANY_VALUE(f.first_yr) first_yr, ANY_VALUE(p.first_pub_yr) first_pub_yr, ANY_VALUE(p.country) country
  FROM r JOIN first_rev f USING (publisher, id) LEFT JOIN `your-project.your_dataset.pub_reviewer_people_2026` p USING (id)
  GROUP BY 1, 2, 3)
SELECT publisher, yr, COUNT(1) reviewers, SUM(n) reviews, ROUND(SUM(n)/COUNT(1),2) reviews_per_reviewer,
  ROUND(COUNTIF(first_yr = yr)/COUNT(1),3) new_reviewers,
  APPROX_QUANTILES(IF(first_pub_yr <= yr, yr - first_pub_yr, NULL), 2)[OFFSET(1)] median_career_at_review,
  ROUND(COUNTIF(first_pub_yr <= yr AND yr - first_pub_yr <= 5)/COUNTIF(first_pub_yr <= yr),3) early_career_le5,
  ROUND(COUNTIF(n > 20)/COUNT(1),3) over20_in_year,
  ROUND(COUNTIF(country='CN')/COUNTIF(country IS NOT NULL),3) cn, ROUND(COUNTIF(country='US')/COUNTIF(country IS NOT NULL),3) us,
  ROUND(COUNTIF(country IN ('IT','ES','PL','PT','GR','RO'))/COUNTIF(country IS NOT NULL),3) south_east_eu6,
  ROUND(COUNTIF(country='IN')/COUNTIF(country IS NOT NULL),3) in_,
  ROUND(COUNTIF(country IN ('SA','EG','PK','IR','IQ','TR','MY','TH','ID','BD','VN','NG'))/COUNTIF(country IS NOT NULL),3) emerging12
FROM y GROUP BY 1, 2 ORDER BY 1, 2
