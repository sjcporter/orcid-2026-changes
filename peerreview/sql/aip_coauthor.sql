-- Are AIP co-reviewers of the same manuscript also co-authors? Shared DOIs on both ORCID records (DOIs lower-cased),
-- compared with random same-journal, same-year reviewer pairs (aip_pairs.sql). One row per distinct pair, so revision rounds count once;
-- "before" is measured against the first year the pair co-reviewed.
-- "Before" = at least one shared work published in or before the review year. Pairs where either reviewer lists no DOI are reported separately.
WITH ids AS (
  SELECT a id FROM `your-project.your_dataset.aip_pairs_2026` UNION DISTINCT
  SELECT b FROM `your-project.your_dataset.aip_pairs_2026` UNION DISTINCT
  SELECT rb FROM `your-project.your_dataset.aip_pairs_2026`),
w AS (
  SELECT t.orcid_identifier.path id, LOWER(i.value) doi,
    (SELECT MIN(SAFE_CAST(r.publication_date.year AS INT64)) FROM UNNEST(g.records) r) py
  FROM `ds-open-datasets.orcid.summaries_2026` t JOIN ids ON ids.id = t.orcid_identifier.path,
    UNNEST(t.activities.works.groups) g, UNNEST(g.external_ids.identifiers) i
  WHERE i.type = 'doi'),
d AS (SELECT id, doi, MIN(py) py FROM w GROUP BY 1, 2),
n AS (SELECT id FROM d GROUP BY 1),
dp AS (  -- one row per distinct pair: the first year they co-reviewed, and the random partner drawn for that first identifier
  SELECT a, b, ARRAY_AGG(STRUCT(yr, rb) ORDER BY yr, rid LIMIT 1)[OFFSET(0)] f
  FROM `your-project.your_dataset.aip_pairs_2026` GROUP BY 1, 2),
pr AS (
  SELECT 'co-reviewers' kind, a, b x, f.yr yr FROM dp
  UNION ALL SELECT 'random same journal-year', a, f.rb, f.yr FROM dp),
sh AS (
  SELECT pr.kind, pr.a, pr.x, pr.yr, COUNT(1) shared,
    COUNTIF(LEAST(IFNULL(d1.py, 9999), IFNULL(d2.py, 9999)) <= pr.yr) shared_before
  FROM pr JOIN d d1 ON d1.id = pr.a JOIN d d2 ON d2.id = pr.x AND d2.doi = d1.doi
  GROUP BY 1, 2, 3, 4)
SELECT pr.kind, COUNT(1) pairs,
  COUNTIF(na.id IS NOT NULL AND nx.id IS NOT NULL) both_have_dois,
  COUNTIF(sh.shared > 0) coauthors_ever,
  COUNTIF(sh.shared_before > 0) coauthors_before_review,
  COUNTIF(sh.shared >= 3) coauthors_3plus,
  ROUND(100 * COUNTIF(sh.shared > 0) / COUNTIF(na.id IS NOT NULL AND nx.id IS NOT NULL), 2) pct_ever,
  ROUND(100 * COUNTIF(sh.shared_before > 0) / COUNTIF(na.id IS NOT NULL AND nx.id IS NOT NULL), 2) pct_before
FROM pr
LEFT JOIN sh USING (kind, a, x, yr)
LEFT JOIN n na ON na.id = pr.a LEFT JOIN n nx ON nx.id = pr.x
GROUP BY 1 ORDER BY 1
