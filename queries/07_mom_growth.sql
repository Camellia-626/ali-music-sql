-- ============================================================
-- Q7: Month-over-Month Growth Rate
-- Skills: LAG window function, CTE, growth rate calculation
-- ============================================================

WITH monthly AS (
    SELECT
        DATE_TRUNC('month', action_date)::DATE AS month,
        COUNT(*)                               AS total_actions,
        COUNT(DISTINCT user_id)                AS mau
    FROM user_actions
    GROUP BY DATE_TRUNC('month', action_date)
)
SELECT
    month,
    total_actions,
    mau,
    LAG(total_actions) OVER (ORDER BY month)          AS prev_month_actions,
    LAG(mau) OVER (ORDER BY month)                     AS prev_month_mau,
    ROUND(100.0 * (total_actions -
        LAG(total_actions) OVER (ORDER BY month)) /
        NULLIF(LAG(total_actions) OVER (ORDER BY month), 0), 2) AS action_growth_pct,
    ROUND(100.0 * (mau -
        LAG(mau) OVER (ORDER BY month)) /
        NULLIF(LAG(mau) OVER (ORDER BY month), 0), 2)           AS mau_growth_pct
FROM monthly
ORDER BY month;
