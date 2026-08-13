# BART Service-to-Demand Analysis

**Has BART's service allocation caught up to how ridership actually changed after 2020?**

Pre-pandemic BART was a commuter-peak system: suburb to downtown SF, 7-9am, five days a week. That
demand shape no longer exists — weekday peaks are flatter, the commute has compressed into
Tue-Thu, and weekend ridership recovered differently than weekday. This project quantifies that
shift using BART's own hourly ridership data and turns it into a resource-reallocation
recommendation, not just a ridership trend chart.

## Recommendation

_TBD — fill in once Steps 2-3 are complete. Lead with this; it's what most reviewers will read._

## Key findings

_TBD — 3-4 findings with numbers, e.g. peak-hour share of weekday trips 2019 vs. latest year,
Tue-Thu compression, station-level recovery divergence, directional imbalance._

## Data

### Primary — Hourly Origin-Destination ridership
[BART Hourly Ridership by Origin-Destination Pairs](https://afcweb.bart.gov/ridership/origin-destination/)
Files: `date-hour-soo-dest-YYYY.csv.gz`, one per year (2011-present).
Columns: `Date, Hour (0-23), Origin Station, Destination Station, Number of Exits`. Stations are
4-letter codes.

This project uses **2019** (clean pre-pandemic baseline) plus **2024, 2025** (current state).
2020-2023 are skipped as anomalous — see Limitations. 2026 was originally in scope but is not yet
available in this dataset — see caveat #6 below.

### Supporting
- [Station name abbreviations (.xls)](https://www.bart.gov/sites/default/files/docs/station-names.xls) — decodes the 4-letter station codes
- [Monthly Ridership Snapshots (PDF)](https://www.bart.gov/about/reports/ridership) — BART's own published totals, used to validate the loaded data
- [BART GTFS feed](https://www.bart.gov/schedules/developers/gtfs-realtime) — scheduled service data (stretch goal, see Step 3)

Ridership data is published by BART under a [Creative Commons Attribution license](http://opendefinition.org/licenses/cc-by/).

### How this data was found
BART, like most public transit agencies, publishes ridership data as part of routine transparency
reporting. Starting point: `bart.gov` → **About → Reports → Ridership Reports**. That page links
both the monthly ridership snapshots (PDF/xlsx, aggregated) and a "Hourly Ridership Data" section
pointing to the raw origin-destination CSVs on `afcweb.bart.gov`. The GTFS schedule feed was found
via BART's **Developer Program** page, which is the standard place transit agencies publish
machine-readable schedule data.

## Data caveats

1. **"Number of Exits" counts completed trips at the destination**, not entries.
2. **The station set is not constant across years.** Warm Springs opened 2017; Milpitas and
   Berryessa opened 2020. A naive year-over-year comparison will show phantom growth at stations
   that didn't exist in the baseline.
3. **2020-2023 are excluded** as anomalous (pandemic disruption).
4. **Fare gate replacement** may have affected counting/evasion rates mid-series.
5. **Weekday averages hide holidays** — document whether/how holidays are excluded.
6. **2026 hourly OD data is not yet available.** `date-hour-soo-dest-2026.csv.gz` is served by BART
   as an effectively empty file (confirmed via two independent download methods). BART does publish
   aggregated monthly ridership figures for 2026 (through July, as of this writing) in a separate
   report format, so the gap is specific to the hourly OD extract's pipeline, not a lack of 2026
   data generally. Scope was adjusted to 2019/2024/2025 as a result.

## Stack

- **DuckDB** — storage + all SQL analysis (reads `.csv.gz` directly, no import step)
- **Python/pandas** — orchestration, handing results to the chart layer
- **Plotly / Power BI / Tableau** — final dashboard

## Repo structure

```
bart-service-demand/
├── README.md
├── requirements.txt
├── data/                   ← raw + processed data (gitignored, see data/README.md)
├── sql/
│   ├── 01_load.sql
│   ├── 02_validate.sql
│   ├── 03_peak_shape.sql
│   ├── 04_station_recovery.sql
│   └── 05_supply_vs_demand.sql
├── notebooks/
│   └── analysis.ipynb
└── dashboard/              ← Plotly HTML, .pbix, or .twbx
```

## How to reproduce

1. Download the OD CSVs and station names file (see Data section above) into `data/`.
2. `pip install -r requirements.txt`
3. Run `sql/01_load.sql` and `sql/02_validate.sql` against a local DuckDB database to load and
   sanity-check the data against BART's published annual totals.
4. Run `sql/03_peak_shape.sql` through `05_supply_vs_demand.sql` for the core analyses.
5. Open `notebooks/analysis.ipynb` to generate charts / feed the dashboard.

## Limitations

_TBD — expand on the data caveats above with anything discovered during analysis._
