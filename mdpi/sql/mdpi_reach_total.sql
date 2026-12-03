-- Records with works reached by MDPI and by institutional or national systems, 2026 file.
WITH sys AS (
  SELECT DISTINCT id FROM `your-project.your_dataset.orcid_inst_pairs` WHERE in_2026
  UNION DISTINCT SELECT id FROM `your-project.your_dataset.national_ids_2026`)
SELECT COUNT(1) records_with_works, COUNTIF(mdpi) mdpi, COUNTIF(sys.id IS NOT NULL) inst, COUNTIF(mdpi AND sys.id IS NULL) mdpi_no_inst
FROM `your-project.your_dataset.mdpi_baseline_2026` b LEFT JOIN sys USING (id)
