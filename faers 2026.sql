-- ============================================================
-- FAERS 2026 Q1 - Signal Detection SQL Queries
-- Author: AMIT RAJGOLKAR | M.Pharm
-- Database: SQLite / MySQL / PostgreSQL compatible

-- ============================================================

-- STEP 1: Create Tables
-- -------------------------------------------------------
DROP TABLE IF EXISTS FAERS_TABLE;

CREATE TABLE FAERS_TABLE (
primaryid  BIGINT,
case_id	INT,
age	NUMERIC,
age_group	VARCHAR (50),
sex	VARCHAR (50),
country	VARCHAR (50),
drug_name	VARCHAR (50),
route	VARCHAR (50),
adverse_reaction VARCHAR (100),
outcome VARCHAR (50)
);

DROP TABLE IF EXISTS TOP_DRUGS;

CREATE TABLE IF NOT EXISTS TOP_DRUGS (
drug_name VARCHAR(50),
total_reports	NUMERIC,
death_count	NUMERIC,
hospitalized	NUMERIC,
life_threatening NUMERIC
);

DROP TABLE IF EXISTS TOP_REACTION;
CREATE TABLE IF NOT EXISTS TOP_REACTION (
    adverse_reaction VARCHAR (50),
	count_PATIENT NUMERIC
);

DROP TABLE IF EXISTS OUTCOME_REACTION;
DROP TABLE IF EXISTS OUTCOME_SUMMARY;
CREATE TABLE IF NOT EXISTS OUTCOME_SUMMARY (
   outcome      VARCHAR(50),
   count_patient NUMERIC
);

DROP TABLE IF EXISTS SIGNAL_DETECTION;
CREATE TABLE SIGNAL_DETECTION (
drug_name	 VARCHAR(50),
adverse_reaction	VARCHAR (100),
report_count	NUMERIC,
death_count NUMERIC
);

-- ────────────────────────────────────────────────────────────────
-- SECTION B : SQL BASICS
-- ────────────────────────────────────────────────────────────────

-- B1: SELECT — show all data
SELECT * FROM FAERS_TABLE;

-- B2: SELECT specific columns only
SELECT primaryid, drug_name, adverse_reaction, outcome
FROM FAERS_TABLE;

-- B3: LIMIT — first N rows
SELECT primaryid, drug_name, adverse_reaction, outcome
FROM FAERS_TABLE
LIMIT 10;

-- B4: WHERE — filter rows
SELECT primaryid, drug_name, adverse_reaction, outcome
FROM FAERS_TABLE
WHERE outcome = 'Death';

-- B5: WHERE with AND / OR
SELECT primaryid, drug_name, sex, outcome
FROM FAERS_TABLE
WHERE outcome = 'Death' AND sex = 'Female';

SELECT primaryid, drug_name, outcome
FROM FAERS_TABLE
WHERE outcome = 'Death' OR outcome = 'Life Threatening';

-- B6: WHERE with IN
SELECT primaryid, drug_name, outcome
FROM FAERS_TABLE
WHERE outcome IN ('Death', 'Life Threatening', 'Hospitalized');

-- B7: WHERE with LIKE
SELECT primaryid, drug_name, adverse_reaction
FROM FAERS_TABLE
WHERE drug_name LIKE 'T%';

SELECT primaryid, drug_name, adverse_reaction
FROM FAERS_TABLE
WHERE adverse_reaction LIKE '%Chest pain%';

-- B8: IS NULL / IS NOT NULL
SELECT primaryid, drug_name, age
FROM FAERS_TABLE
WHERE age IS NULL;

SELECT primaryid, drug_name, adverse_reaction
FROM FAERS_TABLE
WHERE adverse_reaction IS NOT NULL
LIMIT 10;

-- B9: ORDER BY
SELECT drug_name, total_reports, death_count
FROM TOP_DRUGS
ORDER BY total_reports DESC;

SELECT drug_name, total_reports
FROM TOP_DRUGS
ORDER BY drug_name ASC;

-- B10: COUNT
SELECT COUNT(*) AS TOTAL_ROWS
FROM FAERS_TABLE;

SELECT COUNT(DISTINCT primaryid) AS UNIQUE_PATIENTS
FROM FAERS_TABLE;

SELECT drug_name, COUNT(DISTINCT drug_name) AS UNIQUE_DRUGS
FROM FAERS_TABLE
GROUP BY drug_name;

-- B11: SUM, AVG, MIN, MAX
SELECT
    SUM(total_reports) AS TOTAL_ALL_REPORTS,
    AVG(total_reports) AS AVG_REPORTS_PER_DRUG,
    MIN(total_reports) AS LOWEST_REPORTS,
    MAX(total_reports) AS HIGHEST_REPORTS,
    SUM(death_count) AS TOTAL_DEATHS
FROM TOP_DRUGS;

-- B12: GROUP BY
SELECT outcome, COUNT(*) AS COUNT_PATIENTS
FROM FAERS_TABLE
GROUP BY outcome
ORDER BY COUNT_PATIENTS DESC;

SELECT sex, COUNT(*) AS COUNT_PATIENTS
FROM FAERS_TABLE
GROUP BY sex
ORDER BY COUNT_PATIENTS DESC;

SELECT drug_name,
COUNT(*) AS REPORT_COUNT,
COUNT(DISTINCT primaryid) AS UNIQUE_PATIENTS
FROM FAERS_TABLE
GROUP BY drug_name
ORDER BY REPORT_COUNT DESC
LIMIT 10;

-- B13: HAVING (filters groups, not rows)
SELECT drug_name, COUNT(*) AS REPORT_COUNT
FROM FAERS_TABLE
GROUP BY drug_name
HAVING COUNT(*) >= 100
ORDER BY REPORT_COUNT DESC;

SELECT drug_name, COUNT(*) AS REPORT_COUNT
FROM FAERS_TABLE
WHERE sex = 'Female'
GROUP BY drug_name
HAVING COUNT(*) >= 50
ORDER BY REPORT_COUNT DESC;

-- B14: AS — aliases
SELECT
drug_name AS DRUG,
total_reports AS TOTAL,
death_count AS DEATHS,
ROUND(death_count * 100.0 / NULLIF(total_reports, 0), 2) AS MORTALITY_PCT
FROM TOP_DRUGS
ORDER BY MORTALITY_PCT DESC;

-- B15: DISTINCT
SELECT DISTINCT sex FROM FAERS_TABLE;
SELECT DISTINCT outcome FROM FAERS_TABLE;
SELECT DISTINCT country FROM FAERS_TABLE ORDER BY country;
SELECT COUNT(DISTINCT primaryid) AS TOTAL_REPORTS FROM FAERS_TABLE;

-- CASE WHEN — if/else logic
SELECT
primaryid, 
drug_name, 
outcome,
CASE outcome
WHEN 'Death'    THEN 'FATAL'
WHEN 'Life Threatening'THEN 'SEVERE'
WHEN 'Hospitalized' THEN 'MODERATE'
WHEN 'Disability' THEN 'MODERATE'
ELSE 'MILD' END AS SEVERITY_LABEL
FROM FAERS_TABLE
ORDER BY SEVERITY_LABEL DESC
LIMIT 20;

SELECT
primaryid, age,
CASE
WHEN age IS NULL THEN 'Unknown'
WHEN age <= 1 THEN 'Neonate'
WHEN age <= 11 THEN 'Child'
WHEN age <= 17 THEN 'Teen'
WHEN age <= 64 THEN 'Adult' ELSE 'Elderly'
END AS AGE_GROUP_CALC
FROM FAERS_TABLE
LIMIT 20;

-- ============================================================
-- SECTION A : DEMOGRAPHICS
-- ============================================================

-- A1: Gender distribution
SELECT CASE UPPER(sex)
WHEN 'FEMALE' THEN 'FEMALE'
WHEN 'MALE' THEN 'MALE'
ELSE 'UNKNOWN' END AS GENDER_GROUP,
COUNT(*) AS TOTAL_REPORTS,
ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS PCT
FROM FAERS_TABLE
GROUP BY sex
 ORDER BY TOTAL_REPORTS DESC;

-- OR (equivalent, simpler form)
SELECT UPPER(sex) AS GENDER,
COUNT(*) AS TOTAL_REPORTS,
ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS PCT
FROM FAERS_TABLE
GROUP BY sex
ORDER BY TOTAL_REPORTS DESC;

-- A2: Age group from raw age column
SELECT CASE
WHEN age IS NULL THEN 'UNKNOWN'
WHEN age <= 1 THEN 'UNKNOWN'
WHEN age BETWEEN 2 AND 8  THEN 'CHILD (2 TO 8 YEARS)'
WHEN age BETWEEN 9 AND 18 THEN 'TEENAGE (9 TO 18 YEARS)'
WHEN age BETWEEN 19 AND 65 THEN 'ADULT (19 TO 65 YEARS)'
WHEN age >= 66 THEN 'ELDERS' ELSE 'UNKNOWN' END AS AGE_GROUP_CALC,
COUNT(*) AS TOTAL_REPORTS,
ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS PERCENTAGE
FROM FAERS_TABLE
GROUP BY AGE_GROUP_CALC
ORDER BY TOTAL_REPORTS DESC;

-- A3Age group distribution (from pre-populated age_group column)
SELECT
age_group,
COUNT(*) AS COUNT_PATIENTS,
ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS PERCENTAGE
FROM FAERS_TABLE
GROUP BY age_group
ORDER BY COUNT_PATIENTS DESC;

-- A4: Top countries reporting adverse events
SELECT country FROM FAERS_TABLE GROUP BY country;

SELECT country AS COUNTRY_CODE, age_group,
CASE WHEN country = 'CA' THEN 'CANADA'
WHEN country = 'US' THEN 'UNITED STATES'
WHEN country = 'BR' THEN 'BRAZIL'
WHEN country = 'AU' THEN 'AUSTRALIA'
WHEN country = 'CN' THEN 'CHINA'
WHEN country = 'EU' THEN 'EUROPE'
WHEN country = 'CO' THEN 'COLOMBIA'
WHEN country = 'JP' THEN 'JAPAN'
WHEN country = 'TU' THEN 'TURKEY' ELSE 'UNKNOWN' END AS COUNTRY_NAME,
COUNT(*) AS TOTAL_REPORTS,
ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS PCT
FROM FAERS_TABLE
GROUP BY COUNTRY_NAME, country, age_group
ORDER BY TOTAL_REPORTS DESC;

-- ============================================================
-- SECTION C : DRUG ANALYSIS
-- ============================================================

-- Top 20 drugs by total reports
SELECT
UPPER(drug_name) AS DRUG_NAME,
COUNT(DISTINCT primaryid) AS TOTAL_REPORTS,
SUM(CASE WHEN UPPER(outcome) = 'DEATH' THEN 1 ELSE 0 END) AS DEATH_COUNT,
SUM(CASE WHEN UPPER(outcome) = 'HOSPITALIZED' THEN 1 ELSE 0 END) AS HOSPITALIZED,
SUM(CASE WHEN UPPER(outcome) = 'LIFE THREATENING' THEN 1 ELSE 0 END) AS LIFE_THREATENING,
SUM(CASE WHEN UPPER(outcome) = 'DISABILITY' THEN 1 ELSE 0 END) AS DISABILITY,
SUM(CASE WHEN UPPER(outcome) = 'OTHER' THEN 1 ELSE 0 END) AS OTHER
FROM FAERS_TABLE
WHERE drug_name IS NOT NULL
GROUP BY UPPER(drug_name)
ORDER BY TOTAL_REPORTS DESC
LIMIT 20;

-- Drug reports by route of administration
SELECT UPPER(drug_name) AS DRUG_NAME,
route AS ROUTE_OF_ADMINISTRATION,
COUNT(DISTINCT primaryid) AS REPORT_COUNT,
SUM(CASE WHEN UPPER(outcome) = 'DEATH' THEN 1 ELSE 0 END) AS DEATH_COUNT,
ROUND(SUM(CASE WHEN UPPER(outcome) = 'DEATH' THEN 1 ELSE 0 END) * 100.0 / 
NULLIF(COUNT(DISTINCT primaryid), 0), 2) AS MORTALITY_RATE_PCT
FROM FAERS_TABLE
WHERE route IS NOT NULL AND UPPER(route) != 'UNKNOWN'
GROUP BY route, drug_name
ORDER BY DEATH_COUNT DESC
LIMIT 25;

-- Full outcome breakdown by route/drug
SELECT UPPER(drug_name) AS DRUG_NAME,
route AS ROUTE_OF_ADMINISTRATION,
COUNT(*) AS TOTAL_REPORTS,
SUM(CASE WHEN UPPER(outcome) = 'DEATH' THEN 1 ELSE 0 END) AS DEATH_COUNT,
ROUND(SUM(CASE WHEN UPPER(outcome) = 'DEATH' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(DISTINCT primaryid), 0), 2) AS MORTALITY_RATE_DEATH,
SUM(CASE WHEN UPPER(outcome) = 'HOSPITALIZED' THEN 1 ELSE 0 END) AS HOSPITALIZED,
ROUND(SUM(CASE WHEN UPPER(outcome) = 'HOSPITALIZED' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(DISTINCT primaryid), 0), 2) AS MORTALITY_RATE_HOSPITALIZED,
SUM(CASE WHEN UPPER(outcome) = 'LIFE THREATENING' THEN 1 ELSE 0 END) AS LIFE_THREATENING,
ROUND(SUM(CASE WHEN UPPER(outcome) = 'LIFE THREATENING' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(DISTINCT primaryid), 0), 2) AS MORTALITY_RATE_LIFE_THREATENING,
SUM(CASE WHEN UPPER(outcome) = 'DISABILITY' THEN 1 ELSE 0 END) AS DISABILITY,
ROUND(SUM(CASE WHEN UPPER(outcome) = 'DISABILITY' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(DISTINCT primaryid), 0), 2) AS MORTALITY_RATE_DISABILITY,
SUM(CASE WHEN UPPER(outcome) = 'OTHER' THEN 1 ELSE 0 END) AS OTHER,
ROUND(SUM(CASE WHEN UPPER(outcome) = 'OTHER' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(DISTINCT primaryid), 0), 2) AS MORTALITY_RATE_OTHER
FROM FAERS_TABLE
WHERE route IS NOT NULL AND UPPER(route) != 'UNKNOWN'
GROUP BY route, drug_name
ORDER BY TOTAL_REPORTS DESC
LIMIT 15;

-- Drug safety profile - all outcomes by drug
SELECT UPPER(drug_name) AS DRUG_NAME,
COUNT(DISTINCT primaryid) AS TOTAL_REPORTS,
SUM(CASE WHEN UPPER(outcome) = 'DEATH' THEN 1 ELSE 0 END) AS DEATH_COUNT,
SUM(CASE WHEN UPPER(outcome) = 'HOSPITALIZED' THEN 1 ELSE 0 END) AS HOSPITALIZED_COUNT,
SUM(CASE WHEN UPPER(outcome) = 'DISABILITY' THEN 1 ELSE 0 END) AS DISABILITY_COUNT,
SUM(CASE WHEN UPPER(outcome) = 'LIFE THREATENING' THEN 1 ELSE 0 END) AS LIFE_THREATENING_COUNT,
SUM(CASE WHEN UPPER(outcome) = 'OTHER' THEN 1 ELSE 0 END) AS OTHER_COUNT,
ROUND(SUM(CASE WHEN UPPER(outcome) = 'DEATH' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(DISTINCT primaryid), 0), 2) AS MORTALITY_DEATH_PCT
FROM FAERS_TABLE
WHERE drug_name IS NOT NULL
GROUP BY drug_name
ORDER BY MORTALITY_DEATH_PCT DESC;

-- Top drugs from pre-summarized TOP_DRUGS table
SELECT * FROM TOP_DRUGS;

SELECT
UPPER(drug_name) AS DRUG_NAME,
total_reports,
death_count,
ROUND(death_count * 100.0 / NULLIF(total_reports, 0), 2) AS MORTALITY_RATE_PCT,
hospitalized,
ROUND(hospitalized * 100.0 / NULLIF(total_reports, 0), 2) AS HOSPITALIZED_RATE_PCT,
life_threatening,
ROUND(life_threatening * 100.0 / NULLIF(total_reports, 0), 2) AS LIFE_THREATENING_RATE_PCT
FROM TOP_DRUGS
ORDER BY total_reports DESC
LIMIT 20;

-- Drugs with highest mortality rate (min 50 reports recommended)
SELECT
UPPER(drug_name) AS DRUG_NAME,
COUNT(DISTINCT primaryid) AS TOTAL_REPORTS,
SUM(CASE WHEN UPPER(outcome) = 'DEATH' THEN 1 ELSE 0 END) AS DEATH_COUNT,
ROUND(SUM(CASE WHEN UPPER(outcome) = 'DEATH' THEN 1 ELSE 0 END) * 100.0 / 
NULLIF(COUNT(DISTINCT primaryid), 0), 2) AS MORTALITY_RATE_PCT
FROM FAERS_TABLE
WHERE drug_name IS NOT NULL
GROUP BY UPPER(drug_name)
ORDER BY MORTALITY_RATE_PCT DESC
LIMIT 20;

-- ============================================================
-- SECTION D : ADVERSE REACTION ANALYSIS
-- ============================================================

-- Top 20 adverse reactions
SELECT
drug_name, adverse_reaction, COUNT(*) AS REPORT_COUNT
FROM FAERS_TABLE
WHERE adverse_reaction IS NOT NULL
GROUP BY adverse_reaction, drug_name
ORDER BY REPORT_COUNT DESC
LIMIT 20;

-- Top reactions from pre-summarized TOP_REACTION table
SELECT
adverse_reaction, count_patient AS TOTAL_COUNT
FROM TOP_REACTION
ORDER BY count_patient DESC;

-- Adverse reactions by gender
SELECT adverse_reaction,
SUM(CASE WHEN UPPER(sex) = 'MALE' THEN 1 ELSE 0 END) AS MALE_COUNT,
SUM(CASE WHEN UPPER(sex) = 'FEMALE' THEN 1 ELSE 0 END) AS FEMALE_COUNT,
SUM(CASE WHEN UPPER(sex) = 'UNKNOWN' THEN 1 ELSE 0 END) AS UNKNOWN_COUNT,
COUNT(*) AS TOTAL
FROM FAERS_TABLE
GROUP BY adverse_reaction
ORDER BY TOTAL DESC;

-- Reactions in elderly patients (65+)
SELECT drug_name, adverse_reaction, 
COUNT(*) AS ELDERLY_REPORTS
FROM FAERS_TABLE
WHERE age >= 65 AND adverse_reaction IS NOT NULL
GROUP BY adverse_reaction, drug_name
ORDER BY ELDERLY_REPORTS DESC
LIMIT 15;

-- Reactions by outcome severity
SELECT adverse_reaction,
SUM(CASE WHEN UPPER(outcome) = 'DEATH' THEN 1 ELSE 0 END) AS DEATHS,
SUM(CASE WHEN UPPER(outcome) = 'HOSPITALIZED' THEN 1 ELSE 0 END) AS HOSPITALIZED,
SUM(CASE WHEN UPPER(outcome) = 'LIFE THREATENING' THEN 1 ELSE 0 END) AS LIFE_THREATENING,
COUNT(*) AS TOTAL_REPORTS
FROM FAERS_TABLE
WHERE adverse_reaction IS NOT NULL
GROUP BY adverse_reaction
HAVING COUNT(*) >= 20
ORDER BY DEATHS DESC
LIMIT 20;

-- ============================================================
-- SECTION E : OUTCOME ANALYSIS
-- ============================================================

-- Outcome distribution from FAERS_TABLE
SELECT
outcome,
COUNT(*) AS COUNT_PATIENTS,
ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS PERCENTAGE
FROM FAERS_TABLE
WHERE outcome IS NOT NULL
GROUP BY outcome
ORDER BY COUNT_PATIENTS DESC;

-- Outcome distribution from pre-summarized OUTCOME_SUMMARY table
SELECT
outcome,
count_patient,
ROUND(count_patient * 100.0 / SUM(count_patient) OVER (), 2) AS PERCENTAGE
FROM OUTCOME_SUMMARY
ORDER BY count_patient DESC;

-- Drugs with highest death count
SELECT
UPPER(drug_name) AS DRUG_NAME,
COUNT(DISTINCT primaryid) AS DEATH_CASES
FROM FAERS_TABLE
WHERE UPPER(outcome) = 'DEATH' AND drug_name IS NOT NULL
GROUP BY UPPER(drug_name)
ORDER BY DEATH_CASES DESC
LIMIT 20;

-- Outcome by country
SELECT
country,
SUM(CASE WHEN UPPER(outcome) = 'DEATH' THEN 1 ELSE 0 END) AS DEATHS,
SUM(CASE WHEN UPPER(outcome) = 'HOSPITALIZED' THEN 1 ELSE 0 END) AS HOSPITALIZED,
SUM(CASE WHEN UPPER(outcome) = 'LIFE THREATENING' THEN 1 ELSE 0 END) AS LIFE_THREATENING,
COUNT(*) AS TOTAL_REPORTS
FROM FAERS_TABLE
WHERE country IS NOT NULL
GROUP BY country
ORDER BY TOTAL_REPORTS DESC
LIMIT 15;

-- ============================================================
-- SECTION F : SIGNAL DETECTION — CORE PV SKILL
-- ============================================================

-- Drug-Reaction signal pairs
SELECT
UPPER(drug_name) AS DRUG_NAME,
adverse_reaction,
COUNT(DISTINCT primaryid) AS REPORT_COUNT,
SUM(CASE WHEN UPPER(outcome) = 'DEATH' THEN 1 ELSE 0 END) AS DEATH_COUNT,
SUM(CASE WHEN UPPER(outcome) = 'HOSPITALIZED' THEN 1 ELSE 0 END) AS HOSPITALIZED_COUNT,
ROUND(COUNT(DISTINCT primaryid) * 1000.0 / (SELECT COUNT(*) FROM FAERS_TABLE), 2) AS REPORTING_RATE_PER_1000
FROM FAERS_TABLE
WHERE drug_name IS NOT NULL AND adverse_reaction IS NOT NULL
GROUP BY UPPER(drug_name), adverse_reaction
HAVING COUNT(DISTINCT primaryid) >= 5
ORDER BY REPORTING_RATE_PER_1000 DESC
LIMIT 50;

-- Signal table from pre-summarized SIGNAL_DETECTION sheet
SELECT
drug_name, 
adverse_reaction, 
report_count, 
death_count,
ROUND(death_count * 100.0 / NULLIF(report_count, 0), 2) AS DEATH_PCT
FROM SIGNAL_DETECTION
ORDER BY DEATH_PCT DESC;

-- Reporting Odds Ratio (ROR) — Disproportionality Analysis
WITH DRUG_REAC AS (
SELECT
UPPER(drug_name) AS DRUG_NAME,
adverse_reaction AS REACTION,
COUNT(DISTINCT primaryid) AS A
FROM FAERS_TABLE
WHERE drug_name IS NOT NULL AND adverse_reaction IS NOT NULL
GROUP BY UPPER(drug_name), adverse_reaction
),
DRUG_TOTAL AS (
SELECT UPPER(drug_name) AS DRUG_NAME,
COUNT(DISTINCT primaryid) AS DRUG_REPORTS
FROM FAERS_TABLE WHERE drug_name IS NOT NULL
GROUP BY UPPER(drug_name)
),
REAC_TOTAL AS (
SELECT adverse_reaction AS REACTION,
COUNT(DISTINCT primaryid) AS REAC_REPORTS
FROM FAERS_TABLE
WHERE adverse_reaction IS NOT NULL
GROUP BY adverse_reaction
),
TOTAL AS (SELECT COUNT(DISTINCT primaryid) AS N FROM FAERS_TABLE)
SELECT
DR.DRUG_NAME,
DR.REACTION AS ADVERSE_REACTION,
DR.A AS DRUG_REACTION_COUNT,
DT.DRUG_REPORTS,
RT.REAC_REPORTS,
T.N AS TOTAL_REPORTS,
ROUND((DR.A * 1.0 * (T.N - RT.REAC_REPORTS)) / NULLIF(((DT.DRUG_REPORTS - DR.A) * RT.REAC_REPORTS), 0), 2) AS REPORTING_ODDS_RATIO
FROM DRUG_REAC DR
JOIN DRUG_TOTAL DT ON DR.DRUG_NAME = DT.DRUG_NAME
JOIN REAC_TOTAL RT ON DR.REACTION = RT.REACTION
CROSS JOIN TOTAL T
WHERE DR.A >= 3
ORDER BY REPORTING_ODDS_RATIO DESC
LIMIT 30;

-- High severity signals (death + high report count)
SELECT
UPPER(drug_name) AS DRUG_NAME,
adverse_reaction,
COUNT(DISTINCT primaryid) AS REPORT_COUNT,
SUM(CASE WHEN UPPER(outcome) = 'DEATH' THEN 1 ELSE 0 END) AS DEATH_COUNT,
ROUND(SUM(CASE WHEN UPPER(outcome) = 'DEATH' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(DISTINCT primaryid), 0), 2) AS DEATH_RATE_PCT
FROM FAERS_TABLE
WHERE drug_name IS NOT NULL AND adverse_reaction IS NOT NULL
GROUP BY UPPER(drug_name), adverse_reaction
HAVING COUNT(DISTINCT primaryid) >= 1 AND SUM(CASE WHEN UPPER(outcome) = 'DEATH' THEN 1 ELSE 0 END) >= 1
ORDER BY DEATH_COUNT DESC
LIMIT 20;

-- ============================================================
-- SECTION G : DASHBOARD KPI QUERIES (For Power BI)
-- ============================================================

-- All KPIs in one query — use for Power BI card visuals
SELECT
COUNT(DISTINCT primaryid) AS TOTAL_REPORTS,
SUM(CASE WHEN UPPER(outcome) = 'DEATH' THEN 1 ELSE 0 END) AS TOTAL_DEATHS,
SUM(CASE WHEN UPPER(outcome) = 'HOSPITALIZED' THEN 1 ELSE 0 END) AS TOTAL_HOSPITALIZED,
SUM(CASE WHEN UPPER(outcome) = 'LIFE THREATENING' THEN 1 ELSE 0 END) AS LIFE_THREATENING,
SUM(CASE WHEN UPPER(outcome) = 'DISABILITY' THEN 1 ELSE 0 END) AS DISABILITY_COUNT,
COUNT(DISTINCT UPPER(drug_name)) AS UNIQUE_DRUGS,
COUNT(DISTINCT adverse_reaction) AS UNIQUE_REACTIONS,
ROUND(SUM(CASE WHEN UPPER(outcome) = 'DEATH' THEN 1 ELSE 0 END) * 100.0 / 
NULLIF(COUNT(DISTINCT primaryid), 0), 2) AS MORTALITY_RATE_PCT
FROM FAERS_TABLE;

-- Gender split for pie chart
SELECT
sex AS GENDER,
COUNT(*) AS COUNT,
ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS PCT
FROM FAERS_TABLE
GROUP BY sex
ORDER BY COUNT DESC;

-- Top 10 drugs for bar chart
SELECT
UPPER(drug_name) AS DRUG_NAME,
adverse_reaction,
COUNT(DISTINCT primaryid) AS TOTAL_REPORTS
FROM FAERS_TABLE
WHERE drug_name IS NOT NULL
GROUP BY adverse_reaction, UPPER(drug_name)
ORDER BY TOTAL_REPORTS DESC
LIMIT 10;

-- Top 10 reactions for bar chart
SELECT
adverse_reaction,
63

.COUNT(*) AS REPORT_COUNT
FROM FAERS_TABLE
WHERE adverse_reaction IS NOT NULL
GROUP BY adverse_reaction
ORDER BY REPORT_COUNT DESC
LIMIT 10;

-- Country map data (for filled map visual in Power BI)
SELECT
country AS COUNTRY_CODE,
COUNT(DISTINCT primaryid) AS REPORT_COUNT,
SUM(CASE WHEN UPPER(outcome) = 'DEATH' THEN 1 ELSE 0 END) AS DEATH_COUNT
FROM FAERS_TABLE
WHERE country IS NOT NULL
GROUP BY country
ORDER BY REPORT_COUNT DESC;

-- Outcome breakdown for donut chart
SELECT
outcome, COUNT(*) AS COUNT
FROM FAERS_TABLE
WHERE outcome IS NOT NULL
GROUP BY outcome
ORDER BY COUNT DESC;

-- ────────────────────────────────────────────────────────────────
-- Drugs MORE dangerous in elderly vs overall population
-- Concept: compare sub-group rate to overall rate in one query
-- ────────────────────────────────────────────────────────────────
WITH OVERALL AS (
SELECT
UPPER(drug_name) AS DRUG_NAME,
COUNT(DISTINCT primaryid) AS TOTAL_PATIENTS,
ROUND(SUM(CASE WHEN outcome = 'Death' THEN 1.0 ELSE 0 END) /
NULLIF(COUNT(DISTINCT primaryid), 0) * 100, 2) AS OVERALL_DEATH_RATE
FROM FAERS_TABLE
WHERE drug_name IS NOT NULL
GROUP BY UPPER(drug_name)
),
ELDERLY AS (
SELECT
UPPER(drug_name) AS DRUG_NAME,
COUNT(DISTINCT primaryid) AS ELDERLY_PATIENTS,
ROUND(SUM(CASE WHEN outcome = 'Death' THEN 1.0 ELSE 0 END) /
NULLIF(COUNT(DISTINCT primaryid), 0) * 100, 2) AS ELDERLY_DEATH_RATE
FROM FAERS_TABLE
WHERE drug_name IS NOT NULL AND age >= 65
GROUP BY UPPER(drug_name)
)
SELECT
O.DRUG_NAME,
O.TOTAL_PATIENTS,
E.ELDERLY_PATIENTS,
O.OVERALL_DEATH_RATE,
E.ELDERLY_DEATH_RATE,
ROUND(E.ELDERLY_DEATH_RATE - O.OVERALL_DEATH_RATE, 2) AS EXTRA_RISK_IN_ELDERLY,
CASE
WHEN E.ELDERLY_DEATH_RATE > O.OVERALL_DEATH_RATE * 2 THEN '❌2X MORE DANGEROUS IN ELDERLY'
WHEN E.ELDERLY_DEATH_RATE > O.OVERALL_DEATH_RATE THEN '💛HIGHER RISK IN ELDERLY'
ELSE '💚SIMILAR RISK IN ELDERLY' END AS ELDERLY_RISK_FLAG
FROM OVERALL O
JOIN ELDERLY E ON O.DRUG_NAME = E.DRUG_NAME
ORDER BY EXTRA_RISK_IN_ELDERLY DESC NULLS LAST;


-- ============================================================
-- Returns ONLY rows that MATCH in BOTH tables
-- Use: Find drugs that exist in BOTH FAERS_TABLE & TOP_DRUGS
-- ============================================================

--  Drug details + summary stats (INNER JOIN)
-- Shows drugs that appear in both FAERS_TABLE and TOP_DRUGS
SELECT 
F.drug_name AS DRUG_NAME,
F.route AS ROUTE,
F.sex AS GENDER,
F.age_group AS AGE_GROUP,
F.adverse_reaction AS ADVERSE_REACTION,
F.outcome  AS OUTCOME,
T.total_reports AS TOTAL_REPORTS_SUMMARY,
T.death_count AS TOTAL_DEATHS_SUMMARY,
T.hospitalized  AS TOTAL_HOSP_SUMMARY,
T.life_threatening AS LIFE_THREAT_SUMMARY
FROM FAERS_TABLE F
INNER JOIN TOP_DRUGS T 
ON UPPER(F.drug_name) = UPPER(T.drug_name)
ORDER BY T.total_reports DESC
LIMIT 20;


--  Adverse reaction details + reaction count (INNER JOIN)
-- Shows reactions that appear in both FAERS_TABLE and TOP_REACTION
SELECT 
F.primaryid AS CASE_ID,
F.drug_name AS DRUG_NAME,
F.adverse_reaction  AS ADVERSE_REACTION,
F.sex AS GENDER,
F.age_group AS AGE_GROUP,
F.outcome AS OUTCOME,
R.count_patient AS TOTAL_REACTION_COUNT
FROM FAERS_TABLE F
INNER JOIN TOP_REACTION R 
ON UPPER(F.adverse_reaction) = UPPER(R.adverse_reaction)
ORDER BY R.count_patient DESC
LIMIT 20;

--  Signal detection + patient details (INNER JOIN)
-- Drug-Reaction pair with patient info
SELECT 
F.primaryid  AS CASE_ID,
F.drug_name  AS DRUG_NAME,
F.adverse_reaction AS ADVERSE_REACTION,
F.sex AS GENDER,
F.age AS AGE,
F.age_group AS AGE_GROUP,
F.country  AS COUNTRY,
F.route    AS ROUTE,
F.outcome  AS OUTCOME,
S.report_count  AS SIGNAL_REPORT_COUNT,
S.death_count  AS SIGNAL_DEATH_COUNT
FROM FAERS_TABLE F
INNER JOIN SIGNAL_DETECTION S 
ON UPPER(F.drug_name)        = UPPER(S.drug_name)
AND UPPER(F.adverse_reaction) = UPPER(S.adverse_reaction)
ORDER BY S.report_count DESC
LIMIT 20;


-- ============================================================
-- Returns ALL rows from LEFT table + matching rows from RIGHT
-- Use: Show ALL cases even if drug not in TOP_DRUGS
-- ============================================================

--  All patient cases with drug summary (LEFT JOIN)
-- Even if drug is NOT in TOP_DRUGS, patient row still shows
SELECT 
F.primaryid  AS CASE_ID,
UPPER(F.drug_name) AS DRUG_NAME,
F.adverse_reaction  AS ADVERSE_REACTION,
F.sex  AS GENDER,
F.age_group  AS AGE_GROUP,
F.outcome  AS OUTCOME,
COALESCE(T.total_reports, 0) AS TOTAL_DRUG_REPORTS,
COALESCE(T.death_count,   0) AS DRUG_DEATH_COUNT,
CASE WHEN T.drug_name IS NULL THEN 'Not in Top 30' ELSE 'In Top 30 Drugs'END AS DRUG_RANK_STATUS
FROM FAERS_TABLE F
LEFT JOIN TOP_DRUGS T 
ON UPPER(F.drug_name) = UPPER(T.drug_name)
ORDER BY COALESCE(T.total_reports, 0) DESC
LIMIT 30;


--  All reactions with count (LEFT JOIN)
-- Shows ALL reactions, even if not in TOP_REACTION table
SELECT 
F.drug_name AS DRUG_NAME,
F.adverse_reaction AS ADVERSE_REACTION,
F.outcome  AS OUTCOME,
F.sex  AS GENDER,
COALESCE(R.count_patient, 0)AS REACTION_TOTAL_COUNT,
CASE 
WHEN R.adverse_reaction IS NULL THEN 'Rare Reaction'
WHEN R.count_patient >= 5000    THEN 'Very Common'
WHEN R.count_patient >= 1000    THEN 'Common'
ELSE 'Moderate'END AS REACTION_FREQUENCY
FROM FAERS_TABLE F
LEFT JOIN TOP_REACTION R 
ON UPPER(F.adverse_reaction) = UPPER(R.adverse_reaction)
ORDER BY COALESCE(R.count_patient, 0) DESC
LIMIT 30;


--  All reactions with count (LEFT JOIN)
-- Shows ALL reactions, even if not in TOP_REACTION table
SELECT 
F.drug_name AS DRUG_NAME,
F.adverse_reaction AS ADVERSE_REACTION,
F.outcome  AS OUTCOME,
F.sex  AS GENDER,
COALESCE(R.count_patient, 0)   AS REACTION_TOTAL_COUNT,
CASE 
WHEN R.adverse_reaction IS NULL THEN 'Rare Reaction'
WHEN R.count_patient >= 5000    THEN 'Very Common'
WHEN R.count_patient >= 1000    THEN 'Common'
ELSE 'Moderate'END AS REACTION_FREQUENCY
FROM FAERS_TABLE F
LEFT JOIN TOP_REACTION R 
ON UPPER(F.adverse_reaction) = UPPER(R.adverse_reaction)
ORDER BY COALESCE(R.count_patient, 0) DESC
LIMIT 30;



-- All cases with signal detection info (LEFT JOIN)
-- All patient rows + signal data where available
SELECT 
F.primaryid AS CASE_ID,
UPPER(F.drug_name) AS DRUG_NAME,
F.adverse_reaction   AS ADVERSE_REACTION,
F.sex  AS GENDER,
F.age AS AGE,
F.outcome AS OUTCOME,
COALESCE(S.report_count, 0) AS SIGNAL_REPORT_COUNT,
COALESCE(S.death_count,  0) AS SIGNAL_DEATH_COUNT,
CASE 
WHEN S.report_count >= 1000 THEN '❌ HIGH SIGNAL'
WHEN S.report_count >= 500  THEN '🟧 MEDIUM SIGNAL'
WHEN S.report_count >= 100  THEN '🟡 LOW SIGNAL'
WHEN S.report_count IS NULL THEN '⚪ NO SIGNAL DATA'
ELSE '🟢 MINIMAL'END AS SIGNAL_LEVEL
FROM FAERS_TABLE F
LEFT JOIN SIGNAL_DETECTION S 
ON UPPER(F.drug_name)= UPPER(S.drug_name)
AND UPPER(F.adverse_reaction) = UPPER(S.adverse_reaction)
ORDER BY COALESCE(S.report_count, 0) DESC
LIMIT 30;


-- All top drugs with patient details (RIGHT JOIN)
-- Every drug in TOP_DRUGS appears even without FAERS_TABLE match
SELECT 
COALESCE(F.primaryid::TEXT, 'No Case') AS CASE_ID,
UPPER(T.drug_name) AS DRUG_NAME,
T.total_reports AS TOTAL_REPORTS,
T.death_count AS DRUG_DEATHS,
T.hospitalized AS DRUG_HOSP,
COALESCE(F.adverse_reaction,'N/A') AS ADVERSE_REACTION,
COALESCE(F.outcome, 'N/A') AS OUTCOME,
COALESCE(F.sex, 'N/A') AS GENDER,
COALESCE(F.age_group, 'N/A')  AS AGE_GROUP
FROM FAERS_TABLE F
RIGHT JOIN TOP_DRUGS T 
ON UPPER(F.drug_name) = UPPER(T.drug_name)
ORDER BY T.total_reports DESC
LIMIT 30;


--  All drugs from both tables combined (FULL OUTER JOIN)
SELECT 
COALESCE(UPPER(F.drug_name), UPPER(T.drug_name)) AS DRUG_NAME,
COUNT(DISTINCT F.primaryid) AS FAERS_CASE_COUNT,
COALESCE(T.total_reports, 0) AS TOP_DRUG_REPORTS,
COALESCE(T.death_count,   0)AS TOP_DRUG_DEATHS,
CASE 
WHEN F.drug_name IS NULL THEN 'Only in TOP_DRUGS'
WHEN T.drug_name IS NULL THEN 'Only in FAERS_TABLE' ELSE 'In Both Tables'END AS DATA_SOURCE
FROM FAERS_TABLE F
FULL OUTER JOIN TOP_DRUGS T 
ON UPPER(F.drug_name) = UPPER(T.drug_name)
GROUP BY 
COALESCE(UPPER(F.drug_name), UPPER(T.drug_name)),
T.total_reports,
T.death_count,
F.drug_name,
T.drug_name
ORDER BY COALESCE(T.total_reports, 0) DESC
LIMIT 30;


--  Patients with same drug but different outcomes (SELF JOIN)
-- Compares cases: same drug, different patient
SELECT 
A.primaryid AS CASE_1_ID,
B.primaryid AS CASE_2_ID,
UPPER(A.drug_name) AS DRUG_NAME,
A.adverse_reaction AS REACTION_CASE_1,
B.adverse_reaction AS REACTION_CASE_2,
A.outcome AS OUTCOME_CASE_1,
B.outcome AS OUTCOME_CASE_2,
A.sex AS GENDER_CASE_1,
B.sex  AS GENDER_CASE_2,
A.age_group AS AGE_CASE_1,
B.age_group  AS AGE_CASE_2
FROM FAERS_TABLE A
INNER JOIN FAERS_TABLE B 
ON UPPER(A.drug_name) = UPPER(B.drug_name)  -- same drug
AND A.primaryid  < B.primaryid          -- avoid duplicates
AND A.outcome != B.outcome            -- different outcomes
WHERE A.outcome = 'Death'                        -- Case 1 = Death
LIMIT 20;

-- ============================================================
-- MULTI-TABLE JOIN (3 tables together) ⭐ ADVANCED
-- ============================================================

-- FAERS_TABLE + TOP_DRUGS + SIGNAL_DETECTION (3-way JOIN)
-- Full picture: patient case + drug summary + signal info
SELECT 
F.PRIMARYID  AS CASE_ID,
UPPER(F.DRUG_NAME) AS DRUG_NAME,
F.ADVERSE_REACTION AS ADVERSE_REACTION,
F.SEX AS GENDER,
F.AGE_GROUP AS AGE_GROUP,
F.COUNTRY AS COUNTRY,
F.ROUTE  AS ROUTE,
F.OUTCOME  AS OUTCOME,

-- From TOP_DRUGS
COALESCE(T.total_reports, 0) AS DRUG_TOTAL_REPORTS,
COALESCE(T.death_count,   0) AS DRUG_TOTAL_DEATHS,

-- From SIGNAL_DETECTION
COALESCE(S.report_count,  0) AS SIGNAL_PAIR_COUNT,
COALESCE(S.death_count,   0) AS SIGNAL_DEATH_COUNT,

-- Combined risk label
CASE 
WHEN UPPER(F.outcome) = 'DEATH' 
AND COALESCE(S.report_count, 0) >= 500 THEN '🔴 CRITICAL SIGNAL'
WHEN UPPER(F.outcome) = 'DEATH' THEN '🟠 DEATH CASE'
WHEN COALESCE(S.report_count, 0) >= 500 THEN '🟡 HIGH FREQUENCY'
ELSE '🟢 ROUTINE' END AS RISK_LABEL
FROM FAERS_TABLE F
LEFT JOIN TOP_DRUGS T 
ON UPPER(F.drug_name) = UPPER(T.drug_name)
LEFT JOIN SIGNAL_DETECTION S 
ON UPPER(F.drug_name)        = UPPER(S.drug_name)
AND UPPER(F.adverse_reaction) = UPPER(S.adverse_reaction)
ORDER BY COALESCE(S.report_count, 0) DESC
LIMIT 30;

-- ============================================================
--  AGGREGATED JOIN QUERIES (JOIN + GROUP BY)
-- ============================================================

--  Drug summary with signal count (JOIN + GROUP BY)
SELECT 
UPPER(F.drug_name)   AS DRUG_NAME,
COUNT(DISTINCT F.primaryid)  AS TOTAL_CASES,
COUNT(DISTINCT F.adverse_reaction)  AS UNIQUE_REACTIONS,
SUM(CASE WHEN UPPER(F.outcome)='DEATH' THEN 1 ELSE 0 END) AS DEATHS,
SUM(CASE WHEN UPPER(F.outcome)='HOSPITALIZED' THEN 1 ELSE 0 END) AS HOSPITALIZED,
SUM(CASE WHEN UPPER(F.outcome)='LIFE THREATENING' THEN 1 ELSE 0 END) AS LIFE_THREATENING,
MAX(COALESCE(T.total_reports, 0)) AS GLOBAL_TOTAL_REPORTS,
ROUND(SUM(CASE WHEN UPPER(F.outcome)='DEATH' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(DISTINCT F.primaryid), 0), 2)AS MORTALITY_RATE_PCT
FROM FAERS_TABLE F
LEFT JOIN TOP_DRUGS T 
ON UPPER(F.drug_name) = UPPER(T.drug_name)
WHERE F.drug_name IS NOT NULL
GROUP BY UPPER(F.drug_name)
HAVING COUNT(DISTINCT F.primaryid) >= 5
ORDER BY DEATHS DESC
LIMIT 20;


--  Reaction severity summary (JOIN + GROUP BY)
SELECT drug_name,
F.adverse_reaction AS ADVERSE_REACTION,
COUNT(*) AS CASE_COUNT,
COALESCE(MAX(R.count_patient) AS GLOBAL_REACTION_COUNT,
SUM(CASE WHEN UPPER(F.outcome)='DEATH' THEN 1 ELSE 0 END) AS DEATHS,
SUM(CASE WHEN UPPER(F.outcome)='HOSPITALIZED'     THEN 1 ELSE 0 END) AS HOSPITALIZED,
SUM(CASE WHEN UPPER(F.outcome)='LIFE THREATENING' THEN 1 ELSE 0 END) AS LIFE_THREATENING,
CASE 
WHEN COALESCE(MAX(R.count_patient), 0) >= 5000 THEN 'Very Common (5000+)'
WHEN COALESCE(MAX(R.count_patient), 0) >= 1000 THEN 'Common (1000-4999)'
WHEN COALESCE(MAX(R.count_patient), 0) >= 100  THEN 'Uncommon (100-999)'
ELSE 'Rare (<100)'END AS REACTION_FREQUENCY_CLASS
FROM FAERS_TABLE F
LEFT JOIN TOP_REACTION R 
ON UPPER(F.adverse_reaction) = UPPER(R.adverse_reaction)
WHERE F.adverse_reaction IS NOT NULL
GROUP BY F.adverse_reaction,drug_name
ORDER BY DEATHS DESC
LIMIT 20;



-- ────────────────────────────────────────────────────────────────
--  LAG / LEAD — Look at previous / next row value
-- Concept: LAG looks at row ABOVE. LEAD looks at row BELOW.
--          Used for comparing sequential values
-- ────────────────────────────────────────────────────────────────
SELECT
drug_name,
total_reports,
LAG(total_reports, 1) OVER (ORDER BY total_reports DESC )AS PREV_DRUG_REPORTS,
    total_reports - LAG(total_reports, 1) OVER (ORDER BY total_reports DESC)AS DIFF_FROM_PREV,
    LEAD(total_reports, 1) OVER (ORDER BY total_reports DESC)AS NEXT_DRUG_REPORTS
FROM TOP_DRUGS
ORDER BY total_reports DESC;
-- LAG(col, 1) = value from 1 row above
-- LEAD(col, 1) = value from 1 row below
-- First row LAG = NULL (no row above it)

-- ────────────────────────────────────────────────────────────────
-- ROLLING AVERAGE — AVG() OVER (ROWS BETWEEN)
-- Concept: Average of N rows — smooths out data
-- ────────────────────────────────────────────────────────────────
SELECT
adverse_reaction,
count                           AS REACTION_COUNT,
ROUND(AVG(count) OVER (ORDER BY count DESC ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 0) AS ROLLING_3_AVG,
ROUND(AVG(count) OVER (ORDER BY count DESC ROWS BETWEEN 4 PRECEDING AND CURRENT ROW), 0) AS ROLLING_5_AVG
FROM TOP_REACTION
ORDER BY count DESC;
-- ROWS BETWEEN 2 PRECEDING AND CURRENT ROW = this row + 2 above
-- Rolling avg smooths out the ranking curve

-- ────────────────────────────────────────────────────────────────
--  DEDUPLICATION with ROW_NUMBER
-- Concept: Keep only ONE row per patient (the latest case_id)
-- ────────────────────────────────────────────────────────────────
WITH DEDUPED AS (
SELECT *,
ROW_NUMBER() OVER (PARTITION BY primaryid ORDER BY case_id DESC ) AS RN
FROM FAERS_TABLE)
SELECT
primaryid,
drug_name,
adverse_reaction,
outcome,
age,
sex
FROM DEDUPED
WHERE RN = 1;                               -- keep only first row per patient
-- This removes duplicate primaryid rows
-- Each patient appears only ONCE with their latest case

-- ────────────────────────────────────────────────────────────────
--  Nth Highest value — DENSE_RANK trick
-- Concept: Find 2nd, 3rd, Nth most reported drug
--          Always use DENSE_RANK not RANK (ties handled correctly)
-- ────────────────────────────────────────────────────────────────
WITH RANKED AS (
SELECT
drug_name,
COUNT(DISTINCT primaryid)   AS REPORT_COUNT,
DENSE_RANK() OVER (ORDER BY COUNT(DISTINCT primaryid) DESC)AS DENSE_RNK
FROM FAERS_TABLE
WHERE drug_name IS NOT NULL
GROUP BY drug_name
)
-- 2nd most reported drug
SELECT drug_name, REPORT_COUNT, DENSE_RNK
FROM RANKED WHERE DENSE_RNK = 2;

-- 3rd most reported drug
-- SELECT drug_name, REPORT_COUNT, DENSE_RNK
-- FROM RANKED WHERE DENSE_RNK = 3;

-- ────────────────────────────────────────────────────────────────
--  Anti-JOIN — Find rows in A that do NOT exist in B
-- Concept: LEFT JOIN + WHERE right side IS NULL
--          Safer than NOT IN when NULLs exist!
-- ────────────────────────────────────────────────────────────────
-- Drugs in FAERS with deaths but NOT tracked in SIGNAL_DETECTION
SELECT DISTINCT
F.drug_name,
COUNT(*)  AS DEATH_COUNT
FROM FAERS_TABLE F
LEFT JOIN SIGNAL_DETECTION S
ON UPPER(F.drug_name) = UPPER(S.drug_name)
WHERE F.outcome = 'Death'
AND S.drug_name IS NULL           -- not in signal table!
GROUP BY F.drug_name
ORDER BY DEATH_COUNT DESC;
-- ⭐ These are MISSED signals — deaths not tracked in signal table!

-- ────────────────────────────────────────────────────────────────
--  Percentage contribution — SUM() OVER() pattern
-- Concept: Each row shows its % of total — no subquery needed
-- ────────────────────────────────────────────────────────────────
SELECT
outcome,
count   AS OUTCOME_COUNT,
ROUND(count * 100.0/ SUM(count) OVER (), 2)    AS PCT_OF_TOTAL,
RANK() OVER (ORDER BY count DESC) AS SEVERITY_RANK
FROM OUTCOME_SUMMARY
ORDER BY count DESC;


-- SUM(count) OVER() = grand total (751,582 in your data)
-- Each row divides its count by the grand total for %

-- ────────────────────────────────────────────────────────────────
--  Top N per group — RANK + PARTITION BY pattern
-- Concept: Most common interview question! Top drugs per country
-- ────────────────────────────────────────────────────────────────
WITH DRUG_COUNTRY AS (
SELECT
country,
drug_name,
COUNT(DISTINCT primaryid)   AS PATIENT_COUNT,
SUM(CASE WHEN outcome = 'Death'THEN 1 ELSE 0 END) AS DEATHS,
RANK() OVER ( PARTITION BY country ORDER BY COUNT(DISTINCT primaryid) DESc)AS RANK_IN_COUNTRY
FROM FAERS_TABLE
WHERE drug_name IS NOT NULL
AND country IS NOT NULL
GROUP BY country, drug_name
)
SELECT
country,
drug_name,
PATIENT_COUNT,
DEATHS,
RANK_IN_COUNTRY
FROM DRUG_COUNTRY
WHERE RANK_IN_COUNTRY <= 3          -- top 3 per country
ORDER BY country, RANK_IN_COUNTRY;



