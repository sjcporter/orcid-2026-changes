-- MDPI-journal reviewers (via MDPI's feed or Web of Science) and MDPI authors: academic age and country
CREATE OR REPLACE TABLE `your-project.your_dataset.mdpi_people_2026` AS
WITH m AS (SELECT DISTINCT id_types issn FROM `your-project.your_dataset.mdpi_items_2026` WHERE kind='peer_review'),
rv AS (
  SELECT t.orcid_identifier.path id,
    LOGICAL_OR(r.source.source_client_id.path = 'APP-WRQOUAK78G5F7GMD') via_mdpi,
    LOGICAL_OR(r.source.source_client_id.path IN ('APP-1DSJAQCZ1PW1VN5X','APP-PIPD3W8Z8DY9GESR')) via_wos,
    MIN(SAFE_CAST(r.completion_date.year AS INT64)) first_review_yr,
    MAX(SAFE_CAST(r.completion_date.year AS INT64)) last_review_yr
  FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.peer_reviews.groups) g0, UNNEST(g0.groups) g, UNNEST(g.records) r
  JOIN m ON m.issn = r.review_group_id GROUP BY 1),
au AS (SELECT DISTINCT id FROM `your-project.your_dataset.mdpi_items_2026` WHERE kind='work'),
ids AS (SELECT id FROM rv UNION DISTINCT SELECT id FROM au)
SELECT t.orcid_identifier.path id,
  IFNULL(rv.via_mdpi, FALSE) rev_mdpi, IFNULL(rv.via_wos, FALSE) rev_wos, au.id IS NOT NULL mdpi_author,
  rv.first_review_yr, rv.last_review_yr,
  (SELECT MIN(SAFE_CAST(r.publication_date.year AS INT64)) FROM UNNEST(t.activities.works.groups) g, UNNEST(g.records) r
     WHERE SAFE_CAST(r.publication_date.year AS INT64) BETWEEN 1950 AND 2026) first_pub_yr,
  COALESCE(
    (SELECT r.organization.address.country FROM UNNEST(t.activities.employments.groups) g, UNNEST(g.records) r ORDER BY r.display_index DESC LIMIT 1),
    (SELECT a.country FROM UNNEST(t.person.addresses.addresses) a LIMIT 1)) country
FROM `ds-open-datasets.orcid.summaries_2026` t
JOIN ids ON ids.id = t.orcid_identifier.path
LEFT JOIN rv ON rv.id = t.orcid_identifier.path
LEFT JOIN au ON au.id = t.orcid_identifier.path;
