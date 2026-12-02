-- =====================================================
-- 02: compensation analysis
-- =====================================================
USE hr_performance;

-- STEP 0: create a helper view (run this once)
-- compa_ratio = salary divided by the average salary of people with the
-- same role and country. 1.00 = paid like peers, 0.85 = 15% below peers.
DROP VIEW IF EXISTS active_pay;
CREATE VIEW active_pay AS
SELECT EMP_ID, FIRST_NAME, LAST_NAME, GENDER, ROLE, DEPT, EXP, COUNTRY,
       SALARY, EMP_RATING, LAST_HIKE_PCT, BONUS,
       ROUND(SALARY / AVG(SALARY) OVER (PARTITION BY ROLE, COUNTRY), 3) AS compa_ratio
FROM employee
WHERE EMP_STATUS = 'Active';

-- 1. Average salary by role
SELECT ROLE, COUNT(*) AS employees, ROUND(AVG(SALARY)) AS avg_salary
FROM active_pay
GROUP BY ROLE
ORDER BY avg_salary DESC;

-- 2. Average salary by country
SELECT COUNTRY, COUNT(*) AS employees, ROUND(AVG(SALARY)) AS avg_salary
FROM active_pay
GROUP BY COUNTRY
ORDER BY avg_salary DESC;

-- 3. Pay for performance: do higher ratings earn more?
-- Looks at compa_ratio so role and country do not distort the result.
SELECT EMP_RATING,
       COUNT(*)                        AS employees,
       ROUND(AVG(compa_ratio), 3)      AS avg_compa_ratio,
       ROUND(AVG(LAST_HIKE_PCT), 1)    AS avg_hike_pct,
       ROUND(AVG(BONUS))               AS avg_bonus
FROM active_pay
GROUP BY EMP_RATING
ORDER BY EMP_RATING;

-- 4. Are top performers paid fairly in every department?
-- Only employees rated 4 or 5. A value below 1.00 means paid below peers.
SELECT DEPT,
       COUNT(*)                   AS top_performers,
       ROUND(AVG(compa_ratio), 3) AS avg_compa_ratio
FROM active_pay
WHERE EMP_RATING >= 4
GROUP BY DEPT
ORDER BY avg_compa_ratio;

-- 5. Gender pay gap by department (data scientists only)
-- Compares compa_ratio, so role and country are already accounted for.
SELECT DEPT,
       ROUND(AVG(CASE WHEN GENDER = 'M' THEN compa_ratio END), 3) AS male_compa_ratio,
       ROUND(AVG(CASE WHEN GENDER = 'F' THEN compa_ratio END), 3) AS female_compa_ratio,
       ROUND(AVG(CASE WHEN GENDER = 'M' THEN compa_ratio END)
           - AVG(CASE WHEN GENDER = 'F' THEN compa_ratio END), 3) AS gap
FROM active_pay
WHERE ROLE LIKE '%DATA SCIENTIST%'
GROUP BY DEPT
ORDER BY gap DESC;

-- 6. Underpaid high performers (possible flight risks)
-- Rating 4 or 5 and paid at least 10% below peers
SELECT EMP_ID, CONCAT(FIRST_NAME, ' ', LAST_NAME) AS employee_name,
       ROLE, DEPT, COUNTRY, SALARY, EMP_RATING, compa_ratio
FROM active_pay
WHERE EMP_RATING >= 4 AND compa_ratio < 0.90
ORDER BY compa_ratio
LIMIT 20;

-- 7. Top 3 earners in each department
SELECT DEPT, EMP_ID, ROLE, SALARY, salary_rank
FROM (
    SELECT DEPT, EMP_ID, ROLE, SALARY,
           RANK() OVER (PARTITION BY DEPT ORDER BY SALARY DESC) AS salary_rank
    FROM active_pay
) ranked
WHERE salary_rank <= 3
ORDER BY DEPT, salary_rank;
