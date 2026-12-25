"""Apply the re-review shares (rounds_adjust.csv) to the benchmark: each testable publisher's integration reviews are
reduced by its re-review share. Publishers that can't be tested (batch writes) and Web of Science reviews are left as recorded.
Writes pr_publisher_years_adj.csv and pr_total_years_adj.csv."""
import csv
share = {r['publisher']: float(r['rereview_share_pct']) / 100 for r in csv.DictReader(open('rounds_adjust.csv')) if r['rereview_share_pct']}
py = list(csv.DictReader(open('pr_publisher_years.csv')))
removed = {}
for r in py:
    rev = float(r['open_reviews']); integ = rev * float(r['pct_via_integration'] or 0) / 100
    cut = integ * share.get(r['publisher'], 0)
    removed[r['year']] = removed.get(r['year'], 0) + cut
    r['open_reviews_adj'] = round(rev - cut)
    r['pct_open_adj'] = round(100 * (rev - cut) / (3 * float(r['articles'])), 1)
    r['pct_via_integration_adj'] = round(100 * (integ - cut) / (rev - cut), 1) if rev > cut else 0
with open('pr_publisher_years_adj.csv', 'w', newline='') as fh:
    w = csv.DictWriter(fh, fieldnames=list(py[0])); w.writeheader(); w.writerows(py)
ty = list(csv.DictReader(open('pr_total_years.csv')))
for r in ty:
    rev = float(r['open_reviews']); cut = removed.get(r['year'], 0); integ = rev * float(r['pct_via_integration']) / 100
    r['open_reviews_adj'] = round(rev - cut)
    r['pct_open_3_adj'] = round(100 * (rev - cut) / (3 * float(r['articles'])), 1)
    r['pct_open_2_adj'] = round(100 * (rev - cut) / (2 * float(r['articles'])), 1)
    r['pct_via_integration_adj'] = round(100 * (integ - cut) / (rev - cut), 1)
    print(r['year'], r['pct_open_3'], '->', r['pct_open_3_adj'], r['pct_open_2'], '->', r['pct_open_2_adj'], round(cut))
with open('pr_total_years_adj.csv', 'w', newline='') as fh:
    w = csv.DictWriter(fh, fieldnames=list(ty[0])); w.writeheader(); w.writerows(ty)
