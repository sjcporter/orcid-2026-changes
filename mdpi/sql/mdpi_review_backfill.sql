-- MDPI review records split by timing (retrospective vs at-the-time), and whether Web of Science
-- already holds a review for the same researcher x journal x completion year (and whether it got there first)
WITH m AS (SELECT DISTINCT id_types issn FROM `your-project.your_dataset.mdpi_items_2026` WHERE kind='peer_review'),
r AS (
  SELECT t.orcid_identifier.path id, r.review_group_id issn, r.completion_date.year yr,
    SAFE.PARSE_DATE('%Y-%m', r.completion_date.year||'-'||r.completion_date.month) done,
    DATE(SUBSTR(r.created_date,1,10)) created,
    CASE WHEN r.source.source_client_id.path = 'APP-WRQOUAK78G5F7GMD' THEN 'mdpi'
         WHEN r.source.source_client_id.path IN ('APP-1DSJAQCZ1PW1VN5X','APP-PIPD3W8Z8DY9GESR') THEN 'wos' END route
  FROM `ds-open-datasets.orcid.summaries_2026` t, UNNEST(t.activities.peer_reviews.groups) g0, UNNEST(g0.groups) g, UNNEST(g.records) r
  JOIN m ON m.issn = r.review_group_id),
w AS (SELECT id, issn, yr, MIN(created) wos_first FROM r WHERE route='wos' GROUP BY 1,2,3),
x AS (
  SELECT r.*, w.wos_first,
    CASE WHEN r.done < DATE '2021-01-01' THEN 'a: completed before feed (pre-2021)'
         WHEN DATE_DIFF(r.created, r.done, MONTH) > 6 THEN 'b: 2021+, written >6 months after completion'
         ELSE 'c: written within 6 months (at the time)' END timing
  FROM r LEFT JOIN w USING (id, issn, yr) WHERE route='mdpi')
SELECT timing, COUNT(1) n,
  ROUND(COUNTIF(wos_first IS NOT NULL)/COUNT(1),3) wos_also,
  ROUND(COUNTIF(wos_first < created)/COUNT(1),3) wos_first,
  ROUND(COUNTIF(wos_first >= created)/COUNT(1),3) wos_later
FROM x GROUP BY 1 ORDER BY 1
