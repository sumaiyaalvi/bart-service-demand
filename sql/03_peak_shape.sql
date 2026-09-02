-- 03_peak_shape.sql
-- analysis A: peak flattening -- how concentrated is weekday demand in the AM/PM peak now
-- vs 2019? this is the headline finding for the whole project

-- checked dayofweek() manually first using known dates (today, a tuesday, came back as 2), so
-- confirmed: sunday=0, monday=1, ... saturday=6. weekdays are 1 through 5

-- stage 1: total system-wide trips for each specific weekday date + hour (summing across all the
-- different origin-destination pairs for that hour)
WITH weekday_hours AS (
    SELECT SUM(trips) AS daily_hourly_trips,
           trip_date,
           year(trip_date) AS yr,
           hour
    FROM trips
    WHERE dayofweek(trip_date) BETWEEN 1 AND 5
    GROUP BY year(trip_date), hour, trip_date
),

-- stage 2: average those daily totals across all the weekdays in a year, per hour, to get a
-- "typical weekday's" ridership at that hour. also calculates each hour's share of the whole
-- weekday using a window function, so the comparison isn't thrown off by 2025 just having less
-- overall ridership than 2019 (checked in 02_validate.sql: 2025 weekday total is only about 46%
-- of 2019's)
hourly_avg AS (
    SELECT AVG(daily_hourly_trips) AS avg_trips,
           yr,
           hour,
           avg_trips / SUM(avg_trips) OVER (PARTITION BY yr) AS share_of_weekday
    FROM weekday_hours
    GROUP BY yr, hour
)

-- self-join hourly_avg to itself so 2019 and 2025 sit side by side in the same row, one row per
-- hour, easier to actually compare than two separate 24-row blocks
SELECT a.hour,
       a.share_of_weekday AS share_2019,
       b.share_of_weekday AS share_2025
FROM hourly_avg a
JOIN hourly_avg b ON a.hour = b.hour
WHERE a.yr = 2019 AND b.yr = 2025
ORDER BY a.hour;

-- findings:
-- AM peak (7-9am): 20.14% of weekday trips in 2019, down to 18.05% in 2025
-- PM peak (5-7pm): 22.59% down to 20.43%, so not just a morning thing
-- midday (12-2pm) picked up the difference: 5.75% up to 7.43% (~29% relative increase)
-- 4pm also grew a lot (7.65% to 8.82%) -- looks like the evening rush is starting earlier and
-- spreading out, not just shrinking


-- ---------------------------------------------------------------------------
-- analysis B: Tue-Thu compression -- did Mon/Fri ridership drop relative to midweek (Tue/Wed/
-- Thu)? that would be the signature of hybrid-work schedules (in the office midweek, home on
-- Mon/Fri)
-- ---------------------------------------------------------------------------

-- stage 1: total trips per specific date, all 7 days this time, not filtered to weekdays only,
-- since weekends are part of the comparison too. sorted by day-of-week number so the output
-- reads in calendar order instead of by raw date
WITH daily_total_trips AS (
    SELECT SUM(trips) AS daily_total_trips,
           trip_date,
           year(trip_date) AS yr
    FROM trips
    GROUP BY trip_date, yr
    ORDER BY dayofweek(trip_date)
)

-- stage 2: average those daily totals by day-of-week, per year, then each day's share of that
-- year's weekly total (same normalization idea as analysis A -- 2025 has less overall ridership
-- than 2019 across the board, so comparing raw averages would make every day in 2025 look
-- smaller, not just Monday and Friday specifically)
SELECT AVG(daily_total_trips) AS daily_avg_trips,
       dayname(trip_date),
       yr,
       daily_avg_trips / SUM(daily_avg_trips) OVER (PARTITION BY yr) AS share_of_week
FROM daily_total_trips
GROUP BY dayname(trip_date), yr, dayofweek(trip_date)
ORDER BY dayofweek(trip_date);

-- findings:
-- Monday: 16.60% of the week's trips in 2019, down to 14.70% in 2025
-- Friday: 16.75% down to 14.35%
-- Tuesday/Wednesday/Thursday barely moved (18.09%->18.02%, 18.28%->17.90%, 18.08%->17.56%)
-- matches the hybrid-work hypothesis -- Mon/Fri commuting dropped, midweek held roughly steady
-- unexpected bonus finding: weekends grew a lot too (Sunday 5.08%->7.42%, Saturday
-- 7.13%->10.05%, both up over 40% relative). hybrid work doesn't really predict weekend
-- behavior one way or the other, so treating this as a separate trend, not the same story
-- not excluding holidays from these day-of-week averages (a Monday that's also Labor Day, for
-- instance) -- decided that's a small enough effect to just note rather than build exclusion
-- logic for, not every employer observes every holiday and it's only a handful of days a year
