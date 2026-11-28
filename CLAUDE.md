# Retail Banking Analytics — Project Instructions

## Project Overview
PostgreSQL 18 retail banking analytics environment (10,000 customer records) supporting churn diagnostics, cross-sell segmentation, and automated natural-language SQL reporting for Product and Marketing stakeholders.

## Database Objects
- `customers` (raw ingested table; contains PII column `surname` — DO NOT query directly for reporting)
- `vw_customer_features` (primary analytical view; PII-free, engineered segments and ratios)
- `vw_segment_churn_summary` (pre-aggregated KPI view by geography, retention segment, product count, and activity status)

## Hard Rules
1. **Default to Analytical Views:** Query `vw_customer_features` or `vw_segment_churn_summary` instead of raw `customers` unless running a raw ingestion audit.
2. **Read-Only Execution:** Never generate `INSERT`, `UPDATE`, `DELETE`, `DROP`, or `ALTER` statements during analysis.
3. **Zero PII Exposure:** Never output `surname` or raw `customerid` lists in executive summaries; aggregate at segment or cohort level.
4. **Verify Before Reporting:** Every percentage or metric cited in a summary must come directly from an executed SQL result—never estimate or interpolate numbers.
5. **Bilingual Output Support:** When asked a business question in Georgian or English, respond in the same language while keeping SQL code and column names in English.

## Standard Commands
- Load raw data: `python src/ingestion.py`
- Rebuild SQL views: `docker compose exec -T postgres psql -U <your_user> -d <your_db> < sql/01_feature_engineering.sql`