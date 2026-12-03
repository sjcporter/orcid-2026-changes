-- What MDPI wrote, by kind and type
SELECT kind, wtype, COUNT(1) n, COUNT(DISTINCT id) ids FROM `your-project.your_dataset.mdpi_items_2026` GROUP BY 1,2 ORDER BY n DESC
