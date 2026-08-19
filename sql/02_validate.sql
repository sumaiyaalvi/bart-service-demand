-- 02_validate.sql
-- sanity-checking the loaded data before trusting any of the actual analysis

-- row counts, date range, and total trips per year, also checked these totals against BART's
-- published numbers (2024: 50,656,380, 2025: 55,610,841). came out within about 2%, close enough
-- to trust the load worked
SELECT COUNT(*) AS row_count,
       MIN(trip_date) AS earliest_date,
       MAX(trip_date) AS latest_date,
       SUM(trips) AS total_trips
FROM trips
GROUP BY year(trip_date);

-- which years does each station code actually show up in, checking this because new stations
-- (warm springs 2017, milpitas + berryessa 2020) shouldn't be compared against a 2019 baseline
-- they didn't exist for
SELECT origin,
       MIN(year(trip_date)) AS earliest_year,
       MAX(year(trip_date)) AS latest_year
FROM trips
GROUP BY origin
ORDER BY earliest_year DESC;

-- follow-up: milpitas and berryessa both showed an earliest_year of 2019 above, which looked
-- wrong since they didn't officially open until 2020. checked actual volume to see what's
-- going on
SELECT origin,
       COUNT(*) AS num_entries,
       SUM(trips) AS num_trips
FROM trips
WHERE origin IN ('MLPT', 'BERY', 'WARM', '12TH') AND year(trip_date) = 2019
GROUP BY origin;

-- MLPT: 90 rows / 340 trips, BERY: 82 rows / 284 trips, basically nothing compared to a real
-- station like 12TH (278,088 rows / 3.85M trips). looks like pre-opening test activity (test
-- trains, employee badge taps, etc), not real ridership, so need to exclude these two from any
-- 2019-baseline comparison later (station recovery analysis especially)
-- WARM came back with 191,712 rows / 1.28M trips though, same scale as a normal station, since
-- it opened back in 2017, so warm springs is fine to include, it's specifically milpitas and
-- berryessa that need the exclusion
