-- =====================================================
-- Phase 3E: growth and development analysis
-- "As of" date for the data is 2026-11-26.
-- =====================================================
USE hr_performance;

-- 1. Training ROI: did ratings improve after a course?
-- Compares the rating in the year of the course with the rating the year after.
SELECT t.COURSE,
       COUNT(*)                                      AS courses_taken,
       ROUND(AVG(a.RATING - b.RATING), 2)            AS avg_rating_change
FROM training t
JOIN performance_history b ON b.EMP_ID = t.EMP_ID AND b.REVIEW_YEAR = YEAR(t.COMPLETION_DATE)
JOIN performance_history a ON a.EMP_ID = t.EMP_ID AND a.REVIEW_YEAR = YEAR(t.COMPLETION_DATE) + 1
GROUP BY t.COURSE
ORDER BY avg_rating_change DESC;

-- 2. Rating change for people who trained vs people who did not
-- Uses the 2024 and 2025 ratings of employees present in both years.
SELECT CASE WHEN tr.EMP_ID IS NULL THEN 'No training in 2024' ELSE 'Trained in 2024' END AS group_name,
       COUNT(*)                                      AS employees,
       ROUND(AVG(p25.RATING - p24.RATING), 2)        AS avg_rating_change_2024_to_2025
FROM performance_history p24
JOIN performance_history p25 ON p25.EMP_ID = p24.EMP_ID AND p25.REVIEW_YEAR = 2025
LEFT JOIN (SELECT DISTINCT EMP_ID FROM training WHERE YEAR(COMPLETION_DATE) = 2024) tr
       ON tr.EMP_ID = p24.EMP_ID
WHERE p24.REVIEW_YEAR = 2024
GROUP BY group_name;

-- 3. Do more training hours go with higher ratings?
SELECT CASE WHEN TRAINING_HOURS = 0   THEN '1. None'
            WHEN TRAINING_HOURS < 40  THEN '2. Under 40 hrs'
            WHEN TRAINING_HOURS < 80  THEN '3. 40-79 hrs'
            ELSE '4. 80+ hrs' END                    AS training_level,
       COUNT(*)                                      AS employees,
       ROUND(AVG(EMP_RATING), 2)                     AS avg_rating
FROM employee
WHERE EMP_STATUS = 'Active'
GROUP BY training_level
ORDER BY training_level;

-- 4. Promotions by department
-- Share who were ever promoted, and years from joining to their latest promotion
SELECT DEPT,
       COUNT(*)                                       AS employees,
       SUM(PROMOTION_COUNT > 0)                       AS ever_promoted,
       ROUND(SUM(PROMOTION_COUNT > 0) * 100.0 / COUNT(*), 1) AS promoted_pct,
       ROUND(AVG(CASE WHEN PROMOTION_COUNT > 0
                      THEN DATEDIFF(LAST_PROMOTION_DATE, JOIN_DATE) / 365 END), 1) AS avg_years_to_latest_promotion
FROM employee
WHERE EMP_STATUS = 'Active'
GROUP BY DEPT
ORDER BY promoted_pct DESC;

-- 5. Promotion stagnation
-- Active employees rated 4 or 5, in the company 2+ years, never promoted
SELECT DEPT, COUNT(*) AS stagnating_high_performers
FROM employee
WHERE EMP_STATUS = 'Active'
  AND EMP_RATING >= 4
  AND PROMOTION_COUNT = 0
  AND DATEDIFF('2026-11-26', JOIN_DATE) / 365 >= 2
GROUP BY DEPT
ORDER BY stagnating_high_performers DESC;

-- 6. Rating trend: improved, same or dropped since the previous review
SELECT DEPT,
       SUM(EMP_RATING > PREV_RATING)   AS improved,
       SUM(EMP_RATING = PREV_RATING)   AS same,
       SUM(EMP_RATING < PREV_RATING)   AS dropped
FROM employee
WHERE EMP_STATUS = 'Active' AND PREV_RATING IS NOT NULL
GROUP BY DEPT
ORDER BY improved DESC;

-- 7. Simple 9-box grid: performance (rows) vs potential (columns)
-- Performance: rating 1-2 Low, 3 Medium, 4-5 High
-- Potential score = +1 if rating improved, +1 if 40+ training hours,
--                   +1 if 2+ certifications  ->  0 Low, 1 Medium, 2-3 High
SELECT performance_level,
       SUM(potential_level = 'Low')    AS low_potential,
       SUM(potential_level = 'Medium') AS medium_potential,
       SUM(potential_level = 'High')   AS high_potential
FROM (
    SELECT CASE WHEN EMP_RATING <= 2 THEN '1. Low performance'
                WHEN EMP_RATING = 3  THEN '2. Medium performance'
                ELSE '3. High performance' END AS performance_level,
           CASE WHEN score = 0 THEN 'Low'
                WHEN score = 1 THEN 'Medium'
                ELSE 'High' END                AS potential_level
    FROM (
        SELECT EMP_RATING,
               (COALESCE(EMP_RATING > PREV_RATING, 0))
             + (TRAINING_HOURS >= 40)
             + (CERTIFICATIONS_COUNT >= 2) AS score
        FROM employee
        WHERE EMP_STATUS = 'Active' AND ROLE <> 'PRESIDENT'
    ) s
) grid
GROUP BY performance_level
ORDER BY performance_level;
