---
name: data-quality-audit
description: Run a structured data quality and schema validation audit on the retail banking PostgreSQL tables before building dashboards or executive reports. Use whenever new customer data is ingested or before running downstream churn analyses.
---

# Banking Data Quality Audit Workflow

Execute these steps in exact order against the PostgreSQL database and output a concise pass/fail audit table:

1. **Row Count & Primary Key Integrity:**
   - Verify `COUNT(*)` equals `COUNT(DISTINCT customerid)` in `customers`. Flag any duplicate customer records immediately.
2. **Null & Domain Range Checks:**
   - Check null counts across all columns in `vw_customer_features`.
   - Verify `age` is between 18 and 100, `creditscore` is between 300 and 850, `balance >= 0`, and `is_churned` contains only `0` or `1`.
3. **Segment Reconciliation:**
   - Confirm `SUM(total_customers)` in `vw_segment_churn_summary` matches `COUNT(*)` in `vw_customer_features`.
   - Cross-check segment definitions against `references/banking_kpi_definitions.md`.
4. **Report Format:**
   - Output a Markdown summary table listing `Check Name`, `Observed Value`, `Expected Rule`, and `Status (PASS/FAIL)`.