-- ============================================================
-- Q10: Conversion Funnel - Play -> Download -> Favorite
-- Skills: CTE chain, funnel analysis, conversion rate
-- ============================================================

WITH user_funnel AS (
    SELECT
        user_id,
        MAX(CASE WHEN action_type = 1 THEN 1 ELSE 0 END) AS has_play,
        MAX(CASE WHEN action_type = 2 THEN 1 ELSE 0 END) AS has_download,
        MAX(CASE WHEN action_type = 3 THEN 1 ELSE 0 END) AS has_favorite
    FROM user_actions
    GROUP BY user_id
)
SELECT
    '1. Play'                           AS funnel_step,
    COUNT(*)                            AS users,
    100.0                               AS overall_rate_pct
FROM user_funnel WHERE has_play = 1

UNION ALL

SELECT
    '2. Download'                       AS funnel_step,
    COUNT(*)                            AS users,
    ROUND(100.0 * COUNT(*) /
        (SELECT COUNT(*) FROM user_funnel WHERE has_play = 1), 1) AS overall_rate_pct
FROM user_funnel WHERE has_play = 1 AND has_download = 1

UNION ALL

SELECT
    '3. Favorite'                       AS funnel_step,
    COUNT(*)                            AS users,
    ROUND(100.0 * COUNT(*) /
        (SELECT COUNT(*) FROM user_funnel WHERE has_play = 1), 1) AS overall_rate_pct
FROM user_funnel WHERE has_play = 1 AND has_favorite = 1

UNION ALL

SELECT
    '4. Download -> Favorite'           AS funnel_step,
    COUNT(*)                            AS users,
    ROUND(100.0 * COUNT(*) /
        (SELECT COUNT(*) FROM user_funnel WHERE has_download = 1), 1) AS overall_rate_pct
FROM user_funnel WHERE has_download = 1 AND has_favorite = 1

ORDER BY funnel_step;
