-- How precisely each source dates its peer review items: share with a completion month and day, 2026 file.
SELECT IFNULL(r.source.source_client_id.path, r.source.source_orcid.path) src, ANY_VALUE(r.source.source_name) name, COUNT(1) items,
  ROUND(100 * COUNTIF(r.completion_date.month IS NOT NULL) / COUNT(1), 1) pct_month,
  ROUND(100 * COUNTIF(r.completion_date.day IS NOT NULL) / COUNT(1), 1) pct_day
FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.peer_reviews.groups) g0, UNNEST(g0.groups) w, UNNEST(w.records) r
GROUP BY 1 ORDER BY 3 DESC LIMIT 15
