-- MDPI's works: is the same DOI on the same record also written by Crossref's auto-update (or by the researcher)?
-- DOIs compared lower-cased. Only MDPI's own prefixes (10.3390 journals, 10.20944 Preprints.org).
WITH w AS (
  SELECT t.orcid_identifier.path id,
    LOWER((SELECT e.value FROM UNNEST(r.external_ids.identifiers) e WHERE e.type = 'doi' LIMIT 1)) doi,
    IFNULL(r.source.source_client_id.path, r.source.source_orcid.path) src,
    t.orcid_identifier.path = IFNULL(r.source.source_client_id.path, r.source.source_orcid.path) is_self,
    SAFE_CAST(r.publication_date.year AS INT64) yr
  FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.works.groups) g, UNNEST(g.records) r),
k AS (
  SELECT id, doi,
    LOGICAL_OR(src = 'APP-WRQOUAK78G5F7GMD') mdpi,
    LOGICAL_OR(src = '0000-0001-9884-1913') crossref,
    LOGICAL_OR(is_self) self,
    LOGICAL_OR(src NOT IN ('APP-WRQOUAK78G5F7GMD', '0000-0001-9884-1913') AND NOT is_self) other,
    MAX(IF(src = 'APP-WRQOUAK78G5F7GMD', yr, NULL)) yr
  FROM w WHERE REGEXP_CONTAINS(doi, r'^10\.(3390|20944)/') GROUP BY 1, 2)
SELECT IFNULL(CAST(yr AS STRING), 'none') pub_year, COUNT(1) mdpi_works,
  COUNTIF(NOT crossref) not_crossref, COUNTIF(crossref) also_crossref,
  COUNTIF(NOT crossref AND NOT self AND NOT other) mdpi_alone,
  COUNTIF(self) also_self, COUNTIF(other) also_other
FROM k WHERE mdpi GROUP BY ROLLUP(pub_year) ORDER BY pub_year
