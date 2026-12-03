-- Per country: records with works, reached by MDPI, reached by an institutional or national system (any item, 2026)
WITH sys AS (
  SELECT DISTINCT id FROM `your-project.your_dataset.orcid_inst_pairs` WHERE in_2026
  UNION DISTINCT SELECT id FROM `your-project.your_dataset.national_ids_2026`),
b AS (SELECT b.*, sys.id IS NOT NULL has_inst FROM `your-project.your_dataset.mdpi_baseline_2026` b LEFT JOIN sys USING (id))
SELECT IFNULL(country,'(none)') country, COUNT(1) with_works, COUNTIF(mdpi) mdpi, COUNTIF(has_inst) inst,
  COUNTIF(mdpi AND NOT has_inst) mdpi_no_inst,
  ROUND(COUNTIF(mdpi)/COUNT(1),3) mdpi_reach, ROUND(COUNTIF(has_inst)/COUNT(1),3) inst_reach,
  ROUND(COUNTIF(mdpi)/NULLIF(COUNTIF(has_inst),0),1) mdpi_per_inst
FROM b GROUP BY 1 HAVING with_works >= 20000 ORDER BY mdpi DESC
