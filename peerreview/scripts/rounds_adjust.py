"""Estimate the share of each publisher's integration review items that are re-reviews of a revision (pr_rounds_publishers.csv).
For consecutive reviews by the same reviewer, the share whose next review is for the same journal drifts with the gap
(reviewer habit). Baseline: a straight line from the 1-14 day share to the 183-365 day share. Re-reviews show as same-journal
pairs above that line at 15-182 days, when revised manuscripts come back. Excess pairs / all pairs estimates the share of items
that are re-reviews. Publishers that write reviews in batches (almost no same-journal pairs under 28 days) can't be tested."""
import csv, collections
rows = list(csv.DictReader(open('pr_rounds_publishers.csv')))
by = collections.defaultdict(dict)
for r in rows:
    by[r['grp']][r['gap_band'][:2]] = (float(r['pct_same_journal']), int(r['pairs']))
out = []
for pub, b in by.items():
    total = sum(n for _, n in b.values())
    short_n = b['01'][1] + b['02'][1]
    short = (b['01'][0] * b['01'][1] + b['02'][0] * b['02'][1]) / short_n
    long_ = b['07'][0]
    batch = b['01'][0] < 5
    excess = 0.0
    for k, x in (('03', 3), ('04', 4), ('05', 5), ('06', 6)):
        base = short + (long_ - short) * (x - 1.5) / (7 - 1.5)
        excess += max(0.0, b[k][0] - base) / 100 * b[k][1]
    share = '' if batch else round(100 * excess / total, 1)
    out.append({'publisher': pub, 'pairs': total, 'short_pct': round(short, 1), 'long_pct': long_,
                'rereview_share_pct': share, 'testable': not batch})
    print(pub, out[-1])
with open('rounds_adjust.csv', 'w', newline='') as fh:
    w = csv.DictWriter(fh, fieldnames=list(out[0])); w.writeheader(); w.writerows(out)
