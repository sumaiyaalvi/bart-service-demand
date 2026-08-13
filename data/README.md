# data/

Raw data files are gitignored since they're large and it's BART's data, not mine to redistribute.
Download these yourself and drop them here:

| File | Source |
|---|---|
| `date-hour-soo-dest-2019.csv.gz` | https://afcweb.bart.gov/ridership/origin-destination/ |
| `date-hour-soo-dest-2024.csv.gz` | https://afcweb.bart.gov/ridership/origin-destination/ |
| `date-hour-soo-dest-2025.csv.gz` | https://afcweb.bart.gov/ridership/origin-destination/ |
| `station-names.xls` | https://www.bart.gov/sites/default/files/docs/station-names.xls |

Note: `date-hour-soo-dest-2026.csv.gz` is listed on BART's site but is served as basically an
empty file (~20 bytes) as of August 2026, confirmed with two separate download attempts, so it's
not a download issue on my end. Excluded from the analysis, see README.md data caveat #6.

Optional (Step 3, supply-vs-demand stretch goal):

| File | Source |
|---|---|
| GTFS feed (`stop_times.txt`, `trips.txt`, `calendar.txt`) | https://www.bart.gov/schedules/developers/gtfs-realtime |

No need to unzip the `.csv.gz` files, DuckDB reads gzip directly.
