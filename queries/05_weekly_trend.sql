-- ============================================================
-- Q5: Weekly Trend - User Behavior by Day of Week
-- Skills: EXTRACT, GROUP BY, pivot-style aggregation
-- ============================================================

SELECT
    EXTRACT(DOW FROM action_date)         AS day_of_week,
    CASE EXTRACT(DOW FROM action_date)::INT
        WHEN 0 THEN 'Sun' WHEN 1 THEN 'Mon' WHEN 2 THEN 'Tue'
        WHEN 3 THEN 'Wed' WHEN 4 THEN 'Thu' WHEN 5 THEN 'Fri'
        WHEN 6 THEN 'Sat'
    END                                    AS day_name,
    COUNT(*)                               AS total_actions,
    COUNT(DISTINCT action_date)            AS days_in_sample,
    ROUND(COUNT(*) * 1.0 / COUNT(DISTINCT action_date), 0) AS avg_actions_per_day,
    SUM(CASE WHEN action_type = 1 THEN 1 ELSE 0 END) AS plays,
    SUM(CASE WHEN action_type = 2 THEN 1 ELSE 0 END) AS downloads,
    SUM(CASE WHEN action_type = 3 THEN 1 ELSE 0 END) AS favorites
FROM user_actions
GROUP BY EXTRACT(DOW FROM action_date)
ORDER BY day_of_week;
