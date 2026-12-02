-- =====================================================
-- 03: attrition and retention analysis
-- =====================================================
USE hr_performance;

-- STEP 0: helper view 
DROP VIEW IF EXISTS active_pay;
CREATE VIEW active_pay AS
SELECT EMP_ID, FIRST_NAME, LAST_NAME, GENDER, ROLE, DEPT, EXP, COUNTRY,
       SALARY, EMP_RATING, LAST_HIKE_PCT, BONUS,
       ROUND(SALARY / AVG(SALARY) OVER (PARTITION BY ROLE, COUNTRY), 3) AS compa_ratio
FROM employee
WHERE EMP_STATUS = 'Active';

-- 1. Overall attrition
-- Resigned = left by choice, Terminated = company's decision
SELECT COUNT(*)                                   AS total_employees,
       SUM(EMP_STATUS <> 'Active')                AS left_company,
       SUM(EMP_STATUS = 'Resigned')               AS resigned,
       SUM(EMP_STATUS = 'Terminated')             AS terminated_count,
       ROUND(SUM(EMP_STATUS <> 'Active') * 100.0 / COUNT(*), 1) AS attrition_pct
FROM employee;

-- 2. Attrition by department
SELECT DEPT,
       COUNT(*)                                   AS total_employees,
       SUM(EMP_STATUS <> 'Active')                AS left_company,
       ROUND(SUM(EMP_STATUS <> 'Active') * 100.0 / COUNT(*), 1) AS attrition_pct
FROM employee
GROUP BY DEPT
ORDER BY attrition_pct DESC;

-- 3. Regretted attrition: people who left with a rating of 4 or 5
SELECT DEPT,
       COUNT(*) AS regretted_exits
FROM employee
WHERE EMP_STATUS <> 'Active' AND EMP_RATING >= 4
GROUP BY DEPT
ORDER BY regretted_exits DESC;

-- 4. Attrition by team lead (leads with 10 or more people reporting to them)
SELECT m.EMP_ID                                   AS lead_id,
       CONCAT(m.FIRST_NAME, ' ', m.LAST_NAME)     AS lead_name,
       m.DEPT,
       COUNT(e.EMP_ID)                            AS team_size,
       SUM(e.EMP_STATUS <> 'Active')              AS people_who_left,
       ROUND(SUM(e.EMP_STATUS <> 'Active') * 100.0 / COUNT(e.EMP_ID), 1) AS attrition_pct
FROM employee m
JOIN employee e ON e.MANAGER_ID = m.EMP_ID
WHERE m.ROLE = 'LEAD DATA SCIENTIST'
GROUP BY m.EMP_ID, m.FIRST_NAME, m.LAST_NAME, m.DEPT
HAVING team_size >= 10
ORDER BY attrition_pct DESC
LIMIT 10;

-- 5. How long did people stay before leaving?
SELECT CASE WHEN DATEDIFF(EXIT_DATE, JOIN_DATE) <= 365 THEN '1. Within 1 year'
            WHEN DATEDIFF(EXIT_DATE, JOIN_DATE) <= 730 THEN '2. 1-2 years'
            ELSE '3. More than 2 years' END       AS time_before_exit,
       COUNT(*)                                   AS employees
FROM employee
WHERE EMP_STATUS <> 'Active'
GROUP BY time_before_exit
ORDER BY time_before_exit;

-- 6. Why do people resign? (by department)
SELECT DEPT, EXIT_REASON, COUNT(*) AS employees
FROM employee
WHERE EMP_STATUS = 'Resigned'
GROUP BY DEPT, EXIT_REASON
ORDER BY DEPT, employees DESC;

-- 7. Does overtime affect attrition?
SELECT CASE WHEN OVERTIME_HOURS < 10 THEN '1. Low (under 10 hrs)'
            WHEN OVERTIME_HOURS < 20 THEN '2. Medium (10-19 hrs)'
            ELSE '3. High (20+ hrs)' END          AS overtime_level,
       COUNT(*)                                   AS employees,
       SUM(EMP_STATUS <> 'Active')                AS left_company,
       ROUND(SUM(EMP_STATUS <> 'Active') * 100.0 / COUNT(*), 1) AS attrition_pct
FROM employee
GROUP BY overtime_level
ORDER BY overtime_level;

-- 8. Does low engagement affect attrition?
SELECT CASE WHEN ENGAGEMENT_SCORE <= 6 THEN '1. Detractor (0-6)'
            WHEN ENGAGEMENT_SCORE <= 8 THEN '2. Passive (7-8)'
            ELSE '3. Promoter (9-10)' END         AS engagement_group,
       COUNT(*)                                   AS employees,
       SUM(EMP_STATUS <> 'Active')                AS left_company,
       ROUND(SUM(EMP_STATUS <> 'Active') * 100.0 / COUNT(*), 1) AS attrition_pct
FROM employee
GROUP BY engagement_group
ORDER BY engagement_group;

-- 9. Flight-risk list: active employees rated 4 or 5
-- Risk score (max 7):
--   +2 paid at least 5% below peers (compa_ratio under 0.95)
--   +2 rated 4 or 5 (everyone on this list already gets these 2 points)
--   +1 no promotion in the last 2 years (date counted from 2026-11-26)
--   +1 overtime of 20 or more hours per month
--   +1 engagement score of 5 or lower
SELECT p.EMP_ID,
       CONCAT(p.FIRST_NAME, ' ', p.LAST_NAME)     AS employee_name,
       p.DEPT, p.ROLE, p.EMP_RATING, p.compa_ratio,
       e.OVERTIME_HOURS, e.ENGAGEMENT_SCORE, e.LAST_PROMOTION_DATE,
       (p.EMP_RATING >= 4) * 2
     + (p.compa_ratio < 0.95) * 2
     + (e.LAST_PROMOTION_DATE IS NULL OR e.LAST_PROMOTION_DATE < '2024-11-26')
     + (e.OVERTIME_HOURS >= 20)
     + (e.ENGAGEMENT_SCORE <= 5)                  AS risk_score
FROM active_pay p
JOIN employee e ON e.EMP_ID = p.EMP_ID
WHERE p.EMP_RATING >= 4
ORDER BY risk_score DESC, p.compa_ratio
LIMIT 20;
