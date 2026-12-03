-- Items MDPI wrote to ORCID, by the year each was created
SELECT CAST(SUBSTR(created,1,4) AS INT64) year, COUNTIF(kind='work') works, COUNTIF(kind='peer_review') reviews, COUNTIF(kind='external_id') sciprofiles_ids
FROM `your-project.your_dataset.mdpi_items_2026` GROUP BY 1 ORDER BY 1
