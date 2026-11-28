# Banking KPI & Segment Definitions

- **Churn Rate (`churn_rate_pct`):** `100.0 * SUM(is_churned) / COUNT(*)`
- **High-Value Flight Risk:** `is_active_member = FALSE` AND `balance > 100,000`
- **Dormant Single-Product:** `is_active_member = FALSE` AND `num_products = 1`
- **Over-Bundled Churn Risk:** `num_products >= 3` (historically exhibits >80% churn in this portfolio)
- **Core Retained Segment:** `is_active_member = TRUE` AND `num_products = 2`