-- AIP Publishing's peer review items with their review identifier (rid), 2026 file (sandbox only: pairs reviewers' iDs, never published).
CREATE OR REPLACE TABLE `your-project.your_dataset.aip_review_items_2026` AS
SELECT t.orcid_identifier.path id, i.value rid, i.type id_type, i.relationship,
  REPLACE(REGEXP_EXTRACT(UPPER(r.review_group_id), r'(\d{4}-?\d{3}[\dX])'), '-', '') issn,
  SAFE_CAST(r.completion_date.year AS INT64) yr, r.completion_date.month mo,
  r.reviewer_role, r.review_type, r.review_url, r.convening_organization.name org,
  SAFE_CAST(SUBSTR(r.created_date, 1, 10) AS DATE) created
FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.peer_reviews.groups) g0, UNNEST(g0.groups) w, UNNEST(w.records) r,
  UNNEST(r.external_ids.identifiers) i
WHERE IFNULL(r.source.source_client_id.path, r.source.source_orcid.path) = '0000-0001-8029-9599'
