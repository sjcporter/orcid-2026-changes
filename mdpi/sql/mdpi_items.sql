-- Every item MDPI's ORCID client (APP-WRQOUAK78G5F7GMD) wrote to a public record in the 2026 file.
CREATE OR REPLACE TABLE `your-project.your_dataset.mdpi_items_2026` AS
WITH w AS (
  SELECT t.orcid_identifier.path id, 'work' kind, r.type wtype, r.journal_title venue,
    SAFE_CAST(r.publication_date.year AS INT64) yr,
    LOWER((SELECT e.value FROM UNNEST(r.external_ids.identifiers) e WHERE e.type = 'doi' LIMIT 1)) doi,
    (SELECT STRING_AGG(DISTINCT e.type) FROM UNNEST(r.external_ids.identifiers) e) id_types,
    SUBSTR(r.created_date, 1, 10) created, SUBSTR(r.last_modified_date, 1, 10) modified
  FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.works.groups) g, UNNEST(g.records) r
  WHERE r.source.source_client_id.path = 'APP-WRQOUAK78G5F7GMD'
  UNION ALL
  SELECT t.orcid_identifier.path, 'peer_review', r.review_type, r.convening_organization.name,
    SAFE_CAST(r.completion_date.year AS INT64), NULL, r.review_group_id,
    SUBSTR(r.created_date, 1, 10), SUBSTR(r.last_modified_date, 1, 10)
  FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.peer_reviews.groups) g0, UNNEST(g0.groups) g, UNNEST(g.records) r
  WHERE r.source.source_client_id.path = 'APP-WRQOUAK78G5F7GMD'
  UNION ALL
  SELECT t.orcid_identifier.path, 'external_id', r.type, NULL, NULL, NULL, NULL,
    SUBSTR(r.created_date, 1, 10), SUBSTR(r.last_modified_date, 1, 10)
  FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.person.external_identifiers.identifiers) r
  WHERE r.source.source_client_id.path = 'APP-WRQOUAK78G5F7GMD'
)
SELECT * FROM w;

-- One row per record MDPI reached: country, works totals and who else writes works.
CREATE OR REPLACE TABLE `your-project.your_dataset.mdpi_records_2026` AS
WITH ids AS (SELECT DISTINCT id FROM `your-project.your_dataset.mdpi_items_2026`)
SELECT t.orcid_identifier.path id,
  SUBSTR(t.history.submission_date, 1, 10) record_created,
  (SELECT a.country FROM UNNEST(t.person.addresses.addresses) a LIMIT 1) addr_country,
  (SELECT r.organization.address.country FROM UNNEST(t.activities.employments.groups) g, UNNEST(g.records) r
     ORDER BY r.display_index DESC LIMIT 1) emp_country,
  (SELECT COUNT(1) FROM UNNEST(t.activities.employments.groups) g, UNNEST(g.records) r) n_emp,
  (SELECT COUNT(1) FROM UNNEST(t.activities.works.groups) g, UNNEST(g.records) r) n_work_items,
  (SELECT COUNT(1) FROM UNNEST(t.activities.works.groups) g, UNNEST(g.records) r
     WHERE r.source.source_client_id.path = 'APP-WRQOUAK78G5F7GMD') n_mdpi_items,
  (SELECT COUNT(1) FROM UNNEST(t.activities.works.groups) g, UNNEST(g.records) r
     WHERE IFNULL(r.source.source_client_id.path, r.source.source_orcid.path) = t.orcid_identifier.path) n_self_items,
  (SELECT ARRAY_AGG(DISTINCT r.source.source_client_id.path IGNORE NULLS)
     FROM UNNEST(t.activities.works.groups) g, UNNEST(g.records) r
     WHERE r.source.source_client_id.path != 'APP-WRQOUAK78G5F7GMD') other_work_clients
FROM `ds-open-datasets.orcid.summaries_2026` t JOIN ids ON ids.id = t.orcid_identifier.path;
