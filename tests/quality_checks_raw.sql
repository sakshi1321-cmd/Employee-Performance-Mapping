/* 
===============================================================================
Quality Checks
===============================================================================

USE hr_performance;

-- 1. Row counts
-- Expected: 700 / 60 / 679 / 1863 / 1535 / 1161
SELECT 'employee' AS table_name, COUNT(*) AS total_rows FROM employee
UNION ALL SELECT 'project', COUNT(*) FROM project
UNION ALL SELECT 'data_science_team', COUNT(*) FROM data_science_team
UNION ALL SELECT 'project_assignment', COUNT(*) FROM project_assignment
UNION ALL SELECT 'performance_history', COUNT(*) FROM performance_history
UNION ALL SELECT 'training', COUNT(*) FROM training;

-- 2. Duplicate employee IDs
-- Expected: no rows
SELECT EMP_ID, COUNT(*) AS times_found
FROM employee
GROUP BY EMP_ID
HAVING COUNT(*) > 1;

-- 3. Empty (NULL) values in important employee columns
-- Expected: all zeros except MANAGER_ID = 1 (the President)
SELECT
    SUM(SALARY IS NULL)      AS missing_salary,
    SUM(EMP_RATING IS NULL)  AS missing_rating,
    SUM(JOIN_DATE IS NULL)   AS missing_join_date,
    SUM(MANAGER_ID IS NULL)  AS missing_manager
FROM employee;

-- 4. Empty values that ARE expected
-- Exit date is empty only for Active staff, so Active should show 636 with no exit date
SELECT EMP_STATUS,
       COUNT(*)                   AS employees,
       SUM(EXIT_DATE IS NULL)     AS no_exit_date
FROM employee
GROUP BY EMP_STATUS;

-- 5. Ratings outside 1 to 5
-- Expected: 0
SELECT COUNT(*) AS bad_ratings
FROM employee
WHERE EMP_RATING NOT BETWEEN 1 AND 5;

-- 6. Exit date before join date
-- Expected: 0
SELECT COUNT(*) AS bad_dates
FROM employee
WHERE EXIT_DATE < JOIN_DATE;

-- 7. Employees whose manager does not exist
-- Expected: 0
SELECT COUNT(*) AS missing_managers
FROM employee e
LEFT JOIN employee m ON e.MANAGER_ID = m.EMP_ID
WHERE e.MANAGER_ID IS NOT NULL AND m.EMP_ID IS NULL;

-- 8. Assignments pointing to a project that does not exist
-- Expected: 0
SELECT COUNT(*) AS orphan_assignments
FROM project_assignment a
LEFT JOIN project p ON a.PROJECT_ID = p.PROJECT_ID
WHERE p.PROJECT_ID IS NULL;

-- 9. Employees with more than 120% allocation on current projects
-- Expected: no rows (a few people above 100% are normal, above 120% is not)
SELECT EMP_ID, SUM(ALLOCATION_PCT) AS current_allocation
FROM project_assignment
WHERE END_DATE >= '2026-11-26'
GROUP BY EMP_ID
HAVING SUM(ALLOCATION_PCT) > 120;

-- 10. Quick profile of the main columns
SELECT DEPT, COUNT(*) AS employees, ROUND(AVG(SALARY)) AS avg_salary, ROUND(AVG(EMP_RATING), 2) AS avg_rating
FROM employee
GROUP BY DEPT
ORDER BY employees DESC;

