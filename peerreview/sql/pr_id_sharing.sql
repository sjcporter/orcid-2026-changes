-- Are peer review identifiers unique to one reviewer, or shared between reviewers of the same manuscript?
-- For each source and identifier type: how many identifier values appear on more than one ORCID record. Aggregates only, no iDs.
WITH x AS (
  SELECT IFNULL(r.source.source_client_id.path, r.source.source_orcid.path) src, ANY_VALUE(r.source.source_name) name,
    i.type, LOWER(i.value) v, COUNT(DISTINCT t.orcid_identifier.path) records, COUNT(1) items
  FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.peer_reviews.groups) g0, UNNEST(g0.groups) w, UNNEST(w.records) r,
    UNNEST(r.external_ids.identifiers) i
  GROUP BY 1, 3, 4)
SELECT src, ANY_VALUE(name) name, type, COUNT(1) values_n, SUM(items) items,
  COUNTIF(records > 1) shared_values, ROUND(100 * COUNTIF(records > 1) / COUNT(1), 2) pct_shared,
  COUNTIF(records = 2) on_2, COUNTIF(records = 3) on_3, COUNTIF(records BETWEEN 4 AND 10) on_4_10, COUNTIF(records > 10) on_11plus, MAX(records) max_records
FROM x GROUP BY 1, 3 HAVING items > 30000 ORDER BY items DESC
