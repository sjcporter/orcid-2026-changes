-- Do publisher review assertions count each round of review separately? Sample external ids of review items by source (no ORCID iDs output).
SELECT IFNULL(r.source.source_client_id.path, r.source.source_orcid.path) src, x.type,
  REGEXP_REPLACE(x.value, r'[0-9]', '9') pattern, COUNT(1) n, ANY_VALUE(x.value) example
FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.peer_reviews.groups) g0, UNNEST(g0.groups) w, UNNEST(w.records) r,
  UNNEST(r.external_ids.identifiers) x
WHERE IFNULL(r.source.source_client_id.path, r.source.source_orcid.path) IN
  ('0000-0002-7423-0090', 'APP-UWGNMZLSYSXCJTL3', 'APP-945VYTN20C7BZXYT', '0000-0003-2551-3059', 'APP-WRQOUAK78G5F7GMD')
GROUP BY 1, 2, 3 QUALIFY ROW_NUMBER() OVER (PARTITION BY src ORDER BY n DESC) <= 4
ORDER BY src, n DESC
