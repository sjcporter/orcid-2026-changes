-- Reviews by MDPI's, Springer Nature's and Elsevier's own integrations, and their reviewers' career start and country, 2026 file.
CREATE OR REPLACE TABLE `your-project.your_dataset.pub_review_items_2026` AS
WITH g AS (SELECT * FROM UNNEST([
  STRUCT('APP-WRQOUAK78G5F7GMD' AS client, 'MDPI' AS publisher),
  ('APP-945VYTN20C7BZXYT', 'Springer Nature'), ('0000-0003-1952-7139', 'Springer Nature'), ('APP-GBMYP31RJF9ISSZB', 'Springer Nature'),
  ('0000-0002-7423-0090', 'Elsevier')]))
SELECT g.publisher, t.orcid_identifier.path id, SAFE_CAST(r.completion_date.year AS INT64) yr
FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.peer_reviews.groups) g0, UNNEST(g0.groups) w, UNNEST(w.records) r
JOIN g ON g.client = IFNULL(r.source.source_client_id.path, r.source.source_orcid.path);

CREATE OR REPLACE TABLE `your-project.your_dataset.pub_reviewer_people_2026` AS
WITH ids AS (SELECT DISTINCT id FROM `your-project.your_dataset.pub_review_items_2026`)
SELECT t.orcid_identifier.path id,
  (SELECT MIN(SAFE_CAST(r.publication_date.year AS INT64)) FROM UNNEST(t.activities.works.groups) g, UNNEST(g.records) r
     WHERE SAFE_CAST(r.publication_date.year AS INT64) BETWEEN 1950 AND 2026) first_pub_yr,
  COALESCE(
    (SELECT r.organization.address.country FROM UNNEST(t.activities.employments.groups) g, UNNEST(g.records) r ORDER BY r.display_index DESC LIMIT 1),
    (SELECT a.country FROM UNNEST(t.person.addresses.addresses) a LIMIT 1)) country
FROM `ds-open-datasets.orcid.summaries_2026` t JOIN ids ON ids.id = t.orcid_identifier.path;
