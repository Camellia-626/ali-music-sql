-- ============================================================
-- Q2: Daily Active Users (DAU) by Month
-- Skills: DATE_TRUNC, GROUP BY, subquery, CTE
-- ============================================================

WITH daily_stats AS (
    SELECT
        action_date,
        COUNT(DISTINCT user_id) AS dau,
        COUNT(*)                AS total_actions
    FROM user_actions
    GROUP BY action_date
)
SELECT
    DATE_TRUNC('month', action_date)::DATE AS month,
    ROUND(AVG(dau), 0)                     AS avg_dau,
    MAX(dau)                               AS peak_dau,
    MIN(dau)                               AS min_dau,
    SUM(total_actions)                     AS monthly_actions,
    ROUND(SUM(total_actions) * 1.0 / COUNT(*), 0) AS avg_daily_actions
FROM daily_stats
GROUP BY DATE_TRUNC('month', action_date)
ORDER BY month;
