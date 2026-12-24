-- Open ORCID peer review assertions per expected review, by publisher and year, 2018-2025.
-- Expected reviews = 3 x peer-reviewed journal articles (research, review and unclassified articles in Dimensions).
-- Reviews by completion year, articles by publication year. Double assertions removed (pr_dedup.sql).
WITH pubs AS (SELECT * FROM UNNEST(['Elsevier', 'Springer Nature', 'MDPI', 'Wiley', 'Taylor & Francis',
  'Institute of Electrical and Electronics Engineers (IEEE)', 'SAGE Publications', 'Frontiers', 'American Chemical Society (ACS)',
  'Oxford University Press (OUP)', 'Public Library of Science (PLoS)']) publisher),
a AS (
  SELECT publisher, y.year, SUM(y.articles + y.unclassified) articles
  FROM `your-project.your_dataset.pr_dim_journals` JOIN pubs USING (publisher), UNNEST(by_year) y
  WHERE y.year BETWEEN 2018 AND 2025 GROUP BY 1, 2),
r AS (
  SELECT j.publisher, d.yr year, SUM(d.reviews) reviews, SUM(IF(d.n_integration > 0, d.reviews, 0)) via_integration
  FROM `your-project.your_dataset.pr_dedup_2026` d
  JOIN `your-project.your_dataset.pr_dim_journals` j USING (jid) JOIN pubs ON pubs.publisher = j.publisher
  WHERE d.yr BETWEEN 2018 AND 2025 GROUP BY 1, 2)
SELECT publisher, year, articles, IFNULL(reviews, 0) open_reviews, ROUND(100 * IFNULL(reviews, 0) / (3 * articles), 1) pct_open,
  ROUND(100 * IFNULL(via_integration, 0) / NULLIF(reviews, 0), 1) pct_via_integration
FROM a LEFT JOIN r USING (publisher, year) ORDER BY publisher, year
