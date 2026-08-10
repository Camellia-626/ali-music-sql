-- ============================================================
-- Q3: Artist Play Count Ranking (Top 20)
-- Skills: JOIN, GROUP BY, ORDER BY, LIMIT, RANK() window function
-- ============================================================

SELECT
    RANK() OVER (ORDER BY COUNT(*) DESC)   AS rank,
    s.artist_id,
    COUNT(*)                                AS total_plays,
    COUNT(DISTINCT ua.user_id)              AS unique_listeners,
    COUNT(DISTINCT ua.song_id)              AS songs_played,
    ROUND(COUNT(*) * 1.0 / COUNT(DISTINCT ua.user_id), 1) AS plays_per_listener
FROM user_actions ua
JOIN songs s ON ua.song_id = s.song_id
WHERE ua.action_type = 1  -- plays only
GROUP BY s.artist_id
ORDER BY total_plays DESC
LIMIT 20;
