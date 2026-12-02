🧩 Naming Conventions

To keep the database and the dashboard consistent and easy to read, this project follows the naming rules below. Tables and other database objects use lowercase snake_case (words separated by underscores), and column names use UPPER_SNAKE_CASE, the same style as the source data.

📂 Database

- The project uses one MySQL database named `hr_performance`.
- Every script starts with `USE hr_performance;` so objects always land in the right place.

🧱 Base Tables

- Named after the business entity in lowercase snake_case, e.g. `employee`, `project`, `data_science_team`, `project_assignment`, `performance_history`, `training`.
- Names describe the content. Bridge tables that link two entities combine the names, e.g. `project_assignment`.

🏷️ Columns

- UPPER_SNAKE_CASE, e.g. `EMP_RATING`, `JOIN_DATE`.
- Primary keys end in `_ID`, e.g. `EMP_ID`, `PROJECT_ID`, `ASSIGNMENT_ID`.
- Foreign keys keep the name of the key they point to, e.g. `EMP_ID` in `training`. When a column points to `employee.EMP_ID` but plays another role, the role comes first: `MANAGER_ID`, `REVIEWER_ID`, `PROJECT_MANAGER_ID`.
- Dates end in `_DATE` (`JOIN_DATE`, `EXIT_DATE`). Percentages end in `_PCT` (`ALLOCATION_PCT`, `LAST_HIKE_PCT`). Counts end in `_COUNT` (`PROMOTION_COUNT`).
- Text codes use fixed values, e.g. `STATUS` is one of DONE, WIP, DELAYED or CANCELLED.

👁️ Views

- Named using the format `v_entity_purpose`.
- Examples: `v_attrition`, `v_manager_scorecard`, `v_project_health`.
- The helper view `active_pay`, used by the compensation and attrition scripts, is the one view without the prefix.

⚙️ Stored Procedures

- Named using the format `sp_entity_action`.
- Examples: `sp_team_report`, `sp_department_summary`.

⚡ Triggers

- Named using the format `trg_purpose`.
- Examples: `trg_rating_check`, `trg_rating_log`.

🔎 Indexes

- Named using the format `idx_table_column`.
- Examples: `idx_emp_dept`, `idx_asg_emp`.

📜 SQL Scripts

- Numbered in the order they should be run, with a short topic: `NN_topic.sql`.
- Examples: `01_workforce_performance.sql`, `02_compensation.sql`, `03_attrition.sql`.
- Each script begins with a comment block saying what it covers and how to run it.

📊 Power BI

- Tables keep the names of the database tables.
- Calculated columns and measures use Title Case with spaces, e.g. `Rating Band`, `Compa Ratio`, `Attrition %`, `Active Headcount`.
- Measures are kept in one place and carry a clear unit: `%` for rates, `$` for money.
- Report pages are named after their topic: Executive Overview, Performance, Compensation, Attrition and Risk, Projects and Resourcing.

These conventions keep names predictable, which makes queries easier to read and the project easier to extend.
