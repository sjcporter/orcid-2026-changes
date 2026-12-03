-- Reviews for MDPI journals: per researcher x journal x completion year, which routes are present
WITH m AS (SELECT DISTINCT id_types issn FROM `your-project.your_dataset.mdpi_items_2026` WHERE kind='peer_review'),
r AS (
  SELECT t.orcid_identifier.path id, r.review_group_id issn, r.completion_date.year yr,
    CASE WHEN r.source.source_client_id.path = 'APP-WRQOUAK78G5F7GMD' THEN 'mdpi'
         WHEN r.source.source_client_id.path IN ('APP-1DSJAQCZ1PW1VN5X','APP-PIPD3W8Z8DY9GESR') THEN 'wos' ELSE 'other' END route,
    SUBSTR(r.created_date,1,4) created_yr
  FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.peer_reviews.groups) g0, UNNEST(g0.groups) g, UNNEST(g.records) r
  JOIN m ON m.issn = r.review_group_id),
k AS (SELECT id, issn, yr, COUNTIF(route='mdpi') n_mdpi, COUNTIF(route='wos') n_wos FROM r GROUP BY 1,2,3)
SELECT 'cells' level,
  COUNTIF(n_mdpi>0 AND n_wos=0) mdpi_only, COUNTIF(n_wos>0 AND n_mdpi=0) wos_only, COUNTIF(n_mdpi>0 AND n_wos>0) both,
  COUNT(DISTINCT IF(n_mdpi>0, id, NULL)) ids_mdpi, COUNT(DISTINCT IF(n_wos>0, id, NULL)) ids_wos,
  COUNT(DISTINCT IF(n_mdpi>0 AND n_wos>0, id, NULL)) ids_both
FROM k
UNION ALL
SELECT 'mdpi_by_completion_yr_'||IFNULL(yr,'none'), COUNTIF(n_mdpi>0 AND n_wos=0), COUNTIF(n_wos>0 AND n_mdpi=0), COUNTIF(n_mdpi>0 AND n_wos>0), NULL, NULL, NULL
FROM k WHERE SAFE_CAST(yr AS INT64) >= 2016 GROUP BY yr
ORDER BY level
