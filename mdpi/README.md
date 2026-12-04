# MDPI on ORCID

The fourth post: what MDPI's ORCID integration writes to public records in the ORCID Public Data File 2026, how far it reaches compared with other publishers and with institutional and national research systems, and who its peer reviewers are. The post is on the site at [#blog-mdpi](https://sjcporter.github.io/orcid-2026-changes/#blog-mdpi).

## Findings

- **The biggest publisher integration on ORCID.** MDPI's own integration (client `APP-WRQOUAK78G5F7GMD`) has written to 1.38M public records: 4.04M works, 1.06M peer reviews and 434k SciProfiles IDs. Counting works and reviews, it reaches 1.31M records, ahead of Springer Nature (1.02M) and Elsevier (1.01M), whose integrations write only peer reviews. MDPI is the only large publisher writing its own articles to records; the next is AAAS (Science), with works on 63k.
- **Only MDPI's own output.** Every work is on MDPI's DOI prefixes (10.3390 journals, 10.20944 Preprints.org), every review is for an MDPI journal, and it writes no affiliations.
- **Not a copy of Crossref.** 24.5% of MDPI's works aren't also written to the same record by Crossref's auto-update, and for 20.2% MDPI is the only source of that DOI on the record. The share is 22–27% in every publication year.
- **Written as it happens.** 97.6% of articles reach ORCID in the year they are published; the average one is 3.0 years old. The review feed began in January 2021 and loaded older reviews back to 2010.
- **More records than every institutional and national system combined.** MDPI writes works to 1.28M records with works, against 587k for 745 institutional systems and 8 national systems together (2.2×). 90% of the records MDPI reaches get nothing from such a system, and for 14% MDPI's are the only works. Romania 46% against 0.4%, Greece 45% against 4%, Italy 42% against 13%; Portugal 26% against 69%, Denmark 15% against 57%.
- **Peer review by two routes.** Reviews of MDPI journals reach 121k researchers through MDPI's own feed and 87.6k through Web of Science; 33k get both. 65% of the reviews MDPI loaded from before its feed began have no Web of Science equivalent.
- **A few frequent reviewers do most of it**, as at Elsevier. 10.3% of MDPI's reviewers have more than 20 reviews from its feed and hold 62% of its review records (Elsevier 8.7% and 56%, Springer Nature 2.3% and 25%); 37% have a single review. Median 2, mean 8.8, 90th percentile 21 (`review_histogram.sql`).
- **MDPI's reviewing has concentrated over time; Springer Nature's hasn't.** By year of review, MDPI's feed carries about 20k reviewers a year since 2023 (77k in 2021), with 7.8 reviews each in 2025 against 3.0 in 2021. Springer Nature: 270–290k a year, about two each. Elsevier (feed from 2023): growing, 3.3 to 4.9 each. China's share of reviewers is rising and southern and eastern Europe's falling at all three (`pub_reviewers.sql`, `pub_reviewer_profile_by_year.sql`).
- **Reviewers are further into their careers** (within public ORCID records): a median 14 years since first publication, against 7 for MDPI authors who don't review. 25% of those authors are past the reviewers' median, 2.4 for every reviewer on MDPI's feed.

## Layout

- `sql/` – BigQuery SQL, in the order it runs. Sandbox tables are written as `your-project.your_dataset.*`.
  - `mdpi_items.sql` builds the item table (every item MDPI's client wrote) and the per-record table.
  - `mdpi_baseline.sql`, `national_ids.sql`, `mdpi_reach_total.sql`, `mdpi_country.sql` give reach against institutional and national systems. The institutional systems table (`orcid_inst_pairs`) is built by `aff/sql/inst_pairs.sql`.
  - `publisher_reach.sql` ranks publishers' own integrations; `mdpi_crossref_overlap.sql` compares MDPI's works with Crossref's auto-update on the same record (DOIs lower-cased).
  - `mdpi_review_*.sql` cover the review routes and the late-loaded reviews, `review_histogram.sql` the reviews per reviewer for MDPI, Springer Nature and Elsevier, and `pub_reviewers.sql` with `pub_reviewer_profile_by_year.sql` how their reviewers change by year (`reviewer_profile_by_year.sql` is the MDPI-only version); `mdpi_reviewers.sql` builds the researcher table used by `mdpi_reviewer_*.sql` and `mdpi_author_senior.sql`.
- `data/` – aggregate outputs, one CSV per query. No table here holds individual iDs; the iDs in `publisher_reach.sql` and `mdpi_review_issn.csv` are organisations' source accounts.

## Definitions

- **MDPI's items**: everything with source client `APP-WRQOUAK78G5F7GMD` in the public works, peer review and person identifier sections.
- **Institutional systems**: the 745 ORCID integrations run by a university, hospital or research institute, classified in the first post. **National systems**: CIÊNCIAVITAE and Authenticus (Portugal), the National Information Processing Institute (Poland), CONCYTEC (Peru), iAuthor (Taiwan), the National Institute of Informatics (Japan), Registro de Producción Intelectual and the Higher Council for Science and Technology. A record is reached if the system wrote any item to it in the 2026 file.
- **Country**: the latest employment entry's country, or the record's address where there is none.
- **Publication age**: 2026 minus the earliest dated work on the record, from any source.
- **Review overlap**: matched on researcher, journal (ISSN) and completion year, because the data file doesn't name the manuscript; an upper bound.
