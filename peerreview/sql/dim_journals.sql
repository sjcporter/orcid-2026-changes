-- Dimensions journals: print and electronic ISSNs, publisher and peer-reviewed articles a year, 2015-2026.
-- articles = research and review articles; unclassified = journal articles with no document classification, counted separately so both versions can be shown.
CREATE OR REPLACE TABLE `your-project.your_dataset.pr_dim_journals` AS
WITH p AS (
  SELECT journal.id jid, ANY_VALUE(journal.title) title, year,
    APPROX_TOP_COUNT(publisher.name, 1)[SAFE_OFFSET(0)].value publisher,
    -- print and electronic ISSNs, from both the journal and source fields; IFNULL because an all-NULL ARRAY_AGG is NULL, not empty
    IFNULL(ARRAY_AGG(DISTINCT REPLACE(UPPER(journal.issn), '-', '') IGNORE NULLS), []) issn,
    IFNULL(ARRAY_AGG(DISTINCT REPLACE(UPPER(journal.eissn), '-', '') IGNORE NULLS), []) eissn,
    IFNULL(ARRAY_AGG(DISTINCT REPLACE(UPPER(source.issn), '-', '') IGNORE NULLS), []) sissn,
    IFNULL(ARRAY_AGG(DISTINCT REPLACE(UPPER(source.eissn), '-', '') IGNORE NULLS), []) seissn,
    COUNTIF(document_type.classification IN ('RESEARCH_ARTICLE', 'REVIEW_ARTICLE')) articles,
    COUNTIF(document_type.classification IS NULL) unclassified
  FROM `dimensions-ai.data_analytics.publications`
  WHERE type = 'article' AND (document_type.classification IN ('RESEARCH_ARTICLE', 'REVIEW_ARTICLE') OR document_type.classification IS NULL)
    AND journal.id IS NOT NULL AND year BETWEEN 2015 AND 2026
  GROUP BY jid, year)
, j AS (
  SELECT jid, ANY_VALUE(title) title,
    APPROX_TOP_COUNT(publisher, 1)[SAFE_OFFSET(0)].value publisher,
    ARRAY_CONCAT_AGG(ARRAY_CONCAT(issn, eissn, sissn, seissn)) issns_all,
    ARRAY_AGG(STRUCT(year, articles, unclassified) ORDER BY year) by_year
  FROM p GROUP BY jid)
SELECT jid, title, publisher, ARRAY(SELECT DISTINCT x FROM UNNEST(issns_all) x) issns, by_year FROM j
