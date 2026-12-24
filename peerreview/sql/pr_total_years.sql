-- All publishers: open ORCID reviews per expected review (3 x peer-reviewed journal articles incl. unclassified), by year.
WITH a AS (SELECT y.year, SUM(y.articles + y.unclassified) n FROM `your-project.your_dataset.pr_dim_journals`, UNNEST(by_year) y WHERE y.year BETWEEN 2018 AND 2025 GROUP BY 1),
r AS (SELECT yr year, SUM(reviews) n, SUM(IF(n_integration > 0, reviews, 0)) integ FROM `your-project.your_dataset.pr_dedup_2026` WHERE yr BETWEEN 2018 AND 2025 GROUP BY 1)
SELECT year, a.n articles, r.n open_reviews, ROUND(100 * r.n / (3 * a.n), 1) pct_open_3, ROUND(100 * r.n / (2 * a.n), 1) pct_open_2, ROUND(100 * r.integ / r.n, 1) pct_via_integration
FROM a JOIN r USING (year) ORDER BY year
