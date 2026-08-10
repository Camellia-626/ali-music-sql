-- ============================================================
-- Q6: User Listening Behavior Distribution
-- Skills: NTILE, CASE, histogram-style aggregation, user segmentation
-- ============================================================

WITH user_stats AS (
    SELECT
        user_id,
        COUNT(*)                                                 AS total_actions,
        SUM(CASE WHEN action_type = 1 THEN 1 ELSE 0 END)        AS plays,
        SUM(CASE WHEN action_type = 2 THEN 1 ELSE 0 END)        AS downloads,
        SUM(CASE WHEN action_type = 3 THEN 1 ELSE 0 END)        AS favorites,
        COUNT(DISTINCT action_date)                              AS active_days,
        COUNT(DISTINCT song_id)                                  AS unique_songs
    FROM user_actions
    GROUP BY user_id
),
segmented AS (
    SELECT
        *,
        NTILE(5) OVER (ORDER BY total_actions) AS activity_quintile
    FROM user_stats
)
SELECT
    activity_quintile,
    CASE activity_quintile
        WHEN 1 THEN 'Lowest 20%'
        WHEN 2 THEN 'Low-Mid 20%'
        WHEN 3 THEN 'Middle 20%'
        WHEN 4 THEN 'Mid-High 20%'
        WHEN 5 THEN 'Top 20%'
    END                                              AS segment_label,
    COUNT(*)                                         AS user_count,
    ROUND(AVG(total_actions), 1)                      AS avg_actions,
    ROUND(AVG(plays), 1)                              AS avg_plays,
    ROUND(AVG(downloads), 1)                          AS avg_downloads,
    ROUND(AVG(active_days), 1)                        AS avg_active_days,
    ROUND(AVG(unique_songs), 1)                       AS avg_unique_songs,
    SUM(total_actions)                                AS segment_total_actions,
    ROUND(100.0 * SUM(total_actions) /
          SUM(SUM(total_actions)) OVER (), 1)         AS pct_of_total_actions
FROM segmented
GROUP BY activity_quintile
ORDER BY activity_quintile;
