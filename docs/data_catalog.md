📘 Data Catalog – Employee Performance Mapping Project

This document describes every table in the Employee Performance Mapping project. For each table it gives the purpose, the row count, and the column-level details: data type, description and possible values where applicable.

> ⚠️ **All data is synthetic.** It was generated for this portfolio project and does not describe real people or a real company. Values are as of **26 Nov 2026**. Salaries are annual and in USD.

🗂️ **Tables at a glance**

| Table | Rows | Purpose |
|---|---|---|
| employee | 700 | One row per employee: job details, pay, rating, manager, tenure, workload and engagement |
| project | 60 | One row per project: domain, dates, status, cost and revenue |
| data_science_team | 679 | The employees in data scientist roles, with a primary skill |
| project_assignment | 1,863 | Which employee worked on which project, with allocation and hours |
| performance_history | 1,535 | Yearly performance ratings from 2022 to 2025 |
| training | 1,161 | Training courses completed by employees |

🔗 **Relationships**

- `employee.EMP_ID` → `project_assignment.EMP_ID` (one to many)
- `project.PROJECT_ID` → `project_assignment.PROJECT_ID` (one to many)
- `employee.EMP_ID` → `performance_history.EMP_ID` (one to many)
- `employee.EMP_ID` → `training.EMP_ID` (one to many)
- `employee.EMP_ID` → `data_science_team.EMP_ID` (one to one, the team is a subset of employees)
- `employee.MANAGER_ID` → `employee.EMP_ID` (self reference for the reporting line)
- `employee.PROJECT_ID` → `project.PROJECT_ID` (the employee's main project)
- `project.PROJECT_MANAGER_ID` → `employee.EMP_ID`
- `performance_history.REVIEWER_ID` → `employee.EMP_ID`

🧩 1. employee

Description: Contains every employee, including those who have left. Combines the original employee fields with tenure, attrition, pay history, workload and engagement fields added for richer analysis.

Original columns

| Column Name | Data Type | Description |
|---|---|---|
| EMP_ID | VARCHAR | Unique identifier for each employee (primary key), e.g. E001 |
| PROJECT_ID | VARCHAR | Main project of the employee. Empty for the President, people on the bench and a few leavers |
| FIRST_NAME | VARCHAR | Employee's first name |
| LAST_NAME | VARCHAR | Employee's last name |
| GENDER | VARCHAR | M or F |
| ROLE | VARCHAR | PRESIDENT, SENIOR MANAGER, MANAGER, LEAD DATA SCIENTIST, SENIOR DATA SCIENTIST, ASSOCIATE DATA SCIENTIST, JUNIOR DATA SCIENTIST |
| DEPT | VARCHAR | AUTOMOTIVE, ECOMMERCE, FINANCE, HEALTHCARE, RETAIL, or CORPORATE (President only) |
| EXP | INT | Total years of experience (0 to 24) |
| COUNTRY | VARCHAR | Country of the employee: Australia, Brazil, Canada, China, France, Germany, India, Japan, Mexico, South Africa, UK, USA |
| CONTINENT | VARCHAR | Africa, Asia, Europe, North America, Oceania, South America |
| SALARY | INT | Current annual salary in USD |
| EMP_RATING | INT | Latest performance rating, 1 (lowest) to 5 (highest) |
| MANAGER_ID | VARCHAR | EMP_ID of the employee's manager. Empty only for the President |

Added columns

| Column Name | Data Type | Description |
|---|---|---|
| JOIN_DATE | DATE | Date the employee joined |
| EMP_STATUS | VARCHAR | Active, Resigned or Terminated |
| EXIT_DATE | DATE | Date the employee left. Empty for active employees |
| EXIT_REASON | VARCHAR | Better Pay, Career Growth, Work-Life Balance, Relocation, Manager Issues, Higher Studies (resignations) or Performance (terminations). Empty for active employees |
| PREV_RATING | INT | Rating from the previous review, 1 to 5. Empty if there is no earlier review |
| LAST_PROMOTION_DATE | DATE | Date of the latest promotion. Empty if never promoted |
| PROMOTION_COUNT | INT | Number of promotions received |
| LAST_HIKE_PCT | DECIMAL | Percentage salary increase at the last review |
| BONUS | INT | Annual bonus in USD, linked to rating |
| LEAVES_TAKEN | INT | Leave days taken per year |
| OVERTIME_HOURS | INT | Average overtime hours per month |
| TRAINING_HOURS | INT | Total training hours completed |
| ENGAGEMENT_SCORE | INT | Engagement survey score, 0 to 10 (9 to 10 promoter, 7 to 8 passive, 0 to 6 detractor) |
| WORK_MODE | VARCHAR | Remote, Hybrid or Onsite |
| EDUCATION_LEVEL | VARCHAR | Bachelors, Masters or PhD |
| HIRE_SOURCE | VARCHAR | Referral, Campus, Job Portal, Agency or LinkedIn |
| CERTIFICATIONS_COUNT | INT | Number of professional certifications |

🧩 2. project

Description: Contains the client projects of the company, including planned and actual dates, status, cost and revenue.

| Column Name | Data Type | Description |
|---|---|---|
| PROJECT_ID | VARCHAR | Unique identifier for each project (primary key), e.g. P101 |
| PROJECT_NAME | VARCHAR | Project name, including the client |
| DOMAIN | VARCHAR | Healthcare, Retail, Finance, Automotive, E-commerce or Telecom |
| START_DATE | DATE | Date the project started |
| CLOSURE_DATE | DATE | **Planned** closure date |
| DEV_QTR | VARCHAR | Quarter of the start date: Q1, Q2, Q3 or Q4 |
| STATUS | VARCHAR | DONE (finished), WIP (running on schedule), DELAYED (still open and past its planned date) or CANCELLED |
| ACTUAL_CLOSURE_DATE | DATE | Date the project actually closed. Empty for open and cancelled projects |
| CLIENT_NAME | VARCHAR | Client of the project |
| BUDGET | INT | Planned budget in USD |
| ACTUAL_COST | INT | Cost incurred so far, or in total for finished projects, in USD |
| REVENUE | INT | Revenue in USD. For open projects, the amount billed so far |
| CLIENT_SATISFACTION | DECIMAL | Client satisfaction, 1 to 5. Only for finished projects |
| PRIORITY | VARCHAR | High, Medium or Low |
| PROJECT_MANAGER_ID | VARCHAR | EMP_ID of the project manager |

🧩 3. data_science_team

Description: Contains the employees who work in data scientist roles. It is a subset of the employee table (the President, senior managers and managers are not included).

| Column Name | Data Type | Description |
|---|---|---|
| EMP_ID | VARCHAR | Unique identifier for each data science employee (primary key) |
| FIRST_NAME | VARCHAR | Employee's first name |
| LAST_NAME | VARCHAR | Employee's last name |
| GENDER | VARCHAR | M or F |
| ROLE | VARCHAR | LEAD, SENIOR, ASSOCIATE or JUNIOR DATA SCIENTIST |
| DEPT | VARCHAR | Department name |
| EXP | INT | Total years of experience |
| COUNTRY | VARCHAR | Current country |
| CONTINENT | VARCHAR | Continent of the country |
| PRIMARY_SKILL | VARCHAR | Python, SQL, Machine Learning, Deep Learning, NLP, Computer Vision, Time Series, Statistics, Cloud (AWS/Azure) or BI & Visualization |

🧩 4. project_assignment

Description: Links employees to projects. One employee can work on several projects, and one project has many employees. Used for utilization, bench and staffing analysis. Employees with no assignment running on 26 Nov 2026 count as being on the bench.

| Column Name | Data Type | Description |
|---|---|---|
| ASSIGNMENT_ID | VARCHAR | Unique identifier for each assignment (primary key), e.g. A0001 |
| EMP_ID | VARCHAR | Employee on the assignment |
| PROJECT_ID | VARCHAR | Project of the assignment |
| ALLOCATION_PCT | INT | Share of the employee's time on the project (20 to 100) |
| HOURS_LOGGED | INT | Hours logged on the assignment up to 26 Nov 2026 |
| START_DATE | DATE | Date the assignment started |
| END_DATE | DATE | Date the assignment ended, or is planned to end |

🧩 5. performance_history

Description: Contains each employee's yearly rating from 2022 to 2025. Used for rating trends, manager calibration and training impact.

| Column Name | Data Type | Description |
|---|---|---|
| REVIEW_ID | VARCHAR | Unique identifier for each review (primary key), e.g. R0001 |
| EMP_ID | VARCHAR | Employee who was reviewed |
| REVIEW_YEAR | INT | Year of the review (2022 to 2025) |
| RATING | INT | Rating for that year, 1 to 5 |
| REVIEWER_ID | VARCHAR | EMP_ID of the reviewing manager. Empty for the President |

🧩 6. training

Description: Contains training courses completed by employees. Used for training hours and training impact analysis.

| Column Name | Data Type | Description |
|---|---|---|
| TRAINING_ID | VARCHAR | Unique identifier for each training record (primary key), e.g. T0001 |
| EMP_ID | VARCHAR | Employee who completed the course |
| COURSE | VARCHAR | Advanced SQL, Machine Learning with Python, Power BI Dashboards, Deep Learning Fundamentals, Cloud Data Engineering (AWS), Leadership Essentials, NLP in Practice, Data Storytelling or Statistics for Data Science |
| HOURS | INT | Course duration in hours |
| COMPLETION_DATE | DATE | Date the course was completed |
| ASSESSMENT_SCORE | INT | Assessment score out of 100 |

🧮 Derived fields (Power BI and SQL)

These are calculated, not stored in the source tables.

| Field | Definition |
|---|---|
| Compa Ratio | Salary divided by the average salary of active employees with the same role and country. 1.00 means paid like peers |
| Rating Band | Poor (1 to 2), Average (3), Excellent (4 to 5) |
| Experience Band | 0-2, 3-5, 6-10 and 10+ years |
| Flight Risk Score | For active employees rated 4 or 5: points for pay below peers, no recent promotion, high overtime and low engagement (maximum 7) |
| Current allocation | Sum of ALLOCATION_PCT on assignments still running on the as-of date. Above 100 means overloaded, 0 means bench |
| Potential score (9-box) | One point each for an improved rating, 40 or more training hours and 2 or more certifications |

These are designed measures for analysis and are not real HR assessments.
