-- Peer reviews per researcher written by each publisher's own integrations, 2026 file.
WITH g AS (SELECT * FROM UNNEST([
  STRUCT('APP-WRQOUAK78G5F7GMD' AS client, 'MDPI' AS publisher),
  ('APP-945VYTN20C7BZXYT', 'Springer Nature'), ('0000-0003-1952-7139', 'Springer Nature'), ('APP-GBMYP31RJF9ISSZB', 'Springer Nature'),
  ('0000-0002-7423-0090', 'Elsevier')])),
per AS (
  SELECT g.publisher, t.orcid_identifier.path id, COUNT(1) n
  FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.peer_reviews.groups) g0, UNNEST(g0.groups) w, UNNEST(w.records) r
  JOIN g ON g.client = IFNULL(r.source.source_client_id.path, r.source.source_orcid.path)
  GROUP BY 1, 2)
SELECT publisher,
  CASE WHEN n = 1 THEN '1' WHEN n = 2 THEN '2' WHEN n <= 5 THEN '3-5' WHEN n <= 10 THEN '6-10' WHEN n <= 20 THEN '11-20'
       WHEN n <= 50 THEN '21-50' WHEN n <= 100 THEN '51-100' ELSE '101+' END bin,
  MIN(n) bin_min, COUNT(1) reviewers, SUM(n) reviews
FROM per GROUP BY 1, 2
UNION ALL
SELECT publisher, 'ALL', NULL, COUNT(1), SUM(n) FROM per GROUP BY 1
UNION ALL
SELECT publisher, CONCAT('STATS mean=', CAST(ROUND(AVG(n),1) AS STRING), ' median=', CAST(APPROX_QUANTILES(n,100)[OFFSET(50)] AS STRING),
  ' p75=', CAST(APPROX_QUANTILES(n,100)[OFFSET(75)] AS STRING), ' p90=', CAST(APPROX_QUANTILES(n,100)[OFFSET(90)] AS STRING),
  ' p99=', CAST(APPROX_QUANTILES(n,100)[OFFSET(99)] AS STRING), ' max=', CAST(MAX(n) AS STRING)), NULL, COUNT(1), SUM(n) FROM per GROUP BY 1
ORDER BY publisher, bin_min
