-- Field completeness of what MDPI's client writes (works, peer reviews, person external IDs), 2026 file
SELECT 'work' kind, COUNT(1) n,
  COUNTIF(r.title.title IS NOT NULL) title, COUNTIF(r.title.subtitle IS NOT NULL) subtitle,
  COUNTIF(r.journal_title IS NOT NULL) journal, COUNTIF(r.publication_date.year IS NOT NULL) pub_year,
  COUNTIF(r.publication_date.month IS NOT NULL) pub_month, COUNTIF(r.publication_date.day IS NOT NULL) pub_day,
  COUNTIF(r.url IS NOT NULL) url, COUNTIF(ARRAY_LENGTH(r.external_ids.identifiers) > 0) ext_ids,
  COUNTIF(EXISTS(SELECT 1 FROM UNNEST(r.external_ids.identifiers) e WHERE e.relationship = 'self')) rel_self,
  COUNTIF(r.visibility = 'public') public_vis,
  STRING_AGG(DISTINCT r.type) types, ANY_VALUE(r.journal_title) eg1, ANY_VALUE(r.url) eg2,
  ANY_VALUE((SELECT STRING_AGG(e.type||'='||e.value||' ('||IFNULL(e.relationship,'')||')') FROM UNNEST(r.external_ids.identifiers) e)) eg3
FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.works.groups) g, UNNEST(g.records) r
WHERE r.source.source_client_id.path = 'APP-WRQOUAK78G5F7GMD'
UNION ALL
SELECT 'peer_review', COUNT(1),
  COUNTIF(r.review_group_id IS NOT NULL), COUNTIF(r.reviewer_role IS NOT NULL),
  COUNTIF(r.convening_organization.name IS NOT NULL), COUNTIF(r.completion_date.year IS NOT NULL),
  COUNTIF(r.completion_date.month IS NOT NULL), COUNTIF(r.convening_organization.disambiguated_organization.identifier IS NOT NULL),
  COUNTIF(r.review_url IS NOT NULL), COUNTIF(ARRAY_LENGTH(r.external_ids.identifiers) > 0),
  COUNTIF(EXISTS(SELECT 1 FROM UNNEST(r.external_ids.identifiers) e WHERE e.relationship = 'self')),
  COUNTIF(r.visibility = 'public'),
  STRING_AGG(DISTINCT r.reviewer_role||'/'||r.review_type), ANY_VALUE(r.review_group_id),
  ANY_VALUE(r.convening_organization.disambiguated_organization.source||':'||r.convening_organization.disambiguated_organization.identifier),
  ANY_VALUE((SELECT STRING_AGG(e.type||' ('||IFNULL(e.relationship,'')||')') FROM UNNEST(r.external_ids.identifiers) e))
FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.peer_reviews.groups) g0, UNNEST(g0.groups) g, UNNEST(g.records) r
WHERE r.source.source_client_id.path = 'APP-WRQOUAK78G5F7GMD'
UNION ALL
SELECT 'external_id', COUNT(1), COUNTIF(r.type IS NOT NULL), NULL, COUNTIF(r.value IS NOT NULL), NULL, NULL, NULL,
  COUNTIF(r.url IS NOT NULL), NULL, COUNTIF(r.relationship = 'self'), COUNTIF(r.visibility = 'public'),
  STRING_AGG(DISTINCT r.type), NULL, REGEXP_REPLACE(ANY_VALUE(r.url), r'[0-9]+', 'N'), NULL
FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.person.external_identifiers.identifiers) r
WHERE r.source.source_client_id.path = 'APP-WRQOUAK78G5F7GMD'
