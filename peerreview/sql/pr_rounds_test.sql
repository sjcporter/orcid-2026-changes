-- Review-rounds test. For each reviewer's live integration review items (created and completed 2024-2025, Web of Science excluded),
-- ordered by the date the item was written to ORCID: how often is the next review for the same journal, by gap?
-- Revision rounds would show as an excess of same-journal pairs at gaps of a few weeks, above the share at long gaps.
-- Pairs created on the same day are left out (bulk loads).
WITH m AS (
  SELECT issn, ARRAY_AGG(STRUCT(jid, title, publisher) ORDER BY n DESC LIMIT 1)[OFFSET(0)] j FROM (
    SELECT x issn, jid, title, publisher, (SELECT SUM(articles + unclassified) FROM UNNEST(by_year)) n
    FROM `your-project.your_dataset.pr_dim_journals`, UNNEST(issns) x)
  GROUP BY issn),
i AS (
  SELECT p.id, p.src, m.j.jid, m.j.title, m.j.publisher, p.created
  FROM `your-project.your_dataset.pr_items_dated_2026` p JOIN m USING (issn)
  WHERE p.src NOT IN ('APP-1DSJAQCZ1PW1VN5X', 'APP-PIPD3W8Z8DY9GESR') AND p.src != p.id
    AND p.yr BETWEEN 2024 AND 2025 AND p.created BETWEEN '2024-01-01' AND '2025-12-31'),
pairs AS (
  SELECT id, publisher, title, jid,
    LEAD(jid) OVER w next_jid, DATE_DIFF(LEAD(created) OVER w, created, DAY) gap
  FROM i WINDOW w AS (PARTITION BY id ORDER BY created, jid))
SELECT IF(@ehj, title, publisher) grp,
  CASE WHEN gap <= 7 THEN '01 1-7d' WHEN gap <= 14 THEN '02 8-14d' WHEN gap <= 28 THEN '03 15-28d' WHEN gap <= 56 THEN '04 29-56d'
       WHEN gap <= 91 THEN '05 57-91d' WHEN gap <= 182 THEN '06 92-182d' WHEN gap <= 365 THEN '07 183-365d' ELSE '08 366d+' END gap_band,
  COUNT(1) pairs, ROUND(100 * COUNTIF(next_jid = jid) / COUNT(1), 1) pct_same_journal
FROM pairs
WHERE gap >= 1 AND (NOT @ehj OR title = 'European Heart Journal')
  AND (@ehj OR publisher IN ('Elsevier', 'Springer Nature', 'American Chemical Society (ACS)', 'Oxford University Press (OUP)',
                            'MDPI', 'Public Library of Science (PLoS)', 'Wiley'))
GROUP BY 1, 2 ORDER BY 1, 2
