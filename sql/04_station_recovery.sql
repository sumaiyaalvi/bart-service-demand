-- 04_station_recovery.sql
-- Analysis C: Station-level recovery divergence -- which stations came back, which didn't?
-- Analysis D: Directional imbalance -- full trains one way, empty the other?
-- Analysis E: OD pair churn -- which specific journeys grew or died? (RANK() over growth/decline)

-- ---------------------------------------------------------------------------
-- analysis C: station recovery -- which stations came back closest to their 2019 volume?
-- ---------------------------------------------------------------------------

-- stage 1: total trips per origin station for 2019 and 2025 (all days, not just weekdays).
-- leaving out MLPT and BERY since their 2019 data is just pre-opening test activity, not real
-- ridership (see README caveat 2). using origin as "the station", so this really counts
-- departures from a station, not arrivals
WITH origin_trips AS (
    SELECT origin,
           year(trip_date) AS yr,
           SUM(trips) AS total_trips
    FROM trips
    WHERE yr IN (2019, 2025) AND origin NOT IN ('MLPT', 'BERY')
    GROUP BY yr, origin
)

-- stage 2: self-join so each station's 2019 and 2025 totals sit in the same row, then
-- % of 2019 ridership recovered, sorted so the worst-recovered stations come first
SELECT a.origin,
       a.total_trips AS trips_2019,
       b.total_trips AS trips_2025,
       (trips_2025 / trips_2019) * 100 AS pct_recovered
FROM origin_trips a
JOIN origin_trips b ON a.origin = b.origin
WHERE a.yr = 2019 AND b.yr = 2025
ORDER BY pct_recovered ASC;

-- findings (48 stations total, nothing over 100%, no extreme values):
-- lowest: WARM 29.8%, MONT 33.1%, MLBR 34.6%, NCON 35.5%, PHIL 36.6%, FRMT 38.6%
-- highest: SFIA 75.3%, ANTC 63.9%, RICH 60.4%, PITT 58.4%, DBRK 58.4%, SANL 56.5%
-- airport leading makes sense since those trips aren't tied to office schedules
-- not a clean "suburbs are low" pattern: DUBL/WDUB are around 40%, but ANTC/PITT/RICH are also
-- far-out stations and sit near the top
-- WARM being last is probably partly a network change, not just lost riders. in 2019 it was the
-- end of the line, and Milpitas/Berryessa opened in 2020, so riders could start boarding farther
-- south. haven't verified this directly, it's a hypothesis
--
-- TODO: compute the system-wide all-days recovery from this same data (sum of 2025 / sum of
-- 2019) so stations can be compared against it. the 46% from analysis A is weekday-only, so it's
-- not the right comparison for this query
-- TODO: look at weekday vs weekend recovery per station, commuter stations should show a bigger
-- gap between the two

-- ---------------------------------------------------------------------------
-- analysis D and E, not started yet
-- ---------------------------------------------------------------------------
-- TODO:
--   2. Self-join outbound vs inbound flow by hour/segment on weekdays to find net imbalance.
--   3. Top movers (growth and decline) among OD pairs using window functions.
