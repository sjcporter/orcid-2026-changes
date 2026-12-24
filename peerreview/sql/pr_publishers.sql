-- Benchmark: open ORCID peer review assertions as a share of expected reviews, by publisher, 2020-2025.
-- Expected reviews = reviewers per paper x peer-reviewed articles published 2020-2025 (Dimensions journal articles).
--   classified = research and review articles; all = classified plus journal articles with no classification.
-- Open reviews = reviews on public ORCID records completed 2020-2025, double assertions removed (pr_dedup.sql).
-- Each review is credited to the route that reported it: the publisher's (or another) integration first, then Web of Science.
WITH a AS (
  SELECT publisher, SUM(y.articles) classified, SUM(y.articles + y.unclassified) all_articles
  FROM `your-project.your_dataset.pr_dim_journals`, UNNEST(by_year) y
  WHERE y.year BETWEEN 2020 AND 2025 GROUP BY 1),
r AS (
  SELECT j.publisher, SUM(d.reviews) reviews,
    SUM(IF(d.n_integration > 0, d.reviews, 0)) via_integration,
    SUM(IF(d.n_integration = 0 AND d.n_wos > 0, d.reviews, 0)) via_wos,
    COUNT(DISTINCT d.id) reviewers
  FROM `your-project.your_dataset.pr_dedup_2026` d
  JOIN `your-project.your_dataset.pr_dim_journals` j USING (jid)
  WHERE d.yr BETWEEN 2020 AND 2025 GROUP BY 1)
SELECT a.publisher, a.classified, a.all_articles, IFNULL(r.reviews, 0) open_reviews,
  ROUND(100 * IFNULL(r.reviews, 0) / (2 * a.classified), 1) pct_2rev_classified,
  ROUND(100 * IFNULL(r.reviews, 0) / (2 * a.all_articles), 1) pct_2rev_all,
  ROUND(100 * IFNULL(r.reviews, 0) / (3 * a.all_articles), 1) pct_3rev_all,
  ROUND(100 * r.via_integration / NULLIF(r.reviews, 0), 1) pct_via_integration, r.via_wos, r.reviewers
FROM a LEFT JOIN r USING (publisher)
ORDER BY a.all_articles DESC LIMIT 25
