-- How many MDPI-reached records carry MDPI reviews, works, or both
WITH p AS (SELECT id, LOGICAL_OR(kind='work') w, LOGICAL_OR(kind='peer_review') r FROM `your-project.your_dataset.mdpi_items_2026` GROUP BY id)
SELECT COUNT(1) records, COUNTIF(r) with_reviews, COUNTIF(w) with_works, COUNTIF(w AND r) works_and_reviews, COUNTIF(r AND NOT w) reviews_no_works FROM p
