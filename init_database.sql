/*
=============================================================
Create Database and Tables
=============================================================
Script Purpose:
    This script creates a new database named 'hr_performance' after checking 
    if it already exists. If the database exists, it is dropped and recreated. 
-- =========================================================
-- STEP 1: create a fresh database and use it
DROP DATABASE IF EXISTS hr_performance;
CREATE DATABASE hr_performance;
USE hr_performance;


-- STEP 2: create the tables

-- 2.1 Projects
CREATE TABLE project (
    PROJECT_ID           VARCHAR(10) PRIMARY KEY,
    PROJECT_NAME         VARCHAR(100),
    DOMAIN               VARCHAR(30),
    START_DATE           DATE,
    CLOSURE_DATE         DATE,           -- planned closure date
    DEV_QTR              VARCHAR(5),
    STATUS               VARCHAR(15),    -- DONE, WIP, DELAYED, CANCELLED
    ACTUAL_CLOSURE_DATE  DATE,           -- empty if project is still open
    CLIENT_NAME          VARCHAR(60),
    BUDGET               INT,
    ACTUAL_COST          INT,
    REVENUE              INT,
    CLIENT_SATISFACTION  DECIMAL(2,1),   -- 1 to 5
    PRIORITY             VARCHAR(10),
    PROJECT_MANAGER_ID   VARCHAR(10)
);

-- 2.2 Employees
CREATE TABLE employee (
    EMP_ID               VARCHAR(10) PRIMARY KEY,
    PROJECT_ID           VARCHAR(10),    -- main project, empty = bench
    FIRST_NAME           VARCHAR(40),
    LAST_NAME            VARCHAR(40),
    GENDER               VARCHAR(1),
    ROLE                 VARCHAR(40),
    DEPT                 VARCHAR(20),
    EXP                  INT,            -- years of experience
    COUNTRY              VARCHAR(30),
    CONTINENT            VARCHAR(20),
    SALARY               INT,            -- annual, USD
    EMP_RATING           INT,            -- latest rating, 1 to 5
    MANAGER_ID           VARCHAR(10),
    JOIN_DATE            DATE,
    EMP_STATUS           VARCHAR(12),    -- Active, Resigned, Terminated
    EXIT_DATE            DATE,
    EXIT_REASON          VARCHAR(30),
    PREV_RATING          INT,
    LAST_PROMOTION_DATE  DATE,
    PROMOTION_COUNT      INT,
    LAST_HIKE_PCT        DECIMAL(4,1),
    BONUS                INT,
    LEAVES_TAKEN         INT,
    OVERTIME_HOURS       INT,            -- average per month
    TRAINING_HOURS       INT,
    ENGAGEMENT_SCORE     INT,            -- 0 to 10
    WORK_MODE            VARCHAR(10),
    EDUCATION_LEVEL      VARCHAR(15),
    HIRE_SOURCE          VARCHAR(20),
    CERTIFICATIONS_COUNT INT
);

-- 2.3 Data science team
CREATE TABLE data_science_team (
    EMP_ID        VARCHAR(10) PRIMARY KEY,
    FIRST_NAME    VARCHAR(40),
    LAST_NAME     VARCHAR(40),
    GENDER        VARCHAR(1),
    ROLE          VARCHAR(40),
    DEPT          VARCHAR(20),
    EXP           INT,
    COUNTRY       VARCHAR(30),
    CONTINENT     VARCHAR(20),
    PRIMARY_SKILL VARCHAR(30)
);

-- 2.4 Which employee worked on which project
CREATE TABLE project_assignment (
    ASSIGNMENT_ID  VARCHAR(10) PRIMARY KEY,
    EMP_ID         VARCHAR(10),
    PROJECT_ID     VARCHAR(10),
    ALLOCATION_PCT INT,
    HOURS_LOGGED   INT,
    START_DATE     DATE,
    END_DATE       DATE
);

-- 2.5 Yearly ratings
CREATE TABLE performance_history (
    REVIEW_ID   VARCHAR(10) PRIMARY KEY,
    EMP_ID      VARCHAR(10),
    REVIEW_YEAR INT,
    RATING      INT,
    REVIEWER_ID VARCHAR(10)
);

-- 2.6 Training courses
CREATE TABLE training (
    TRAINING_ID      VARCHAR(10) PRIMARY KEY,
    EMP_ID           VARCHAR(10),
    COURSE           VARCHAR(60),
    HOURS            INT,
    COMPLETION_DATE  DATE,
    ASSESSMENT_SCORE INT
);


-- STEP 3: check that all 6 tables exist
SHOW TABLES;

