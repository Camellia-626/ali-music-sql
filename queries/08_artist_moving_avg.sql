-- ============================================================
-- Q8: Artist Performance - Play Count with Moving Average
-- Skills: ROWS BETWEEN window clause, moving average, per-artist trend
-- ============================================================

WITH artist_daily AS (
    SELECT
        s.artist_id,
        ua.action_date,
        COUNT(*) AS daily_plays
    FROM user_actions ua
    JOIN songs s ON ua.song_id = s.song_id
    WHERE ua.action_type = 1
    GROUP BY s.artist_id, ua.action_date
)
SELECT
    artist_id,
    action_date,
    daily_plays,
    ROUND(AVG(daily_plays) OVER (
        PARTITION BY artist_id
        ORDER BY action_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ), 1) AS plays_7day_avg,
    ROUND(AVG(daily_plays) OVER (
        PARTITION BY artist_id
        ORDER BY action_date
        ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
    ), 1) AS plays_30day_avg,
    ROW_NUMBER() OVER (
        PARTITION BY artist_id
        ORDER BY daily_plays DESC
    ) AS peak_day_rank
FROM artist_daily
WHERE artist_id IN (
    -- Pick top 5 artists by total plays
    SELECT artist_id
    FROM (
        SELECT s2.artist_id, COUNT(*) AS cnt
        FROM user_actions ua2
        JOIN songs s2 ON ua2.song_id = s2.song_id
        WHERE ua2.action_type = 1
        GROUP BY s2.artist_id
        ORDER BY cnt DESC
        LIMIT 5
    ) top5
)
ORDER BY artist_id, action_date
LIMIT 50;
