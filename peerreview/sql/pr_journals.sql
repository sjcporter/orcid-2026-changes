-- Journals furthest towards fully open peer review assertions, 2024-2025: open ORCID reviews per peer-reviewed article.
-- Articles = research, review and unclassified journal articles (Dimensions); journals with at least 500 in 2024-2025.
-- Double assertions removed (pr_dedup.sql). pct at 2 and 3 reviewers per article.
WITH a AS (
  SELECT jid, title, publisher, SUM(y.articles) classified, SUM(y.articles + y.unclassified) articles
  FROM `your-project.your_dataset.pr_dim_journals`, UNNEST(by_year) y
  WHERE y.year BETWEEN 2024 AND 2025 GROUP BY 1, 2, 3 HAVING articles >= 500),
r AS (
  SELECT jid, SUM(reviews) reviews, SUM(IF(n_integration > 0, reviews, 0)) via_integration, COUNT(DISTINCT id) reviewers
  FROM `your-project.your_dataset.pr_dedup_2026` WHERE yr BETWEEN 2024 AND 2025 GROUP BY 1)
SELECT title, publisher, classified, articles, IFNULL(reviews, 0) open_reviews, ROUND(IFNULL(reviews, 0) / articles, 2) reviews_per_article,
  ROUND(100 * IFNULL(reviews, 0) / (2 * articles), 1) pct_2rev, ROUND(100 * IFNULL(reviews, 0) / (3 * articles), 1) pct_3rev,
  ROUND(100 * via_integration / NULLIF(reviews, 0), 1) pct_via_integration, reviewers
FROM a LEFT JOIN r USING (jid)
ORDER BY reviews_per_article DESC
