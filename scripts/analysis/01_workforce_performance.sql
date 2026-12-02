-- =====================================================
-- Phase 01: workforce and performance analysis
-- =====================================================
USE hr_performance;

-- 1. How many employees are in each department right now?
SELECT DEPT, COUNT(*) AS active_employees
FROM employee
WHERE EMP_STATUS = 'Active'
GROUP BY DEPT
ORDER BY active_employees DESC;

-- 2. Rating distribution by department (how many people got each rating)
SELECT DEPT,
       SUM(EMP_RATING = 1) AS rating_1,
       SUM(EMP_RATING = 2) AS rating_2,
       SUM(EMP_RATING = 3) AS rating_3,
       SUM(EMP_RATING = 4) AS rating_4,
       SUM(EMP_RATING = 5) AS rating_5,
       ROUND(AVG(EMP_RATING), 2) AS avg_rating
FROM employee
WHERE EMP_STATUS = 'Active'
GROUP BY DEPT
ORDER BY avg_rating DESC;

-- 3. Share of employees in each rating band
-- Poor = 1-2, Average = 3, Excellent = 4-5
SELECT
    CASE WHEN EMP_RATING <= 2 THEN 'Poor'
         WHEN EMP_RATING = 3  THEN 'Average'
         ELSE 'Excellent' END                            AS rating_band,
    COUNT(*)                                             AS employees,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM employee WHERE EMP_STATUS = 'Active'), 1) AS percent_of_active
FROM employee
WHERE EMP_STATUS = 'Active'
GROUP BY rating_band
ORDER BY employees DESC;

-- 4. Does experience drive performance?
-- Average rating and average salary by experience band
SELECT
    CASE WHEN EXP <= 2  THEN '0-2 years'
         WHEN EXP <= 5  THEN '3-5 years'
         WHEN EXP <= 10 THEN '6-10 years'
         ELSE '10+ years' END                AS experience_band,
    COUNT(*)                                 AS employees,
    ROUND(AVG(EMP_RATING), 2)                AS avg_rating,
    ROUND(AVG(SALARY))                       AS avg_salary
FROM employee
WHERE EMP_STATUS = 'Active'
GROUP BY experience_band
ORDER BY MIN(EXP);

-- 5. Manager scorecard for team leads
-- Team size, average rating of the team, and how many team members left
SELECT m.EMP_ID                                AS lead_id,
       CONCAT(m.FIRST_NAME, ' ', m.LAST_NAME)  AS lead_name,
       m.DEPT,
       COUNT(e.EMP_ID)                         AS team_size,
       ROUND(AVG(e.EMP_RATING), 2)             AS avg_team_rating,
       SUM(e.EMP_STATUS <> 'Active')           AS people_who_left
FROM employee m
JOIN employee e ON e.MANAGER_ID = m.EMP_ID
WHERE m.ROLE = 'LEAD DATA SCIENTIST'
GROUP BY m.EMP_ID, m.FIRST_NAME, m.LAST_NAME, m.DEPT
ORDER BY avg_team_rating DESC;

-- 6. Appraisal calibration check
-- Leads where more than half of the team has a rating of 4 or 5
SELECT m.EMP_ID                                AS lead_id,
       CONCAT(m.FIRST_NAME, ' ', m.LAST_NAME)  AS lead_name,
       m.DEPT,
       COUNT(e.EMP_ID)                         AS team_size,
       ROUND(SUM(e.EMP_RATING >= 4) * 100.0 / COUNT(e.EMP_ID), 1) AS percent_rated_4_or_5
FROM employee m
JOIN employee e ON e.MANAGER_ID = m.EMP_ID
WHERE m.ROLE = 'LEAD DATA SCIENTIST'
GROUP BY m.EMP_ID, m.FIRST_NAME, m.LAST_NAME, m.DEPT
HAVING percent_rated_4_or_5 > 50
ORDER BY percent_rated_4_or_5 DESC;
