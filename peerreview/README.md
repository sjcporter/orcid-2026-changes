# How publishers register peer review on ORCID

Draft post on peer review items in the ORCID Public Data File 2026, ahead of ORCID's move to opt-out peer review recognition. It benchmarks open reviews against peer-reviewed articles in Dimensions, then describes six registration practices the data shows: review rounds, coverage by route, reviews of rejected manuscripts, dating, identifiers and double reporting. The post is not yet on the site.

## Findings

- **Fewer open reviews than published articles.** In 2025, public ORCID records hold 4.84M distinct open reviews against 6.10M peer-reviewed articles, a review-to-article ratio of 0.79 (0.17 in 2018). The ratio is not a coverage rate: reviews of rejected manuscripts have no article in the count.
- **Some publishers record each round of review.** Editorial Manager lets a journal write one ORCID item per submission or one per review. Estimated re-reviews are about 8% of Elsevier's items and 6% of OUP's, and under 1% of ACS's and MDPI's; they are removed from every later figure.
- **No integration is complete.** Elsevier (3.1), ACS (2.9) and PLOS (2.7) have ratios close to three, but checked against submissions they reach roughly half of their reviewing. Elsevier and PLOS ask each reviewer to opt in. MDPI, Springer Nature, OUP and Wiley feeds have ratios of 0.5 to 1.0.
- **Most reviews are dated to the year only**, which is Editorial Manager's default.
- **One publisher's identifiers link reviewers to each other.** A quarter of AIP Publishing's review identifiers are shared by the reviewers of one submission. Co-reviewers are 22 times as likely as chance to be co-authors (3.96% against 0.18% of distinct pairs). Reported in aggregate only.

## Layout

- `sql/` – BigQuery SQL. Sandbox tables are written as `your-project.your_dataset.*`. `pr_items.sql`, `dim_journals.sql` and `pr_dedup.sql` build the item, journal and de-duplicated review tables that the other queries read. The query that builds the table of AIP co-reviewer pairs is withheld: it would let anyone rebuild the network of anonymous reviewers.
- `scripts/` – `rounds_adjust.py` estimates re-review shares from `pr_rounds_test.sql` output, `rounds_apply.py` removes them from the benchmark, `submissions_check.py` compares Elsevier, PLOS and ACS with submission figures, and `implied_rejection.py` is an earlier exploration not used in the post.
- `data/` – aggregate outputs, one CSV per query or script. No table holds individual iDs; the iDs in `pr_id_sharing.csv` and `pr_date_precision.csv` are organisations' source accounts.
- `post/` – `template.html` and `build.py`, which reads `sql/`, `scripts/` and `data/` and writes the draft page (`python3 post/build.py`).

## Definitions

- **Open review**: a peer review item on a public ORCID record, matched to a journal through its review group ISSN against Dimensions' print and electronic ISSNs (97.8% match). The same review reported by a publisher and by Web of Science counts once: for each reviewer, journal and year, the larger of the sources' counts is kept.
- **Peer-reviewed article**: a Dimensions journal article classified as a research or review article, or with no classification.
- **Route**: a publisher's own integration, or Web of Science (Publons). On both, the reviewer opts in.
