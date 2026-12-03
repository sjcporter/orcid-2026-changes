-- Records that a national research information system wrote any item to, 2026 file.
CREATE OR REPLACE TABLE `your-project.your_dataset.national_ids_2026` AS
WITH nat AS (SELECT * FROM UNNEST([
  'APP-CO5OJTH11SC6AXRX',  -- CIÊNCIAVITAE (Portugal)
  'APP-KLRMSF76BCK7LGGG',  -- Authenticus (Portugal)
  'APP-GJC5MBEVXD14ERQ4',  -- National Information Processing Institute (Poland)
  'APP-ARRLT58WXFQFD4EQ',  -- CONCYTEC (Peru)
  '0000-0002-4493-4628',   -- iAuthor (Taiwan)
  '0000-0003-0212-1490',   -- National Institute of Informatics (Japan)
  'APP-TQEIZLF926N5R3OF',  -- Registro de Producción Intelectual
  'APP-JI0WX7K85A1Z9WQF'   -- Higher Council for Science and Technology
]) client),
s AS (
  SELECT t.orcid_identifier.path id, IFNULL(r.source.source_client_id.path, r.source.source_orcid.path) c FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.works.groups) g, UNNEST(g.records) r
  UNION ALL SELECT t.orcid_identifier.path, IFNULL(r.source.source_client_id.path, r.source.source_orcid.path) FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.fundings.groups) g, UNNEST(g.records) r
  UNION ALL SELECT t.orcid_identifier.path, IFNULL(r.source.source_client_id.path, r.source.source_orcid.path) FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.employments.groups) g, UNNEST(g.records) r
  UNION ALL SELECT t.orcid_identifier.path, IFNULL(r.source.source_client_id.path, r.source.source_orcid.path) FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.educations.groups) g, UNNEST(g.records) r
  UNION ALL SELECT t.orcid_identifier.path, IFNULL(r.source.source_client_id.path, r.source.source_orcid.path) FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.qualifications.groups) g, UNNEST(g.records) r
  UNION ALL SELECT t.orcid_identifier.path, IFNULL(r.source.source_client_id.path, r.source.source_orcid.path) FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.person.external_identifiers.identifiers) r
  UNION ALL SELECT t.orcid_identifier.path, IFNULL(r.source.source_client_id.path, r.source.source_orcid.path) FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.person.addresses.addresses) r
)
SELECT DISTINCT s.id FROM s JOIN nat ON nat.client = s.c;
