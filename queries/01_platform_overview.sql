-- ============================================================
-- Q1: Platform Overview - Core Business Metrics
-- Skills: COUNT, DISTINCT, SUM, GROUP BY, date range, ratio
-- ============================================================

SELECT
    -- Scale metrics
    COUNT(*)                    AS total_actions,
    COUNT(DISTINCT user_id)     AS unique_users,
    COUNT(DISTINCT ua.song_id)  AS unique_songs,
    COUNT(DISTINCT s.artist_id) AS unique_artists,

    -- Date range
    MIN(action_date)            AS start_date,
    MAX(action_date)            AS end_date,
    (MAX(action_date) - MIN(action_date)) AS days_span,

    -- Action breakdown
    SUM(CASE WHEN action_type = 1 THEN 1 ELSE 0 END) AS plays,
    SUM(CASE WHEN action_type = 2 THEN 1 ELSE 0 END) AS downloads,
    SUM(CASE WHEN action_type = 3 THEN 1 ELSE 0 END) AS favorites,

    -- Conversion ratios
    ROUND(100.0 * SUM(CASE WHEN action_type = 2 THEN 1 ELSE 0 END) /
          NULLIF(SUM(CASE WHEN action_type = 1 THEN 1 ELSE 0 END), 0), 2) AS download_rate_pct,
    ROUND(100.0 * SUM(CASE WHEN action_type = 3 THEN 1 ELSE 0 END) /
          NULLIF(SUM(CASE WHEN action_type = 1 THEN 1 ELSE 0 END), 0), 2) AS favorite_rate_pct

FROM user_actions ua
JOIN songs s ON ua.song_id = s.song_id;
