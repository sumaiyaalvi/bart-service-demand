# BART Service-to-Demand Analysis

**Has BART's service schedule caught up to how ridership actually changed after the pandemic?**

Before 2020, BART ridership was mostly commuters: suburbs into San Francisco, 7-9am, five days a
week. That pattern doesn't really hold anymore. Weekday ridership is more spread out through the
day, the busiest days seem to be more in the middle of the week, and weekends came back differently
than weekdays did. This project uses BART's own hourly ridership data to check whether service is
still scheduled around the old pattern, and if so, where it could be reallocated.

## Recommendation

_TBD, will fill this in once the analysis is further along. This is the part people will actually
read, so it should go first._

## Key findings

**Weekday peak hours are less concentrated than they used to be, and midday picked up the
difference.**

I checked what share of weekday trips fall in each hour, comparing 2019 (before the pandemic) to
2025 (now). The morning peak (7-9am) went from 20.14% of weekday trips down to 18.05%. The
evening peak (5-7pm) shows almost the same pattern, 22.59% down to 20.43%. Both peaks dropped by
roughly the same amount, so this isn't just a morning thing.

At the same time, midday (noon-2pm) grew from 5.75% to 7.43% of weekday trips, about a 29%
relative increase. 4pm grew a lot too (7.65% to 8.82%), which suggests the evening rush isn't just
shrinking, it's starting earlier and spreading out more instead of staying concentrated right at
5-6pm.

One thing worth flagging: raw ridership is also just lower across the board in 2025 (total weekday
trips are only about 46% of 2019 levels), so every individual hour's raw trip count looks smaller
too, that's a separate fact from the finding above. I used share of the day instead of raw counts
specifically because that's what isolates whether the *pattern* of the day changed, not just
whether overall volume did.

**Monday and Friday ridership dropped more than the rest of the week, which lines up with hybrid
work schedules.**

I checked what share of a typical week's trips fall on each day, comparing 2019 to now. Monday
went from 16.60% of the week's trips down to 14.70%, and Friday dropped from 16.75% to 14.35%.
Tuesday, Wednesday, and Thursday barely moved, all within half a percentage point of where they
were in 2019. That's the pattern you'd expect if people are in the office midweek and working
from home on the days next to the weekend.

One thing I didn't expect: weekends grew a lot too. Sunday went from 5.08% to 7.42% of the
week's trips, Saturday from 7.13% to 10.05%, both up more than 40% relative. Hybrid work doesn't
really explain that on its own, it's about which weekdays people commute, not weekend behavior,
so I'm treating this as a separate trend (more leisure or discretionary travel) rather than
folding it into the same story.

I didn't exclude holidays from these day-of-week averages (a Monday that's also Labor Day, for
example). Decided that's a small enough effect to just note rather than build handling for, not
every employer observes every holiday, and it's only a handful of days out of the year.

**Stations did not recover evenly.**

I compared each station's total trips in 2019 to 2025. Warm Springs (29.8%), Montgomery St
(33.1%), Millbrae (34.6%), North Concord (35.5%), Pleasant Hill (36.6%), and Fremont (38.6%) came
back the least. San Francisco airport recovered the most at 75.3%, followed by Antioch (63.9%),
Richmond (60.4%), Pittsburg/Bay Point (58.4%), and Downtown Berkeley (58.4%). No station was
above 100%.

It isn't a clean "suburban stations are low" story. Dublin/Pleasanton and West Dublin are around
40%, but Antioch, Pittsburg, and Richmond are also far from downtown and recovered better than
most. Airport trips not depending on office schedules is probably why SFIA is on top, but I
haven't tested that. Warm Springs being last is probably partly because of the 2020 extension
(see caveat 7), so I wouldn't read it as the worst-recovered station.

_More findings TBD: directional imbalance, which specific trips grew or shrank, that kind of
thing._

## Data

### Primary: Hourly Origin-Destination ridership
[BART Hourly Ridership by Origin-Destination Pairs](https://afcweb.bart.gov/ridership/origin-destination/)
Files: `date-hour-soo-dest-YYYY.csv.gz`, one per year (2011-present).
Columns: `Date, Hour (0-23), Origin Station, Destination Station, Number of Exits`. Stations are
4-letter codes.

Using **2019** (pre-pandemic baseline) plus **2024, 2025** (current). Skipping 2020-2023 since the
pandemic makes those years not really comparable, see Limitations. 2026 was supposed to be
included too, see caveat #6 below for why it isn't.

### Supporting
- [Station name abbreviations (.xls)](https://www.bart.gov/sites/default/files/docs/station-names.xls): tried using this first but the codes don't match the hourly data (see caveats), ended up using BART's GTFS feed instead
- [Monthly Ridership Snapshots (PDF)](https://www.bart.gov/about/reports/ridership): BART's own published totals, used these to check my loaded numbers were close to right
- [BART GTFS feed](https://www.bart.gov/schedules/developers/gtfs-realtime): scheduled service data, for the stretch goal in step 3

Ridership data is published by BART under a [Creative Commons Attribution license](http://opendefinition.org/licenses/cc-by/).

### How I found this data
Went to `bart.gov` -> About -> Reports -> Ridership Reports. That page has the monthly summary
reports near the top, and further down a separate "Hourly Ridership Data" section that links out
to the raw hourly files, which actually live on a different subdomain (`afcweb.bart.gov`), not on
bart.gov itself. The GTFS schedule feed was under a different page, BART's Developer Program page.

## Data caveats

1. **"Number of Exits" counts completed trips at the destination**, not entries.
2. **The station set is not the same across years, but not all "new" stations are actually a
   problem.** Checked this directly instead of just assuming: Milpitas has 90 rows / 340 total
   trips in 2019, Berryessa has 82 rows / 284 total trips, both basically nothing compared to a
   real station like 12TH (278,088 rows / 3.85 million trips that same year). Looks like
   pre-opening test activity (test trains, employee badge taps, etc.), not real ridership, since
   both stations officially opened in 2020. Since they technically show up in 2019 but at noise
   level, just checking "first year a station appears" isn't enough to catch this, need to
   exclude Milpitas and Berryessa from any 2019-baseline comparison (station recovery analysis
   especially).
   Warm Springs, on the other hand, opened back in 2017, and checking it the same way shows
   191,712 rows / 1.28 million trips in 2019, same order of magnitude as a normal station. So
   Warm Springs is fine to include in a 2019 baseline, it's specifically Milpitas and Berryessa
   that need the exclusion.
3. **2020-2023 are excluded** since the pandemic disruption makes them not comparable.
4. **Fare gate replacement** may have affected counting/evasion rates partway through the data.
5. **Weekday averages hide holidays** since a Tuesday that's also July 4th will drag the average
   down. Still need to decide whether/how to exclude those.
6. **2026 hourly OD data isn't available yet.** `date-hour-soo-dest-2026.csv.gz` is served by BART
   as basically an empty file (confirmed this with two separate download attempts, not a download
   issue on my end). BART does publish monthly ridership numbers for 2026 elsewhere on their site,
   so the gap seems specific to this one hourly file's pipeline, not a lack of 2026 data overall.
   Scope got adjusted to 2019/2024/2025 because of this.
7. **Warm Springs' low recovery is probably partly a network change.** In 2019 it was the end of
   the line. Milpitas and Berryessa opened in 2020, so riders further south could board there
   instead. That means some of its drop is riders shifting stations, not riders leaving. I haven't
   checked this directly. Also, station totals use `origin`, so they only count departures from a
   station, not arrivals.

## Stack

- **DuckDB**: storage + all SQL analysis (reads `.csv.gz` files directly, no import step needed)
- **Python/pandas**: mainly for orchestration, handing query results off to charts
- **Plotly / Power BI / Tableau**: final dashboard, haven't decided which yet

## Repo structure

```
bart-service-demand/
├── README.md
├── requirements.txt
├── data/                   <- raw + processed data (gitignored, see data/README.md)
├── sql/
│   ├── 01_load.sql
│   ├── 02_validate.sql
│   ├── 03_peak_shape.sql
│   ├── 04_station_recovery.sql
│   └── 05_supply_vs_demand.sql
├── notebooks/
│   └── analysis.ipynb
└── dashboard/              <- Plotly HTML, .pbix, or .twbx
```

## How to reproduce

1. Download the OD CSVs and station names file (see Data section above) into `data/`.
2. `pip install -r requirements.txt`
3. Run `sql/01_load.sql` and `sql/02_validate.sql` against a local DuckDB database to load and
   check the data against BART's published annual totals.
4. Run `sql/03_peak_shape.sql` through `05_supply_vs_demand.sql` for the actual analysis.
5. Open `notebooks/analysis.ipynb` to generate charts / feed the dashboard.

## Limitations

_TBD, will expand on the caveats above with anything else I find during the analysis._
