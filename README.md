# FAERS SQL Signal Detection

SQL project on FDA's FAERS drug safety data — from basics to joins, window functions, and real pharmacovigilance signal detection queries.

A complete SQL learning + reference project built on the FDA Adverse Event Reporting System (FAERS) data model — from basic `SELECT` statements to production-grade pharmacovigilance signal detection queries.

**Author:** Amit Rajgolkar, M.Pharm
**Compatible with:** SQLite / MySQL / PostgreSQL
---

## What is this?

Most SQL tutorials teach syntax in isolation — a generic `employees` or `orders` table with no real stakes. This project ties every SQL concept to an actual drug-safety question: *Is this a real signal or noise? Which drug-reaction pair got missed? Which country has the riskiest drug profile?*

It's designed to be read top to bottom as a learning path, or used as a reference for specific patterns (window functions, joins, signal detection logic).

## Schema

Five interconnected tables mirror how pharmacovigilance data is structured in practice:

| Table | Purpose |
|---|---|
| `FAERS_TABLE` | Raw patient-level case data — drug, reaction, outcome, demographics |
| `TOP_DRUGS` | Aggregated drug-level stats — total reports, deaths, hospitalizations |
| `TOP_REACTION` | Reaction frequency benchmarks |
| `OUTCOME_SUMMARY` | Outcome distribution totals |
| `SIGNAL_DETECTION` | Drug–reaction pairs flagged for review |

## Contents

**Section B — SQL Basics**
`SELECT`, `WHERE`, `LIKE`, `IN`, `IS NULL`, `GROUP BY`, `HAVING`, `DISTINCT`, `CASE WHEN` — each applied to a real pharmacovigilance question rather than a toy example.

**Section A — Demographics**
Age and gender standardization using `CASE WHEN` to bucket messy raw data into usable categories (Neonate/Child/Teen/Adult/Elderly).

**Section C/D/E — Drug, Reaction & Outcome Analysis**
Aggregate queries surfacing top drugs, top reactions, and outcome distributions with percentage-of-total calculations.

**Section F — Signal Detection (core PV skill)**
`SUM(CASE WHEN...)` patterns to calculate mortality rate %, and multi-tier risk labeling (🔴 CRITICAL / 🟠 DEATH CASE / 🟡 HIGH FREQUENCY / 🟢 ROUTINE) based on report volume and outcome severity — the same logic underlying real-world signal detection methods like PRR/ROR.

**Section G — Dashboard KPI Queries**
Queries structured for direct use in Power BI or similar BI tools.

**Joins — every type, with a real reason to use each**
- `INNER JOIN` — cases present in both patient data and drug summary
- `LEFT JOIN` — all patients retained even when a drug is missing from the summary table
- `FULL OUTER JOIN` — reconciling drug lists across two tables
- `SELF JOIN` — comparing two patients on the same drug with different outcomes
- **Anti-join** (`LEFT JOIN` + `IS NULL`) — finding drugs with deaths that were never flagged in `SIGNAL_DETECTION`, i.e. missed safety signals
- 3-way join combining patient case + drug summary + signal data into one risk-labeled view

**Window Functions — advanced layer**
- `ROW_NUMBER()` — deduplicate patients, keep latest case only
- `LAG()` / `LEAD()` — compare each drug's report count to the one before/after it
- `DENSE_RANK()` — find the 2nd, 3rd, Nth most-reported drug
- `RANK() + PARTITION BY` — top 3 riskiest drugs per country
- `AVG() OVER (ROWS BETWEEN...)` — rolling average to smooth reaction-count rankings
- `SUM() OVER()` — percentage contribution of each outcome, with zero subqueries

## Highlight query: Missed Signal Detection

```sql
-- Drugs with deaths that are NOT tracked in SIGNAL_DETECTION
SELECT DISTINCT
    F.drug_name,
    COUNT(*) AS DEATH_COUNT
FROM FAERS_TABLE F
LEFT JOIN SIGNAL_DETECTION S
    ON UPPER(F.drug_name) = UPPER(S.drug_name)
WHERE F.outcome = 'Death'
    AND S.drug_name IS NULL
GROUP BY F.drug_name
ORDER BY DEATH_COUNT DESC;
```
This anti-join pattern finds fatal cases that never made it into the signal tracking table — a real gap-finding technique used in drug safety monitoring.

## How to use

1. Run the `CREATE TABLE` statements at the top of the file to set up the schema.
2. Load your own FAERS-style data (or sample data) into the tables.
3. Work through the sections in order, or jump to whichever pattern you need (joins, window functions, signal detection).

## Why this project

Built to bridge clinical/pharmacovigilance domain knowledge with practical SQL skills — useful for pharmacists moving into data analytics, or analysts who want to see SQL applied to a real regulatory dataset instead of a generic retail example.

## License

Feel free to use, fork, and adapt for learning purposes. Attribution appreciated.
