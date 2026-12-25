"""Assemble data/ (query outputs) and site/page_template.html into docs/index.html. Run from the repository root."""
import collections
import csv
import html as html_lib
import re
import json

D = json.load(open("data/page_data.json"))
D["stats"] = [["29.99M", "public records", "+19.7% on 2025"], ["4.96M", "records new since 2025", "13.6k dropped out"],
              ["145.1M", "public works", "+18.9% on 2025"], ["7.0M", "works self-entered this year", "+45% on last year"],
              ["6,410", "profiles linking to Bluesky", "+40%, vs 65.3k for X"]]

REG = {}
for grp, cs in {"East Asia": "CN JP KR TW HK MO MN", "South Asia": "IN PK BD LK NP AF BT MV",
                "Southeast Asia": "ID PH MY TH VN SG MM KH LA BN TL", "North America": "US CA",
                "Latin America & Caribbean": "BR PE CO EC MX AR CL VE BO PY UY CR CU DO GT HN NI PA SV PR JM TT HT",
                "Middle East & N. Africa": "TR IR SA EG IQ AE JO IL LB QA KW OM BH SY YE PS MA DZ TN LY",
                "Sub-Saharan Africa": "NG KE ET GH ZA TZ UG CM SD ZW ZM MW RW SN CI BJ BF ML NE TG MZ AO CD CG GA SO SS LR SL GM GN MG BW NA LS SZ ER DJ",
                "Oceania": "AU NZ FJ PG", "Russia, Ukraine & C. Asia": "RU UA BY KZ UZ AZ GE AM KG TJ TM MD"}.items():
    for c in cs.split(): REG[c] = grp
reg = collections.defaultdict(lambda: [0, 0])
for r in csv.DictReader(open("data/emp_by_country.csv")):
    g = "(no country)" if r["country"] == "(none)" else REG.get(r["country"], "Europe")
    reg[g][0] += int(r["prev_total"]); reg[g][1] += int(r["this_total"])
D["emp_regions"] = sorted([[g, a, b] for g, (a, b) in reg.items()], key=lambda x: -x[2])
D["emp_sources"] = [["Researchers themselves" if s == "(self-asserted)" else s, a, b] for s, a, b in D["emp_sources"]]
D["work_sources"] = [["Self-entered" if s == "(self-entered)" else s, a, b] for s, a, b in D["work_sources"]]

dc_ch = collections.Counter(); dc_ty = collections.defaultdict(lambda: [0, 0])
for r in csv.DictReader(open("data/datacite.csv")):
    if r["section"] != "by_datacite_client": continue
    ch = "Researcher search & link" if "on behalf of user" in r["k"] else "Automatic update"
    dc_ch[(ch, 0)] += int(r["prev_year"]); dc_ch[(ch, 1)] += int(r["this_year"])
    dc_ty[r["type"]][0] += int(r["prev_year"]); dc_ty[r["type"]][1] += int(r["this_year"])
D["dc_channels"] = [[c, dc_ch[(c, 0)], dc_ch[(c, 1)]] for c in ("Automatic update", "Researcher search & link")]
D["dc_types"] = sorted([[t, a, b] for t, (a, b) in dc_ty.items()], key=lambda x: -x[2])[:8]

ALIAS = {"CERN - European Organization for Nuclear Research": "Zenodo (CERN)", "Informa UK Limited": "Taylor & Francis",
         "Ovid Technologies (Wolters Kluwer Health)": "Wolters Kluwer Health", "Springer Science and Business Media LLC": "Springer Nature",
         "Institute of Electrical and Electronics Engineers (IEEE)": "IEEE", "Elsevier BV": "Elsevier", "MDPI AG": "MDPI",
         "Frontiers Media SA": "Frontiers", "Oxford University Press (OUP)": "Oxford University Press",
         "Cambridge University Press (CUP)": "Cambridge University Press", "Walter de Gruyter GmbH": "De Gruyter"}
pub = collections.defaultdict(collections.Counter); reg_of = {}
for r in csv.DictReader(open("data/prefixes_named.csv")):
    if not r["prefix"].startswith("10.") or r["publisher"] in ("?", ""): continue
    n = ALIAS.get(r["publisher"], r["publisher"]); reg_of[n] = r["registry"]
    for f in ("self_entered", "crossref_auto", "total", "prev_self"): pub[n][f] += int(r[f])
D["publishers"] = [{"name": n + (" (DataCite DOIs)" if reg_of[n] == "DataCite" else ""), "self": c["self_entered"], "total": c["total"],
                    "crossref": c["crossref_auto"], "prev_self": c["prev_self"], "datacite": reg_of[n] == "DataCite"}
                   for n, c in sorted(pub.items(), key=lambda kv: -kv[1]["self_entered"])[:20]]
D["pub_mix"] = json.load(open("data/pub_mix.json"))["pub_mix"]
S = json.load(open("data/inst_summary.json"))
names = {"Index / discovery service": "Index / discovery service", "Registration agency auto-update": "DOI agency auto-update (Crossref, DataCite)",
         "Institution (university, hospital, research institute)": "Institution (university, hospital, institute)"}
nclients = collections.Counter(r["source_subclass"] for r in csv.DictReader(open("data/source_classes.csv", encoding="utf-8")))
D["classes"] = sorted([[names.get(k, k), v[0], v[1], v[3], nclients[k]] for k, v in S["subclass"].items()], key=lambda x: -x[2])
D["inst_countries"] = [[k, v[0], v[1]] for k, v in S["countries"].items() if k != "(unknown)"]
mix = json.load(open("data/pub_mix_class.json"))
D["pub_mix"] = [[r[0] if r[0] not in ("Zenodo (CERN)", "arXiv", "ResearchGate") else r[0] + " (DataCite DOIs)", r[1], r[2], r[3], r[4], r[5], r[6], r[7], r[8], r[9]] for r in mix["rows"]]
cvm = collections.defaultdict(collections.Counter)
for r in csv.DictReader(open("data/clarivate.csv")):
    key = {"APP-1DSJAQCZ1PW1VN5X": "old", "APP-OKON44OLRIOZU944": "wos", "APP-PIPD3W8Z8DY9GESR": "profiles"}.get(r["client"])
    if key: cvm[key][r["ym"]] += int(r["n"])
months = [f"{y}-{m:02d}" for y in (2024, 2025, 2026) for m in range(1, 13) if "2024-11" <= f"{y}-{m:02d}" <= "2026-09"]
D["clarivate"] = {"months": months, **{k: [cvm[k][m] for m in months] for k in ("old", "wos", "profiles")}}
D["link_pairs"] = [[r["pa"], r["pb"], int(r["both_n"]), int(r["n_a"]), int(r["n_b"]), float(r["lift"])] for r in csv.DictReader(open("data/link_pairs.csv"))]

# NSW follow-up (nsw/): data for the second blog post. Notre Dame's client is the US university's and is left out.
NAME = {"USyd": "Sydney"}
SNAPS = ("2024", "2025", "2026")
nsw_rows = lambda f: list(csv.DictReader(open("nsw/data/" + f)))
nsw_works = collections.defaultdict(lambda: [0, 0, 0])
for r in nsw_rows("nsw_clients_by_snapshot.csv"):
    if r["section"] == "work" and r["uni"] != "Notre Dame":
        nsw_works[NAME.get(r["uni"], r["uni"])][SNAPS.index(r["yr"])] += int(r["entries"])
reach = {r["uni"]: r for r in nsw_rows("nsw_reach.csv") if r["uni"] != "Notre Dame"}
route = {r["uni"]: r for r in nsw_rows("nsw_emp_route.csv")}
credit = nsw_rows("nsw_new_links_last_year.csv")
net = json.load(open("nsw/data/nsw_network_stats.json"))
D["nsw"] = {
    "works": sorted([[u, *v] for u, v in nsw_works.items()], key=lambda x: -x[3]),
    "reach": sorted([[NAME.get(u, u), int(r["research_staff"]), int(r["reached_by_own_integration"])] for u, r in reach.items()],
                    key=lambda x: -x[2] / x[1]),
    "credit": [[NAME.get(r["uni"], r["uni"]), int(r["new_links_credited"]), int(r["between_universities"])] for r in credit],
    "credit_total": int(credit[0]["total_new_int_links"]), "new_total": int(credit[0]["total_new_links"]),
    # [university, research staff, works added last year, of which by hand, employment by own system, by Member Portal, by either]
    "aff": sorted([[NAME.get(u, u), int(r["research_staff"]), int(r["works_added_ly"]), int(r["works_ly_by_hand"]),
                    int(route[u]["emp_by_own_system"]), int(route[u]["emp_by_member_portal"]), int(r["emp_written_by_uni"])]
                   for u, r in reach.items()], key=lambda x: -x[6] / x[1]),
    "snaps": {s: {k: net[s][k] for k in ("edges", "researchers_linked", "largest_component", "edges_between_universities",
                                           "edges_only_via_integration", "new_since_first", "new_since_first_only_via_integration")}
              for s in SNAPS},
}
D["nsw_stats"] = [["10", "NSW universities writing to ORCID", "New England 2016 to Western Sydney 2026"],
                  ["+51%", "co-author links, 2024 to 2026", "81.9k → 124k, same researchers"],
                  ["2 in 5", "new links seen only via a university", "16.6k of 42.3k since 2024"],
                  ["1 in 6", "last year’s new links from Sydney", "4.4k of 26.1k"]]
# Affiliations follow-up (aff/): data for the third blog post.
aff_rows = lambda f: list(csv.DictReader(open("aff/data/" + f)))
AFF_SRC = {"Researcher": "Researcher", "Institution's own system": "Institution's own system", "ORCID Member Portal": "ORCID Member Portal"}
fate = collections.defaultdict(collections.Counter)
for r in aff_rows("aff_pair_fate_summary.csv"):
    if r["section"] == "employment" and r["bucket"] in AFF_SRC:
        f = r["fate"]
        f = "kept" if f.startswith("kept") else "removed" if f.startswith("removed") else f
        fate[r["bucket"]][f] += int(r["pairs"])
FATES = ("kept", "recreated, identical", "recreated, changed", "removed", "record not public")
D["aff"] = {
    # [source, entries, % start date, % end date, % role, % organisation ID]
    "src": [[r["bucket"], int(r["entries"]), float(r["pct_start"]), float(r["pct_end"]), float(r["pct_role"]), float(r["pct_org_id"])]
            for r in aff_rows("aff_by_source.csv") if r["yr"] == "2026" and r["section"] == "employment" and r["bucket"] in AFF_SRC],
    "fates": FATES,
    "fate": [[b, *[fate[b][f] for f in FATES]] for b in AFF_SRC],
    "links": [[r["link"][2:], int(r["pairs"])] for r in aff_rows("inst_coverage.csv")],
    # [maintained system?, last seen bucket, pairs, still open, ended, removed]
    "warn": [[r["maintained"] == "true", r["last_seen_2024"][2:].replace("-", "–").capitalize(), int(r["pairs"]), int(r["still_open_2026"]), int(r["ended_by_2026"]),
              int(r["removed_by_2026"])] for r in aff_rows("inst_early_warning.csv")],
}
# Affiliation matching: text alone vs ORCID as the decider, for two ways of linking a paper's author to an ORCID record.
DEC_CASE = {"1": "One text candidate", "2": "Several, one scores highest", "3": "Several, tied at the top"}
def decider(f):
    rows = aff_rows(f)
    cand = [r for r in rows if r["text_case"][0] in DEC_CASE]
    n = sum(int(r["instances"]) for r in cand)
    num = lambda r, k: float(r[k] or 0)
    text_right = sum(int(r["instances"]) * num(r, "text_decides") * num(r, "text_acc") for r in cand)
    both_right = sum(int(r["instances"]) * num(r, "combined_decides") * num(r, "combined_acc") for r in cand)
    # [case, % of instances with a text candidate, % text correct when it decides, % ORCID decides, % ORCID correct, % ORCID correct when they disagree]
    return {"cases": [[DEC_CASE[r["text_case"][0]], 100 * int(r["instances"]) / n, 100 * num(r, "text_acc") if r["text_acc"] else None,
                       100 * num(r, "orcid_decides"), 100 * num(r, "orcid_acc"), 100 * num(r, "orcid_right_when_disagree") if r["orcid_right_when_disagree"] else None]
                      for r in cand],
            "instances": n, "text_right": 100 * text_right / n, "both_right": 100 * both_right / n}
RUN = {"dim": "Linked through Dimensions", "cr_orcid": "Crossref, author's iD", "cr_surname": "Crossref, surname only"}
D["aff_match"] = {
    "runs": [["Linked through Dimensions", decider("xr_decider_summary.csv")], ["Crossref, author's iD", decider("xr_decider_cro_summary.csv")], ["Crossref, surname only", decider("xr_decider_cr_summary.csv")]],
    # [run, rule, variants, % exact, % same or related organisation] for employment-based candidates
    "dict": [[RUN[r["run"]], r["rule"], int(r["variants"]), 100 * float(r["precision"]), 100 * float(r["precision_related"])]
             for r in aff_rows("xr_eval_summary.csv") if r["signal"] == "emp"],
}
# Kinds of string (whole ROR names found word for word), and how text and ORCID do on each (xr_ambig_summary.csv).
AMB_KIND = {"1": "One name, a city settles it", "2": "One name, no city settles it", "3": "Several organisations named",
            "4": "One organisation named", "5": "No whole name"}
def ambig(run):
    rows = [r for r in aff_rows("xr_ambig_summary.csv") if r["run"] == run]
    n = sum(int(r["instances"]) for r in rows)
    # [kind, instances, % of instances, % text correct, % ORCID decides, % ORCID correct]
    return [[AMB_KIND[r["kind"][0]], int(r["instances"]), 100 * int(r["instances"]) / n, 100 * float(r["text_correct"]),
             100 * float(r["orcid_decides"]), 100 * float(r["orcid_acc"])] for r in rows]
D["aff_ambig"] = [[RUN[k], ambig(k)] for k in ("dim", "cr_orcid", "cr_surname")]
# Whole-name-first matcher with and without ORCID (xr_decider_cascade.csv):
# [run, [% hard strings agreeing, word score alone; with ORCID; % all strings, whole name then word score; with ORCID]].
casc = {r["run"]: r for r in aff_rows("xr_decider_cascade.csv")}
D["aff_cascade"] = [[RUN[k], [100 * float(casc[k][c]) for c in ("no_name_text", "no_name_orcid_text", "name_then_text", "name_orcid_text")]]
                    for k in ("dim", "cr_orcid", "cr_surname")]
# Why the whole name + ORCID + word score does not agree with Dimensions, by run (xr_decider_gap.csv): rows of [outcome, % per run].
GAP = {"1": "Agrees: whole name", "2": "Agrees: ORCID decided", "3": "Agrees: word score",
       "4": "Whole name: a parent or child of Dimensions' choice", "5": "Whole name: a different organisation",
       "6": "ORCID decided: a different organisation", "7": "No whole name, no ORCID affiliation for the year",
       "8": "No whole name; ORCID affiliations, but none or several among the candidates"}
gap = {}
for r in aff_rows("xr_decider_gap.csv"):
    gap.setdefault(r["bucket"][0], {})[r["run"]] = 100 * float(r["share"])
D["aff_gap"] = [[GAP[k], *[gap[k][run] for run in ("dim", "cr_orcid", "cr_surname")]] for k in sorted(gap)]
D["aff_stats"] = [["4 in 5", "affiliation strings agree with Dimensions when matched on an organisation's whole name first", "of the 150k–458k strings in each set with any candidate; scoring words alone manages 1 in 5"],
                  ["2×", "agreement on the hard strings, with no whole name, once ORCID affiliations decide", "from 16–19% to 33–35%; over all strings, 83–84%"],
                  ["14.2M", "ways of writing 53k organisations", "training data for affiliation matching, collected through ORCID records"],
                  ["+44%", "more researcher–institution links when the system that wrote an item counts as an affiliation signal", "459k from the works, grants and other items institutions' systems write, against 318k from their affiliation entries"]]
# MDPI follow-up (mdpi/): data for the fourth blog post.
mdpi_rows = lambda f: list(csv.DictReader(open("mdpi/data/" + f)))
CC = {"US": "United States", "IT": "Italy", "ES": "Spain", "PL": "Poland", "CN": "China", "GB": "United Kingdom", "PT": "Portugal",
      "DE": "Germany", "BR": "Brazil", "JP": "Japan", "IN": "India", "KR": "South Korea", "RO": "Romania", "FR": "France", "AU": "Australia",
      "RU": "Russia", "MX": "Mexico", "GR": "Greece", "CA": "Canada", "TW": "Taiwan", "CZ": "Czechia", "TR": "Türkiye", "EG": "Egypt",
      "HR": "Croatia", "SA": "Saudi Arabia", "NL": "Netherlands", "DK": "Denmark", "SE": "Sweden", "BE": "Belgium", "CH": "Switzerland"}
mc = mdpi_rows("mdpi_country.csv")
top = sorted([r for r in mc if r["country"] != "(none)"], key=lambda r: -int(r["mdpi"]))[:18]
top += [r for r in mc if r["country"] in ("DK", "NL", "BE")]
xr = [r for r in mdpi_rows("mdpi_crossref_overlap.csv") if r["pub_year"].isdigit() and int(r["pub_year"]) >= 2016]
D["mdpi"] = {
    # [publisher, records with works, records with reviews], publishers' own integrations only
    "pubs": [[r["publisher"], int(r["records_with_works"]), int(r["records_with_reviews"])]
             for r in mdpi_rows("publisher_reach.csv") if not r["publisher"].startswith("Crossref")][:12],
    # [publication year, % MDPI the only source, % another source but not Crossref, % also Crossref]
    "xref": [[r["pub_year"], 100 * int(r["mdpi_alone"]) / int(r["mdpi_works"]), 100 * (int(r["not_crossref"]) - int(r["mdpi_alone"])) / int(r["mdpi_works"]),
              100 * int(r["also_crossref"]) / int(r["mdpi_works"])] for r in xr],
    "years": [[r["year"], int(r["works"]), int(r["reviews"]), int(r["sciprofiles_ids"])] for r in mdpi_rows("mdpi_created_by_year.csv")],
    # [country, % of records with works MDPI writes to, % institutional or national systems write to]
    "countries": sorted([[CC.get(r["country"], r["country"]), 100 * float(r["mdpi_reach"]), 100 * float(r["inst_reach"])] for r in top], key=lambda x: -x[1]),
    "backfill": [[r["timing"].split(": ", 1)[1], int(r["n"]), 100 * (1 - float(r["wos_also"])), 100 * float(r["wos_first"]), 100 * float(r["wos_later"])]
                 for r in mdpi_rows("mdpi_review_backfill.csv")],
    "career": [[r["grp"], int(r["n"]), float(r["mean_age_now"]), int(r["median_age_now"]), 100 * float(r["le5y"]), 100 * float(r["gt15y"])]
               for r in mdpi_rows("mdpi_reviewer_age.csv")],
    "revc": [[CC.get(r["country"], r["country"]), int(r["mdpi_reviewers"]), float(r["pct_mdpi_rev"]), float(r["pct_wos_rev"]), float(r["pct_mdpi_authors"])]
             for r in mdpi_rows("mdpi_reviewer_country.csv")][:12],
    "senior": sorted([[CC.get(r["country"], r["country"]), int(r["authors"]), float(r["pct_authors_gt14"]), float(r["senior_authors_per_reviewer"])]
                      for r in mdpi_rows("mdpi_author_senior_country.csv") if r["country"] not in ("", "(none)")], key=lambda x: -x[2]),
}
# Reviews per researcher from each publisher's own integrations: {publisher: [% of reviewers per bin]}, bins in order.
HB = ["1", "2", "3-5", "6-10", "11-20", "21-50", "51-100", "101+"]
hist = mdpi_rows("review_histogram.csv")
htot = {r["publisher"]: int(r["reviewers"]) for r in hist if r["bin"] == "ALL"}
D["mdpi"]["hist_bins"] = [b.replace("-", "–") for b in HB]
D["mdpi"]["hist"] = {p: [100 * int(next(r for r in hist if r["publisher"] == p and r["bin"] == b)["reviewers"]) / htot[p] for b in HB]
                     for p in ("MDPI", "Springer Nature", "Elsevier")}
# Reviewer profile by year the review was completed (pub_reviewer_profile_by_year.csv), 2019-2026, years with 2,000+ reviewers.
trend = [r for r in mdpi_rows("pub_reviewer_profile_by_year.csv") if 2019 <= int(r["yr"]) and int(r["reviewers"]) >= 2000]
D["mdpi"]["trend_years"] = [str(y) for y in range(2019, 2027)]
D["mdpi"]["trend"] = {p: {k: [next((float(r[k]) * (100 if k not in ("reviews_per_reviewer", "reviewers") else 1) for r in trend if r["publisher"] == p and r["yr"] == y), None)
                              for y in D["mdpi"]["trend_years"]]
                          for k in ("reviewers", "reviews_per_reviewer", "over20_in_year", "cn", "south_east_eu6", "emerging12", "early_career_le5")}
                      for p in ("MDPI", "Springer Nature", "Elsevier")}
D["mdpi_stats"] = [["1.38M", "public ORCID records MDPI writes to", "4.04M works, 1.06M peer reviews and 434k SciProfiles IDs"],
                   ["2.2×", "the reach of every institutional and national system combined", "works on 1.28M records, against 587k"],
                   ["24.5%", "of MDPI's works on ORCID aren't also written by Crossref", "for 20.2%, MDPI is the only source"],
                   ["121k", "researchers with MDPI reviews from MDPI's own feed", "87.6k via Web of Science; 33k get both"]]
# Prompt history behind the dashboard and the posts (exported from the Claude Code session, private links removed).
D["prompts"] = json.load(open("data/prompts.json"))
html = open("site/page_template.html").read().replace("/*DATA*/null", json.dumps(D, separators=(",", ":")))
# Peer review follow-up (peerreview/): the fifth post is built by its own script, from its template, CSVs and SQL.
import runpy
PR = runpy.run_path("peerreview/post/build.py", run_name="site")
html = html.replace("/*PR_CSS*/", PR["SITE_CSS"]).replace("<!--PR_POST-->", PR["SITE_ARTICLE"])


NOTES = {"completeness_urls.sql": "Backs \"only 6% of records list any website\": 6.1%, 5.9% and 6.0% in the 2024, 2025 and 2026 releases. Trimmed from a wider record-completeness query to the column used here.",
         "completeness_employment.sql": "Backs the 27% \u2192 36% \u2192 42% share of records with employment (27.4%, 35.5%, 42.1%). Trimmed from a wider record-completeness query to the column used here.",
         "source_names.sql": "Source names are then classified by classify_sources.py (name rules); see the method notes.",
         "self_prefix.sql": "DOI prefixes are then named from the Crossref and DataCite APIs by prefix_names.py.",
         "au_detail.sql": "Uses the classification table built from source_names.sql and classify_sources.py."}


def sql_block(m: "re.Match[str]") -> str:
    """Expand <!--SQL:a.sql,b.sql--> into a collapsible panel holding those queries."""
    files = m.group(1).split(",")
    parts = []
    for f in files:
        note = f'<span class="note">{html_lib.escape(NOTES[f])}</span>' if f in NOTES else ""
        path = f if "/" in f else "sql/" + f
        parts.append(f'<div class="q"><b>{f.split("/")[-1]}</b>{note}<pre><code>{html_lib.escape(open(path).read().rstrip())}</code></pre></div>')
    label = "Show the SQL" + (f" ({len(files)} queries)" if len(files) > 1 else "")
    return f'<details class="sql"><summary>{label}</summary>{"".join(parts)}</details>'


html = re.sub(r"<!--SQL:([\w./,]+)-->", sql_block, html)
head, body = html.split("\n<main>", 1)
page = ('<!doctype html>\n<html lang="en">\n<head>\n<meta charset="utf-8">\n<meta name="viewport" content="width=device-width, initial-scale=1">\n'
        + head + "\n</head>\n<body>\n<main>" + body + "\n</body>\n</html>\n")
open("docs/index.html", "w").write(page)
print(len(html), D["dc_channels"], D["publishers"][:2])
