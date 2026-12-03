-- All 2026 records with at least one work: country and whether MDPI / an institutional system writes to it.
CREATE OR REPLACE TABLE `your-project.your_dataset.mdpi_baseline_2026` AS
SELECT t.orcid_identifier.path id,
  COALESCE(
    (SELECT r.organization.address.country FROM UNNEST(t.activities.employments.groups) g, UNNEST(g.records) r
       ORDER BY r.display_index DESC LIMIT 1),
    (SELECT a.country FROM UNNEST(t.person.addresses.addresses) a LIMIT 1)) country,
  EXISTS(SELECT 1 FROM UNNEST(t.activities.works.groups) g, UNNEST(g.records) r
     WHERE r.source.source_client_id.path = 'APP-WRQOUAK78G5F7GMD') mdpi
FROM `ds-open-datasets.orcid.summaries_2026` t
WHERE EXISTS(SELECT 1 FROM UNNEST(t.activities.works.groups) g, UNNEST(g.records) r WHERE r.source.source_name IS NOT NULL);
