-- Every peer review item on public ORCID records, 2026 file: reviewer, journal ISSN (from the review group), completion year, source.
CREATE OR REPLACE TABLE `your-project.your_dataset.pr_items_2026` AS
SELECT t.orcid_identifier.path id,
  REGEXP_EXTRACT(UPPER(r.review_group_id), r'(\d{4}-?\d{3}[\dX])') issn_raw,
  LOWER(r.review_group_id) review_group_id,
  SAFE_CAST(r.completion_date.year AS INT64) yr,
  IFNULL(r.source.source_client_id.path, r.source.source_orcid.path) src,
  r.source.source_name src_name,
  r.reviewer_role, r.review_type,
  r.convening_organization.name convening_org
FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.peer_reviews.groups) g0, UNNEST(g0.groups) w, UNNEST(w.records) r
