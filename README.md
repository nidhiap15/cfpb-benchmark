# CFPB Complaint Benchmarking: Wells Fargo vs. Peer Banks

A SQL-driven analysis benchmarking Wells Fargo's consumer complaint performance against four peer banks (Chase, Citibank, Bank of America, PNC) using the CFPB Consumer Complaint Database, with results published as an interactive Tableau dashboard.

**Tools:** Python (pandas), SQL (SQLite), Tableau
**Data source:** [CFPB Consumer Complaint Database](https://www.consumerfinance.gov/data-research/consumer-complaints/)
**Period covered:** September 2025 – July 2026 (11 complete months; partial months at both edges of the pull were excluded to avoid a misleading artificial drop)
**Scale:** 97,643 complaint records across 5 banks

## Project structure

```
cfpb-benchmark/
├── sql/                          # 5 analysis queries (see below)
├── data/exports/                 # CSV outputs, one per query, ready for Tableau
├── docs/
│   └── findings_memo.md          # 1-page plain-language summary + recommendations
└── README.md
```

## Methodology

1. Pulled raw complaint records from the CFPB Consumer Complaint Database.
2. Cleaned company-name variants in Python/pandas (e.g. collapsing inconsistent
   entity naming so "Wells Fargo", "Wells Fargo Bank, N.A.", etc. all roll up
   to one bank) and loaded the cleaned data into SQLite.
3. Wrote 5 SQL queries (window functions, joins, aggregations) to answer 5
   specific benchmarking questions.
4. Exported each query's results to CSV and built a 5-visual Tableau dashboard.
5. Summarized findings in a 1-page memo with data-backed recommendations.

## The 5 questions and key findings

| # | Question | SQL file | Key finding |
|---|----------|----------|-------------|
| 1 | How does WF's complaint volume trend compare to peers? | `01_monthly_volume_trend.sql` | WF's volume **declined 3.2%** over the period, while Bank of America (+24.4%) and PNC (+31.6%) grew sharply — WF is not the volume-growth problem. |
| 2 | What's WF's complaint category mix vs. peers? | `02_category_breakdown.sql` | WF skews heavily toward **"Checking or savings account"** (42.1% of its complaints) vs. ~35–36% for Chase/BofA. |
| 3 | Is WF slower or lower-quality in responding to complaints? | `03_response_quality.sql` | Timeliness is saturated near 100% everywhere (not a differentiator — regulatory penalties enforce this). The real gap: **Chase closes 85.4%** of complaints with "explanation only" (no relief) vs. **Bank of America's 65.3%**. |
| 4 | Are there geographic hot spots for WF complaints? | `04_geographic_pattern.sql` | WF over-indexes vs. peers in **Georgia (+2.4pp), North Carolina (+1.3pp), and Minnesota (+1.2pp)** — a possible signal of regional service gaps. |
| 5 | Was there an unusual spike month, and what drove it? | `05_anomaly_drilldown.sql` | **March 2026** (z-score 1.48) was WF's highest month, driven mainly by **"Managing an account"** issues (199 complaints above the typical monthly baseline). |

See [`docs/findings_memo.md`](docs/findings_memo.md) for the full write-up and recommendations.

## Reproducing this analysis

1. Load the CFPB complaint data into a SQLite database with a `complaints`
   table containing (at minimum): `company`, `date_received`, `product`,
   `issue`, `state`, `company_response_to_consumer`, `timely_response`.
2. Run each file in `sql/` against that database.
3. Export each result set to CSV — outputs already included in
   `data/exports/` for convenience.
4. Open Tableau Public, connect to the CSVs in `data/exports/`, and build
   the 5 visuals (chart specs available on request / in project notes).
