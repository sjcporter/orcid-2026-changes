-- ORCID peer reviews matched to Dimensions journals by ISSN, with double assertions removed.
-- The same review can be on a record twice: once from the publisher's integration and once from Web of Science (Publons).
-- The data file doesn't identify the manuscript, so for each reviewer, journal and completion year we count each source's
-- reviews and keep the largest: 3 from the publisher and 2 from Web of Science count as 3.
CREATE OR REPLACE TABLE `your-project.your_dataset.pr_dedup_2026` AS
WITH m AS (  -- ISSN to journal; where an ISSN is on more than one journal, the one with most articles
  SELECT issn, ARRAY_AGG(jid ORDER BY n DESC LIMIT 1)[OFFSET(0)] jid FROM (
    SELECT x issn, jid, (SELECT SUM(articles + unclassified) FROM UNNEST(by_year)) n
    FROM `your-project.your_dataset.pr_dim_journals`, UNNEST(issns) x)
  GROUP BY issn),
i AS (
  SELECT p.id, m.jid, p.yr,
    CASE WHEN p.src IN ('APP-1DSJAQCZ1PW1VN5X', 'APP-PIPD3W8Z8DY9GESR') THEN 'wos'
         WHEN p.src = p.id THEN 'self' ELSE 'integration' END route,
    p.src
  FROM `your-project.your_dataset.pr_items_2026` p
  JOIN m ON m.issn = REPLACE(p.issn_raw, '-', '')),
s AS (SELECT id, jid, yr, route, src, COUNT(1) n FROM i GROUP BY 1, 2, 3, 4, 5)
SELECT id, jid, yr, MAX(n) reviews,
  SUM(IF(route = 'integration', n, 0)) n_integration, SUM(IF(route = 'wos', n, 0)) n_wos, SUM(IF(route = 'self', n, 0)) n_self,
  SUM(n) items
FROM s GROUP BY 1, 2, 3
