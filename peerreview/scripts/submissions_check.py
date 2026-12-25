"""Cross-check the published-article benchmark against what publishers say about submissions.
Expected reviews per published article = (submissions per published article) x (share sent to review) x 2.7,
where 2.7 is Publons' completed reviews per manuscript sent for review (Global State of Peer Review, 2018).
The share sent to review is not published, so a range of 40-60% is used. Observed = recorded open reviews per
published article in 2025, re-reviews removed (pr_publisher_years_adj.csv).
Sources: Elsevier, 4.2M submissions and 795k published in 2025 (elsevier.com research integrity page);
PLOS ONE acceptance 30.74%, Jan-Jun 2023 cohort (journals.plos.org/plosone/s/journal-information);
ACS publishes neither figure; 25% is an unofficial estimate for its large journals, shown for illustration only."""
import csv
REVIEWS_PER_REVIEWED = 2.7
SENT = (0.4, 0.6)
pubs = {'Elsevier': ('Elsevier', 4.2e6 / 795e3, 'Elsevier, 2025 submissions and articles'),
        'Public Library of Science (PLoS)': ('PLOS', 1 / 0.3074, 'PLOS ONE acceptance rate, 2023 cohort'),
        'American Chemical Society (ACS)': ('ACS', 1 / 0.25, 'unofficial estimate, illustration only')}
obs = {r['publisher']: r for r in csv.DictReader(open('pr_publisher_years_adj.csv')) if r['year'] == '2025'}
out = []
for p, (name, subs_per_pub, basis) in pubs.items():
    o = float(obs[p]['open_reviews_adj']) / float(obs[p]['articles'])
    exp_lo, exp_hi = (subs_per_pub * s * REVIEWS_PER_REVIEWED for s in SENT)
    out.append({'publisher': name, 'basis': basis, 'submissions_per_article': round(subs_per_pub, 2),
                'observed_per_article': round(o, 2), 'expected_low': round(exp_lo, 1), 'expected_high': round(exp_hi, 1),
                'coverage_low_pct': round(100 * o / exp_hi), 'coverage_high_pct': round(100 * o / exp_lo)})
    print(out[-1])
with open('submissions_check.csv', 'w', newline='') as fh:
    w = csv.DictWriter(fh, fieldnames=list(out[0])); w.writeheader(); w.writerows(out)
