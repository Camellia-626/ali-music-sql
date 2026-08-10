-- ============================================================
-- Q9: "Sticky" Artists - Users Who Return to Same Artist
-- Skills: COUNT DISTINCT with HAVING, subquery, artist loyalty
-- ============================================================

WITH user_artist_engagements AS (
    SELECT
        ua.user_id,
        s.artist_id,
        COUNT(DISTINCT ua.action_date) AS days_engaged,
        COUNT(*)                        AS total_actions
    FROM user_actions ua
    JOIN songs s ON ua.song_id = s.song_id
    WHERE ua.action_type = 1
    GROUP BY ua.user_id, s.artist_id
)
SELECT
    artist_id,
    COUNT(DISTINCT user_id)                           AS total_listeners,
    COUNT(DISTINCT CASE WHEN days_engaged >= 5
          THEN user_id END)                           AS loyal_listeners,  -- 5+ days
    COUNT(DISTINCT CASE WHEN days_engaged >= 10
          THEN user_id END)                           AS super_fans,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN days_engaged >= 5 THEN user_id END) /
          NULLIF(COUNT(DISTINCT user_id), 0), 1)      AS loyalty_rate_pct,
    ROUND(AVG(total_actions), 1)                      AS avg_actions_per_listener
FROM user_artist_engagements
GROUP BY artist_id
HAVING COUNT(DISTINCT user_id) >= 100  -- filter to artists with meaningful sample
ORDER BY loyalty_rate_pct DESC
LIMIT 15;
