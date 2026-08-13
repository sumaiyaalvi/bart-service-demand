-- 01_load.sql
-- loading the raw bart data into duckdb: hourly trips + a station code/name lookup

-- using 2019 (pre-pandemic baseline) + 2024 + 2025 (current). skipping 2020-2023 since covid
-- messed up ridership too much to be useful here. 2026 was supposed to be included too but the
-- file BART provides for it is basically empty (20 bytes, even after redownloading with save
-- link as), so leaving it out for now -- noted in the README caveats.

-- these files have no header row, so columns have to be defined manually instead of letting
-- duckdb guess them
-- using CREATE OR REPLACE so this can be re-run safely against an existing database file
-- (bart.duckdb persists between sessions, so a plain CREATE TABLE would error on a second run)
CREATE OR REPLACE TABLE trips AS
SELECT *
FROM read_csv(
    'data/date-hour-soo-dest-*.csv.gz',
    columns = {
        'trip_date'   : 'DATE',
        'hour'        : 'INTEGER',
        'origin'      : 'VARCHAR',
        'destination' : 'VARCHAR',
        'trips'       : 'integer'
    },
    header = false
);

-- checked this against BART's published totals (50,656,380 for 2024 and 55,610,841 for 2025) --
-- came out within ~2%, close enough to trust the load worked

-- station code/name lookup
-- NOTE: not using station-names.xls from BART's ridership page here -- its codes are 2 letters
-- (like 'RM' for richmond) which don't match the 4-letter codes in the trips data (like 'RICH').
-- using BART's GTFS feed instead (stops.txt), which uses the same 4-letter codes as trips does.

-- stops.txt has a real header row so read_csv_auto can figure out the columns on its own
CREATE OR REPLACE TABLE stops AS
SELECT * FROM read_csv_auto('data/gtfs/stops.txt');

-- stops.txt has multiple rows per station (platforms, entrances, etc) -- location_type = 1
-- is the one row per station we actually want, confirmed this gives exactly 50 rows which
-- matches BART's current station count
CREATE OR REPLACE TABLE stations AS
SELECT
    stop_id   AS station_code,
    stop_name AS station_name,
    stop_lat  AS station_lat,
    stop_lon  AS station_lon
FROM stops
WHERE location_type = 1;
