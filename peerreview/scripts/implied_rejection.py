"""Implied rejection after review, from pr_journals.csv (2024-2025, journals with >= 500 peer-reviewed articles).
Assumes one ORCID review item per reviewer per manuscript (no rounds) and two reviewers per manuscript, so
manuscripts reviewed = reviews / 2 and implied rejection after review = 1 - articles / manuscripts reviewed.
Only journals where at least 90% of reviews arrive through the publisher's own integration, so the count is close to complete;
reviewers without a public ORCID record still make it an underestimate. Desk rejections are never reviewed, so they are not seen."""
import csv
rows = [r for r in csv.DictReader(open('pr_journals.csv'))
        if r['pct_via_integration'] and float(r['pct_via_integration']) >= 90]
out = []
for r in rows:
    rpa = float(r['reviews_per_article'])
    ms = rpa / 2
    out.append({**r, 'manuscripts_reviewed_per_article': round(ms, 2),
                'implied_rejection_after_review_pct': round(100 * (1 - 1 / ms), 1) if ms > 1 else ''})
out.sort(key=lambda r: -r['manuscripts_reviewed_per_article'])
with open('implied_rejection.csv', 'w', newline='') as fh:
    w = csv.DictWriter(fh, fieldnames=list(out[0]))
    w.writeheader(); w.writerows(out)
print(len(out), 'integration journals;', sum(1 for r in out if r['implied_rejection_after_review_pct'] != ''), 'with more than one manuscript reviewed per article')
for r in out[:25]:
    print(f"{r['implied_rejection_after_review_pct']:>5} {r['manuscripts_reviewed_per_article']:>5} {r['articles']:>5}  {r['publisher'][:18]:18} | {r['title'][:58]}")
