"""Build the peer review registration draft post (HTML) from the analysis CSVs and SQL files.
Edit template.html, run this, then publish peer_review_registration.html to the draft artifact.
site/build_page.py also loads this file for SITE_CSS and SITE_ARTICLE, the post as it appears on the site (#blog-pr)."""
import csv, html, os, re, statistics
HERE = os.path.dirname(os.path.abspath(__file__))
A = os.path.dirname(HERE)  # analysis/peerreview
OUT = os.path.join(HERE, 'peer_review_registration.html')

def find(f):
    """Analysis folder (everything side by side) or repo layout (sql/, data/, scripts/)."""
    for d in ('', 'sql', 'data', 'scripts'):
        p = os.path.join(A, d, f)
        if os.path.exists(p): return p
    raise FileNotFoundError(f)
def rows(f): return list(csv.DictReader(open(find(f))))
def esc(s): return html.escape(str(s))
def fmt(n): return f"{int(round(float(n))):,}"

# Any project.dataset other than the public ORCID and Dimensions datasets is a private sandbox: shown as your-project.your_dataset.
SANDBOX = re.compile(r'`(?!ds-open-datasets\.|dimensions-ai\.|your-project\.)[\w-]+\.\w+\.')

def sql_panel(files, note=''):
    parts = []
    for f in files:
        s = open(find(f)).read()
        s = SANDBOX.sub('`your-project.your_dataset.', s)
        parts.append(f'<p class="sqlname">{esc(f)}</p><pre><code>{esc(s.strip())}</code></pre>')
    n = f'<p class="sqlnote">{esc(note)}</p>' if note else ''
    nq = sum(f.endswith('.sql') for f in files); npy = len(files) - nq
    bits = ([f'{nq} {"query" if nq == 1 else "queries"}'] if nq else []) + ([f'{npy} {"script" if npy == 1 else "scripts"}'] if npy else [])
    return f'<details class="sql"><summary>SQL ({", ".join(bits)})</summary>{n}{"".join(parts)}</details>'

# ---------- chart helpers (SVG, one scale per chart) ----------
def line_chart(series, xs, ymax, yticks, w=680, h=300, unit='%', label_w=150, dashed=(), dp=0):
    L, R, T, B = 44, label_w, 16, 34
    pw, ph = w - L - R, h - T - B
    X = lambda i: L + pw * i / (len(xs) - 1)
    Y = lambda v: T + ph * (1 - v / ymax)
    g = [f'<svg viewBox="0 0 {w} {h}" role="img" class="chart">']
    for t in yticks:
        g.append(f'<line x1="{L}" x2="{L+pw}" y1="{Y(t):.1f}" y2="{Y(t):.1f}" class="grid"/>'
                 f'<text x="{L-8}" y="{Y(t)+4:.1f}" class="tick" text-anchor="end">{t}{unit}</text>')
    for i, x in enumerate(xs):
        g.append(f'<text x="{X(i):.1f}" y="{h-12}" class="tick" text-anchor="middle">{esc(x)}</text>')
    ends = []
    for name, vals, cls in series:
        pts = [(X(i), Y(v)) for i, v in enumerate(vals) if v is not None]
        d = ' '.join(f'{"M" if k==0 else "L"}{x:.1f},{y:.1f}' for k, (x, y) in enumerate(pts))
        dash = ' stroke-dasharray="5 4"' if name in dashed else ''
        g.append(f'<path d="{d}" class="ln {cls}"{dash}/>')
        g.append(f'<circle cx="{pts[-1][0]:.1f}" cy="{pts[-1][1]:.1f}" r="3.5" class="dot {cls}"/>')
        ends.append([pts[-1][1], name, cls, vals[-1]])
    ends.sort()
    for k in range(1, len(ends)):  # keep end labels 14px apart
        if ends[k][0] - ends[k-1][0] < 14: ends[k][0] = ends[k-1][0] + 14
    for y, name, cls, v in ends:
        g.append(f'<text x="{L+pw+8}" y="{y+4:.1f}" class="lab {cls}t">{esc(name)} {v:.{dp}f}{unit}</text>')
    g.append('</svg>')
    return ''.join(g)

def hbar_split(items, xmax, xticks, w=680, row=26, label_w=170, unit='%', dp=0, ref=None, ref_label=''):
    """items: (label, part_a, part_b) stacked horizontally; a = integration, b = Web of Science/other."""
    L, R, T = label_w, 60, 8
    pw = w - L - R
    h = T + row * len(items) + 30
    X = lambda v: L + pw * min(v, xmax) / xmax
    g = [f'<svg viewBox="0 0 {w} {h}" role="img" class="chart">']
    for t in xticks:
        g.append(f'<line x1="{X(t):.1f}" x2="{X(t):.1f}" y1="{T}" y2="{T+row*len(items)}" class="grid"/>'
                 f'<text x="{X(t):.1f}" y="{T+row*len(items)+18}" class="tick" text-anchor="middle">{t}{unit}</text>')
    for k, (lab, a, b) in enumerate(items):
        y = T + k * row + 4
        g.append(f'<text x="{L-10}" y="{y+13}" class="cat" text-anchor="end">{esc(lab)}</text>')
        g.append(f'<rect x="{L}" y="{y}" width="{X(a)-L:.1f}" height="{row-10}" class="integ"/>')
        g.append(f'<rect x="{X(a):.1f}" y="{y}" width="{X(a+b)-X(a):.1f}" height="{row-10}" class="wos"/>')
        g.append(f'<text x="{X(a+b)+6:.1f}" y="{y+13}" class="val">{a+b:.{dp}f}{unit}</text>')
    if ref is not None:
        g.append(f'<line x1="{X(ref):.1f}" x2="{X(ref):.1f}" y1="{T}" y2="{T+row*len(items)}" class="grid" style="stroke:var(--ink)" stroke-dasharray="4 4"/>'
                 f'<text x="{X(ref)+4:.1f}" y="{T+row*len(items)-6}" class="tick">{esc(ref_label)}</text>')
    g.append('</svg>')
    return ''.join(g)

def vbars(labels, vals, ymax, yticks, w=680, h=260, cls='integ', unit=''):
    L, R, T, B = 44, 10, 16, 40
    pw, ph = w - L - R, h - T - B
    bw = pw / len(vals)
    Y = lambda v: T + ph * (1 - v / ymax)
    g = [f'<svg viewBox="0 0 {w} {h}" role="img" class="chart">']
    for t in yticks:
        g.append(f'<line x1="{L}" x2="{L+pw}" y1="{Y(t):.1f}" y2="{Y(t):.1f}" class="grid"/>'
                 f'<text x="{L-8}" y="{Y(t)+4:.1f}" class="tick" text-anchor="end">{t}{unit}</text>')
    for i, (lab, v) in enumerate(zip(labels, vals)):
        x = L + i * bw + bw * 0.15
        c = cls[i] if isinstance(cls, list) else cls
        g.append(f'<rect x="{x:.1f}" y="{Y(v):.1f}" width="{bw*0.7:.1f}" height="{Y(0)-Y(v):.1f}" class="{c}"/>')
        g.append(f'<text x="{x+bw*0.35:.1f}" y="{Y(v)-6:.1f}" class="val" text-anchor="middle">{v:g}</text>')
        g.append(f'<text x="{x+bw*0.35:.1f}" y="{h-20}" class="tick" text-anchor="middle">{esc(lab)}</text>')
    g.append('</svg>')
    return ''.join(g)

def grouped_bars(groups, series, ymax, yticks, w=680, h=280, unit='%'):
    """groups: x labels; series: (name, values, cls), drawn as adjacent bars within each group."""
    L, R, T, B = 44, 10, 12, 40
    pw, ph = w - L - R, h - T - B
    gw = pw / len(groups); bw = gw * 0.8 / len(series)
    Y = lambda v: T + ph * (1 - v / ymax)
    g = [f'<svg viewBox="0 0 {w} {h}" role="img" class="chart">']
    for t in yticks:
        g.append(f'<line x1="{L}" x2="{L+pw}" y1="{Y(t):.1f}" y2="{Y(t):.1f}" class="grid"/>'
                 f'<text x="{L-8}" y="{Y(t)+4:.1f}" class="tick" text-anchor="end">{t}{unit}</text>')
    for i, lab in enumerate(groups):
        x0 = L + i * gw + gw * 0.1
        for k, (name, vals, cls) in enumerate(series):
            v = vals[i]
            if v is None: continue
            g.append(f'<rect x="{x0 + k*bw:.1f}" y="{Y(v):.1f}" width="{bw*0.9:.1f}" height="{Y(0)-Y(v):.1f}" class="{cls}"><title>{esc(name)} {esc(lab)}: {v:.1f}{unit}</title></rect>')
        g.append(f'<text x="{L + i*gw + gw/2:.1f}" y="{h-20}" class="tick" text-anchor="middle">{esc(lab)}</text>')
    g.append(f'<text x="{L + pw/2:.1f}" y="{h-4}" class="tick" text-anchor="middle">days between a reviewer\'s consecutive reviews</text>')
    g.append('</svg>')
    return ''.join(g)

# ---------- data ----------
short = {'Institute of Electrical and Electronics Engineers (IEEE)': 'IEEE', 'American Chemical Society (ACS)': 'ACS',
         'Oxford University Press (OUP)': 'OUP', 'Public Library of Science (PLoS)': 'PLOS', 'SAGE Publications': 'SAGE'}

ty = rows('pr_total_years_adj.csv')  # re-reviews removed (rounds_apply.py)
rpa = lambda r, k='open_reviews_adj': float(r[k]) / float(r['articles'])
c_total = line_chart([('All publishers', [rpa(r) for r in ty], 'a1')],
                     [r['year'] for r in ty], 1.0, [0, 0.2, 0.4, 0.6, 0.8, 1.0], unit='', label_w=150, dp=2)
t2025 = next(r for r in ty if r['year'] == '2025')

py = rows('pr_publisher_years_adj.csv')
p25 = [(short.get(r['publisher'], r['publisher']), rpa(r), float(r['pct_via_integration_adj'] or 0)) for r in py if r['year'] == '2025']
p25.sort(key=lambda x: -x[1])
c_pub = hbar_split([(n, v * i / 100, v * (100 - i) / 100) for n, v, i in p25], 3.6, [0, 1, 2, 3], unit='', dp=1,
                   ref=3, ref_label='3 per article')

def pub_series(name, cls):
    return (name, [rpa(r) for r in py if short.get(r['publisher'], r['publisher']) == name], cls)
years = sorted({r['year'] for r in py})
c_feeds = line_chart([pub_series('Elsevier', 'a1'), pub_series('Springer Nature', 'a2'), pub_series('PLOS', 'a4'),
                      pub_series('Taylor & Francis', 'a3'), pub_series('Frontiers', 'a5')],
                     years, 3.5, [0, 0.5, 1, 1.5, 2, 2.5, 3, 3.5], unit='', label_w=170, dp=1)

sub_rows = ''.join(f'<tr><td>{esc(r["publisher"])}</td><td>{esc(r["basis"][0].upper() + r["basis"][1:])}</td>'
                   f'<td class="n">{float(r["submissions_per_article"]):.1f}</td><td class="n">{r["expected_low"]}–{r["expected_high"]}</td>'
                   f'<td class="n">{float(r["observed_per_article"]):.1f}</td><td class="n">{r["coverage_low_pct"]}–{r["coverage_high_pct"]}%</td></tr>'
                   for r in rows('submissions_check.csv'))

ja = rows('pr_journals_adjusted.csv')
integ = [r for r in ja if r['pct_via_integration'] and float(r['pct_via_integration']) >= 90]
edges = [0, 1, 2, 3, 4, 5, 6, 8, 10, 1e9]
bins = ['0–1', '1–2', '2–3', '3–4', '4–5', '5–6', '6–8', '8–10', '10+']
counts = [sum(edges[k] <= float(r['adj_reviews_per_article']) < edges[k+1] for r in integ) for k in range(len(bins))]
c_hist = vbars(bins, counts, 400, [0, 100, 200, 300, 400])
MED_ADJ = f"{statistics.median(float(r['adj_reviews_per_article']) for r in integ):.1f}"
MED_RAW = f"{statistics.median(float(r['reviews_per_article']) for r in integ):.1f}"
UNADJ = sum(r['adjusted'] != 'True' for r in integ)
jr = sorted(ja, key=lambda r: -float(r['adj_reviews_per_article']))[:8]
ra = rows('rounds_adjust.csv')
RA_ROWS = ''.join(f'<tr><td>{esc(short.get(r["publisher"], r["publisher"]))}</td><td class="n">{fmt(r["pairs"])}</td><td class="n">{(r["rereview_share_pct"] + "%") if r["rereview_share_pct"] else "can’t be tested (batch writes)"}</td></tr>'
                  for r in sorted(ra, key=lambda r: -(float(r['rereview_share_pct']) if r['rereview_share_pct'] else -1)))

rp = rows('pr_rounds_publishers.csv')
bands = sorted({r['gap_band'] for r in rp})
band_lab = [b[3:].replace('d', '') for b in bands]
def rseries(pub, name, cls):
    v = {r['gap_band']: float(r['pct_same_journal']) for r in rp if r['grp'] == pub}
    return (name, [v.get(b) for b in bands], cls)
c_rounds = grouped_bars(band_lab, [rseries('Elsevier', 'Elsevier', 'a1'), rseries('Oxford University Press (OUP)', 'OUP', 'a2'),
                                   rseries('American Chemical Society (ACS)', 'ACS', 'a3'), rseries('MDPI', 'MDPI', 'a5')],
                        70, [0, 10, 20, 30, 40, 50, 60, 70])

dp = rows('pr_date_precision.csv')
dshort = {'Multidisciplinary Digital Publishing Institute': 'MDPI', 'Oxford University Press - Editorial Manager': 'Oxford University Press',
          'Web of Science Researcher Profile Sync': 'Web of Science (sync)', 'Web of Science Researcher Profiles': 'Web of Science (profiles)',
          'Springer Nature @ Editorial Manager': 'Springer Nature (Editorial Manager)', 'Editorial Manager Journals at Wiley': 'Wiley (Editorial Manager)'}
date_rows = ''.join(f'<tr><td>{esc(dshort.get(r["name"], r["name"]))}</td><td class="n">{fmt(r["items"])}</td><td class="n">{r["pct_month"]}%</td><td class="n">{r["pct_day"]}%</td></tr>'
                    for r in dp[:12])

ids = rows('pr_id_sharing.csv')
id_keep = ['Elsevier Editorial', 'Springer Nature @ Editorial Manager', 'American Chemical Society', 'Multidisciplinary Digital Publishing Institute',
           'Web of Science Researcher Profile Sync', 'AIP Publishing', 'GEMS', 'F1000']
id_rows = ''.join(f'<tr{" class=hl" if r["name"]=="AIP Publishing" else ""}><td>{esc(dshort.get(r["name"], r["name"]))}</td><td>{esc(r["type"])}</td><td class="n">{fmt(r["values_n"])}</td><td class="n">{r["pct_shared"]}%</td></tr>'
                  for n in id_keep for r in ids if r['name'] == n and (n != 'Web of Science Researcher Profile Sync' or r['type'] == 'other-id')
                  and (n != 'F1000' or r['type'] == 'doi'))
co = {r['kind']: r for r in rows('aip_coauthor.csv')}
c_co = vbars(['Co-reviewers of one manuscript', 'Random pair, same journal and year'],
             [float(co['co-reviewers']['pct_ever']), float(co['random same journal-year']['pct_ever'])], 5, [0, 1, 2, 3, 4, 5],
             w=480, h=240, cls=['integ', 'wos'], unit='%')

HTML = open(os.path.join(HERE, 'template.html')).read()
for k, v in dict(C_TOTAL=c_total, C_PUB=c_pub, C_FEEDS=c_feeds, C_HIST=c_hist, C_ROUNDS=c_rounds, C_CO=c_co,
                 DATE_ROWS=date_rows, ID_ROWS=id_rows, SUB_ROWS=sub_rows,
                 JR_ROWS=''.join(f'<tr><td>{esc(r["title"])}</td><td>{esc(short.get(r["publisher"], r["publisher"]))}</td><td class="n">{fmt(r["articles"])}</td><td class="n">{float(r["reviews_per_article"]):.1f}</td><td class="n">{float(r["adj_reviews_per_article"]):.1f}</td></tr>' for r in jr),
                 RA_ROWS=RA_ROWS, MED_ADJ=MED_ADJ, MED_RAW=MED_RAW, UNADJ=UNADJ,
                 P25_INT=t2025['pct_via_integration_adj'], RPA25=f"{rpa(t2025):.2f}", RPA25R=f"{rpa(t2025, 'open_reviews'):.2f}",
                 RPA18=f"{rpa(ty[0]):.2f}", Y0=ty[0]['year'],
                 OPEN25=fmt(t2025['open_reviews_adj']), ART25=fmt(t2025['articles']),
                 CO_PCT=co['co-reviewers']['pct_ever'], CO_BASE=co['random same journal-year']['pct_ever'],
                 CO_N=fmt(co['co-reviewers']['coauthors_ever']), CO_PAIRS=fmt(co['co-reviewers']['pairs'])).items():
    HTML = HTML.replace('{{' + k + '}}', str(v))
def sqlrep(m):
    files = [f.strip() for f in m.group(1).split(',')]
    files = [f for f in files if f.endswith('.sql')] + [f for f in files if f.endswith('.py')]
    return sql_panel(files, m.group(2) or '')
HTML = re.sub(r'<!--SQL:([^|>]+?)(?:\|(.+?))?-->', sqlrep, HTML)
head, body = HTML.split('<div class="wrap">', 1)
HTML = ('<!DOCTYPE html>\n<html lang="en"><head><meta charset="utf-8">\n'
        '<meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">\n'
        + head + '</head><body>\n<div class="wrap">' + body + '</body></html>\n')
assert '{{' not in HTML, re.findall(r'\{\{\w+\}\}', HTML)
assert not SANDBOX.search(HTML)

# The same post as it appears on the site (#blog-pr): the body as an <article>, and the CSS scoped to #blogPr so it
# does not touch the rest of the page. The site supplies fonts and the paper, panel, ink, muted and rule colours.
def _vars(block, names):
    return '; '.join(f'--{n}: {v}' for n, v in re.findall(r'--([\w-]+):\s*([^;]+)', block) if n in names)
def _scope(rules, pre='#blogPr'):
    out = []
    for sel, decl in re.findall(r'([^{}]+)\{([^{}]*)\}', rules):
        sels = [x.strip() for x in sel.split(',')]
        out.append(', '.join(pre if x == 'body' else f'{pre} {x}' for x in sels) + ' {' + decl + '}')
    return '\n'.join(out)
_css = re.sub(r'/\*.*?\*/', '', re.search(r'<style>(.*?)</style>', head, re.S).group(1), flags=re.S)
_light = re.search(r':root \{(.*?)\}', _css, re.S).group(1)
_dark = re.search(r':root\[data-theme="dark"\] \{(.*?)\}', _css, re.S).group(1)
_own = ('integ', 'wos', 's2', 's4', 's5', 'hl')
_rules = _css[_css.index('.wrap {'):]
_rules = _rules[_rules.index('}') + 1:]
_media = re.search(r'@media \(max-width: 520px\) \{(.*)\}\s*$', _rules, re.S)
_rules = _rules[:_media.start()]
SITE_CSS = ('#blogPr { --paper: var(--bg); --panel: var(--surface); ' + _vars(_light, _own) + '; display: block; max-width: 760px; font-size: 18px; line-height: 1.6; }\n'
            '#blogPr[hidden] { display: none; }\n'
            '@media (prefers-color-scheme: dark) { :root:not([data-theme="light"]) #blogPr { ' + _vars(_dark, _own) + ' } }\n'
            ':root[data-theme="dark"] #blogPr { ' + _vars(_dark, _own) + ' }\n'
            + _scope(_rules.replace('header {', '.prhead {')) + '\n'
            '@media (max-width: 520px) {\n' + _scope(_media.group(1)) + '\n}\n')
_b = body.rstrip()
assert _b.endswith('</div>')
SITE_ARTICLE = ('<article class="post" id="blogPr" hidden>\n'
                + _b[:-len('</div>')].replace('<header>', '<div class="prhead">', 1).replace('</header>', '</div>', 1)
                + '</article>')
assert not SANDBOX.search(SITE_ARTICLE)

if __name__ == '__main__':
    open(OUT, 'w').write(HTML)
    print('wrote', OUT, len(HTML)//1024, 'KB')
