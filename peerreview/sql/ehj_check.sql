-- European Heart Journal: which ISSNs and sources its ORCID review items come from, 2024-2025.
SELECT p.issn, p.src, ANY_VALUE(p.convening_org) org, COUNT(1) items, COUNT(DISTINCT p.id) reviewers
FROM `your-project.your_dataset.pr_items_dated_2026` p
JOIN (SELECT x issn FROM `your-project.your_dataset.pr_dim_journals`, UNNEST(issns) x WHERE title = 'European Heart Journal') USING (issn)
WHERE p.yr BETWEEN 2024 AND 2025 GROUP BY 1, 2 ORDER BY items DESC
