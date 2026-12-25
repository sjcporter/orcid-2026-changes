-- Peer review items with full completion dates, for the review-rounds test. Integration and Web of Science items, 2026 file.
CREATE OR REPLACE TABLE `your-project.your_dataset.pr_items_dated_2026` AS
SELECT t.orcid_identifier.path id,
  REPLACE(REGEXP_EXTRACT(UPPER(r.review_group_id), r'(\d{4}-?\d{3}[\dX])'), '-', '') issn,
  SAFE.DATE(SAFE_CAST(r.completion_date.year AS INT64), SAFE_CAST(r.completion_date.month AS INT64), SAFE_CAST(r.completion_date.day AS INT64)) done,
  SAFE_CAST(r.completion_date.year AS INT64) yr,
  IFNULL(r.source.source_client_id.path, r.source.source_orcid.path) src,
  SAFE_CAST(SUBSTR(r.created_date, 1, 10) AS DATE) created,
  r.convening_organization.name convening_org
FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.peer_reviews.groups) g0, UNNEST(g0.groups) w, UNNEST(w.records) r
