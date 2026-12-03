-- Other sources writing reviews for the same journals (ISSN group ids) that MDPI writes reviews for
WITH m AS (SELECT DISTINCT wtype_issn FROM (SELECT id_types wtype_issn FROM `your-project.your_dataset.mdpi_items_2026` WHERE kind='peer_review'))
SELECT r.source.source_name source_name, IFNULL(r.source.source_client_id.path, IF(r.source.source_orcid.path = t.orcid_identifier.path, 'self', 'orcid-path source')) client_or_self,
  COUNT(1) n, COUNT(DISTINCT r.review_group_id) journals, MIN(r.completion_date.year) first_yr, MAX(r.completion_date.year) last_yr
FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.peer_reviews.groups) g0, UNNEST(g0.groups) g, UNNEST(g.records) r
JOIN m ON m.wtype_issn = r.review_group_id
GROUP BY 1,2 ORDER BY n DESC LIMIT 10
