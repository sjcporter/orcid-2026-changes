-- AIP co-reviewer pairs that share more than one review identifier: same journal? how far apart?
-- Revisions issued new identifiers would give repeats in the same journal within a few months; repeat partnerships would spread across journals and years.
WITH p AS (
  SELECT a, b, COUNT(DISTINCT rid) n, COUNT(DISTINCT issn) journals, MAX(yr) - MIN(yr) span
  FROM `your-project.your_dataset.aip_pairs_2026` GROUP BY 1, 2),
c AS (  -- created dates of the two reviewers' items for each shared identifier
  SELECT p.a, p.b, p.rid, MIN(i.created) created
  FROM `your-project.your_dataset.aip_pairs_2026` p
  JOIN `your-project.your_dataset.aip_review_items_2026` i ON i.rid = p.rid AND i.id IN (p.a, p.b)
  GROUP BY 1, 2, 3),
g AS (
  SELECT a, b, DATE_DIFF(created, LAG(created) OVER (PARTITION BY a, b ORDER BY created), DAY) gap FROM c)
SELECT 'pairs by number of shared ids' k, CAST(LEAST(n, 5) AS STRING) v, COUNT(1) n FROM p GROUP BY 2
UNION ALL SELECT 'repeat pairs: one journal', CAST(journals = 1 AS STRING), COUNT(1) FROM p WHERE n > 1 GROUP BY 2
UNION ALL SELECT 'repeat pairs: year span', CAST(LEAST(span, 3) AS STRING), COUNT(1) FROM p WHERE n > 1 GROUP BY 2
UNION ALL SELECT 'gap between consecutive shared ids (days)',
  CASE WHEN gap <= 30 THEN 'a 0-30' WHEN gap <= 90 THEN 'b 31-90' WHEN gap <= 180 THEN 'c 91-180' WHEN gap <= 365 THEN 'd 181-365' ELSE 'e 366+' END, COUNT(1)
  FROM g WHERE gap IS NOT NULL GROUP BY 2
UNION ALL SELECT 'items per reviewer per id', CAST(k AS STRING), COUNT(1) FROM (
  SELECT id, rid, COUNT(1) k FROM `your-project.your_dataset.aip_review_items_2026` GROUP BY 1, 2) GROUP BY 2
ORDER BY 1, 2
