-- Who writes peer reviews for MDPI journals: source client, assertion origin, convening org
SELECT r.source.source_client_id.path client, r.source.source_name source_name,
  r.source.assertion_origin_client_id.path origin_client, r.source.assertion_origin_name origin_name,
  r.source.assertion_origin_orcid.path IS NOT NULL origin_is_person,
  (r.convening_organization.name LIKE '%MDPI%' OR r.convening_organization.name LIKE 'Multidisciplinary Digital%') mdpi_convened,
  COUNT(1) n
FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.peer_reviews.groups) g0, UNNEST(g0.groups) g, UNNEST(g.records) r
WHERE r.source.source_client_id.path = 'APP-WRQOUAK78G5F7GMD'
   OR r.convening_organization.name LIKE '%MDPI%' OR r.convening_organization.name LIKE 'Multidisciplinary Digital%'
GROUP BY 1,2,3,4,5,6 ORDER BY n DESC LIMIT 20
