-- Do AIP's review identifiers appear anywhere else in the 2026 file (as a work identifier, or under another source's reviews)?
-- If the same value were used for the published article, the review could be resolved to the paper.
WITH r AS (SELECT DISTINCT rid FROM `your-project.your_dataset.aip_review_items_2026`),
works AS (
  SELECT i.type, i.value, IFNULL(w.source.source_client_id.path, w.source.source_orcid.path) src
  FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.works.groups) g, UNNEST(g.records) w, UNNEST(w.external_ids.identifiers) i),
other_reviews AS (
  SELECT i.type, i.value, IFNULL(x.source.source_client_id.path, x.source.source_orcid.path) src
  FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.peer_reviews.groups) g0, UNNEST(g0.groups) g, UNNEST(g.records) x, UNNEST(x.external_ids.identifiers) i
  WHERE IFNULL(x.source.source_client_id.path, x.source.source_orcid.path) != '0000-0001-8029-9599')
SELECT 'works' section, type, src, COUNT(1) matches FROM works JOIN r ON r.rid = works.value GROUP BY 1, 2, 3
UNION ALL SELECT 'other reviews', type, src, COUNT(1) FROM other_reviews JOIN r ON r.rid = other_reviews.value GROUP BY 1, 2, 3
UNION ALL SELECT 'AIP works items (any id)', type, src, COUNT(1) FROM works WHERE src = '0000-0001-8029-9599' GROUP BY 1, 2, 3
