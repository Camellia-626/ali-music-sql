-- ============================================================
-- Q4: Pareto Analysis - Head Concentration of Plays
-- Skills: Window functions (SUM OVER), cumulative distribution, CASE
-- ============================================================

WITH artist_plays AS (
    SELECT
        s.artist_id,
        COUNT(*) AS play_count
    FROM user_actions ua
    JOIN songs s ON ua.song_id = s.song_id
    WHERE ua.action_type = 1
    GROUP BY s.artist_id
),
ranked AS (
    SELECT
        artist_id,
        play_count,
        ROW_NUMBER() OVER (ORDER BY play_count DESC) AS rn,
        SUM(play_count) OVER (ORDER BY play_count DESC) AS running_sum,
        SUM(play_count) OVER ()                        AS total_sum
    FROM artist_plays
)
SELECT
    artist_id,
    play_count,
    ROUND(100.0 * running_sum / total_sum, 1) AS cumulative_pct,
    ROUND(100.0 * rn / (SELECT COUNT(*) FROM artist_plays), 1) AS artist_pct,
    CASE
        WHEN rn <= (SELECT COUNT(*) FROM artist_plays) * 0.05 THEN 'Top 5%'
        WHEN rn <= (SELECT COUNT(*) FROM artist_plays) * 0.20 THEN 'Top 20%'
        WHEN rn <= (SELECT COUNT(*) FROM artist_plays) * 0.50 THEN 'Mid 50%'
        ELSE 'Tail'
    END AS segment
FROM ranked
ORDER BY rn
LIMIT 30;
