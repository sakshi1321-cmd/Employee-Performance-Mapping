-- =====================================================
--04: projects and resourcing analysis
-- "As of" date for the data is 2026-11-26.
-- Project status: DONE (finished), WIP (running, on schedule), DELAYED (still open and past its planned date), CANCELLED.
-- =====================================================
USE hr_performance;

-- 1. Projects by domain and status
SELECT DOMAIN,
       COUNT(*)                  AS total_projects,
       SUM(STATUS = 'DONE')      AS done,
       SUM(STATUS = 'WIP')       AS in_progress,
       SUM(STATUS = 'DELAYED')   AS delayed_count,
       SUM(STATUS = 'CANCELLED') AS cancelled
FROM project
GROUP BY DOMAIN
ORDER BY total_projects DESC;

-- 2. On-time delivery for finished projects
-- On time = actual closure date is on or before the planned date
SELECT DOMAIN,
       COUNT(*)                                             AS finished_projects,
       SUM(ACTUAL_CLOSURE_DATE <= CLOSURE_DATE)             AS on_time,
       ROUND(SUM(ACTUAL_CLOSURE_DATE <= CLOSURE_DATE) * 100.0 / COUNT(*), 1) AS on_time_pct,
       ROUND(AVG(DATEDIFF(ACTUAL_CLOSURE_DATE, CLOSURE_DATE)), 1)           AS avg_days_late
FROM project
WHERE STATUS = 'DONE'
GROUP BY DOMAIN
ORDER BY on_time_pct;

-- 3. Projects that are open and past their planned date
SELECT PROJECT_ID, PROJECT_NAME, DOMAIN, CLOSURE_DATE,
       DATEDIFF('2026-11-26', CLOSURE_DATE) AS days_overdue
FROM project
WHERE STATUS = 'DELAYED'
ORDER BY days_overdue DESC;

-- 4. Cost overrun by status
-- Overrun = how much more (or less) than the budget has been spent.
-- WIP projects are still running, so their cost is only the spend so far.
SELECT STATUS,
       COUNT(*)                                                AS projects,
       ROUND(AVG((ACTUAL_COST - BUDGET) * 100.0 / BUDGET), 1)  AS avg_cost_vs_budget_pct
FROM project
WHERE STATUS IN ('DONE', 'DELAYED')
GROUP BY STATUS;

-- 5. Profit by domain (finished projects only)
SELECT DOMAIN,
       COUNT(*)                                   AS projects,
       SUM(REVENUE)                               AS total_revenue,
       SUM(ACTUAL_COST)                           AS total_cost,
       SUM(REVENUE - ACTUAL_COST)                 AS profit,
       ROUND(SUM(REVENUE - ACTUAL_COST) * 100.0 / SUM(REVENUE), 1) AS profit_margin_pct
FROM project
WHERE STATUS = 'DONE'
GROUP BY DOMAIN
ORDER BY profit_margin_pct DESC;

-- 6. Are late projects staffed by less experienced people?
-- Late = still delayed, or finished after the planned date
SELECT CASE WHEN p.STATUS = 'DELAYED' OR p.ACTUAL_CLOSURE_DATE > p.CLOSURE_DATE
            THEN 'Late or delayed' ELSE 'On time' END AS delivery,
       COUNT(DISTINCT p.PROJECT_ID)                    AS projects,
       COUNT(*)                                        AS assignments,
       ROUND(AVG(e.EXP), 1)                            AS avg_experience_years,
       ROUND(SUM(e.ROLE IN ('JUNIOR DATA SCIENTIST', 'ASSOCIATE DATA SCIENTIST')) * 100.0 / COUNT(*), 1) AS pct_junior_staff
FROM project_assignment a
JOIN project  p ON p.PROJECT_ID = a.PROJECT_ID
JOIN employee e ON e.EMP_ID     = a.EMP_ID
WHERE p.STATUS IN ('DONE', 'DELAYED')
GROUP BY delivery;

-- 7. Current utilization by department
-- Current allocation = sum of ALLOCATION_PCT on assignments still running
-- on 2026-11-26. 100 = fully booked, above 100 = overloaded, 0 = bench.
SELECT e.DEPT,
       COUNT(*)                                       AS active_employees,
       ROUND(AVG(COALESCE(c.allocation, 0)), 1)       AS avg_allocation_pct,
       SUM(COALESCE(c.allocation, 0) > 100)           AS overloaded,
       SUM(c.allocation IS NULL)                      AS on_bench
FROM employee e
LEFT JOIN (
    SELECT EMP_ID, SUM(ALLOCATION_PCT) AS allocation
    FROM project_assignment
    WHERE END_DATE >= '2026-11-26'
    GROUP BY EMP_ID
) c ON c.EMP_ID = e.EMP_ID
WHERE e.EMP_STATUS = 'Active' AND e.ROLE <> 'PRESIDENT'
GROUP BY e.DEPT
ORDER BY avg_allocation_pct DESC;

-- 8. Overloaded employees and their overtime
-- Allocation above 100 should line up with high overtime (burnout risk)
SELECT CASE WHEN c.allocation > 100 THEN 'Overloaded (over 100%)'
            ELSE 'Within capacity' END                AS workload,
       COUNT(*)                                       AS employees,
       ROUND(AVG(e.OVERTIME_HOURS), 1)                AS avg_overtime_hours,
       ROUND(AVG(e.ENGAGEMENT_SCORE), 1)              AS avg_engagement
FROM employee e
JOIN (
    SELECT EMP_ID, SUM(ALLOCATION_PCT) AS allocation
    FROM project_assignment
    WHERE END_DATE >= '2026-11-26'
    GROUP BY EMP_ID
) c ON c.EMP_ID = e.EMP_ID
WHERE e.EMP_STATUS = 'Active'
GROUP BY workload;

-- 9. Bench: active employees with no current project
SELECT e.DEPT, COUNT(*) AS employees_on_bench
FROM employee e
LEFT JOIN (
    SELECT DISTINCT EMP_ID FROM project_assignment WHERE END_DATE >= '2026-11-26'
) c ON c.EMP_ID = e.EMP_ID
WHERE e.EMP_STATUS = 'Active'
  AND e.ROLE <> 'PRESIDENT'
  AND c.EMP_ID IS NULL
GROUP BY e.DEPT
ORDER BY employees_on_bench DESC;

-- 10. Five most and five least profitable finished projects
(SELECT PROJECT_ID, PROJECT_NAME, DOMAIN, REVENUE - ACTUAL_COST AS profit, 'Top 5' AS ranking
 FROM project WHERE STATUS = 'DONE' ORDER BY profit DESC LIMIT 5)
UNION ALL
(SELECT PROJECT_ID, PROJECT_NAME, DOMAIN, REVENUE - ACTUAL_COST AS profit, 'Bottom 5' AS ranking
 FROM project WHERE STATUS = 'DONE' ORDER BY profit ASC LIMIT 5);
