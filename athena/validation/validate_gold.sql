-- Checks that the reporting tables match the cleaned data. All should PASS.
-- Run one statement at a time.

SELECT 'customer_360 has one row per customer' AS check_name,
       IF(g.n = s.n AND g.n = g.ids, 'PASS', 'FAIL') AS result
FROM (SELECT COUNT(*) AS n, COUNT(DISTINCT customer_id) AS ids
      FROM bankflow_gold.customer_360) g
CROSS JOIN (SELECT COUNT(*) AS n FROM bankflow_silver.cbs_customers) s;

SELECT 'customer balances equal account balances' AS check_name,
       IF(g.rwf = s.rwf AND g.usd = s.usd, 'PASS', 'FAIL') AS result
FROM (SELECT SUM(balance_rwf) AS rwf, SUM(balance_usd) AS usd
      FROM bankflow_gold.customer_360) g
CROSS JOIN (SELECT SUM(CASE WHEN currency = 'RWF' THEN current_balance ELSE 0 END) AS rwf,
                   SUM(CASE WHEN currency = 'USD' THEN current_balance ELSE 0 END) AS usd
            FROM bankflow_silver.cbs_accounts) s;

SELECT 'transaction summary covers every source row' AS check_name,
       IF(g.n = s.n, 'PASS', 'FAIL') AS result
FROM (SELECT SUM(transaction_count) AS n FROM bankflow_gold.daily_transaction_summary) g
CROSS JOIN (
    SELECT (SELECT COUNT(*) FROM bankflow_silver.cbs_transactions)
         + (SELECT COUNT(*) FROM bankflow_silver.ib_transactions)
         + (SELECT COUNT(*) FROM bankflow_silver.ib_payments)
         + (SELECT COUNT(*) FROM bankflow_silver.mb_transactions) AS n
) s;

SELECT 'branch accounts add up' AS check_name,
       IF(g.n = s.n, 'PASS', 'FAIL') AS result
FROM (SELECT SUM(accounts_total) AS n FROM bankflow_gold.branch_performance) g
CROSS JOIN (SELECT COUNT(*) AS n FROM bankflow_silver.cbs_accounts) s;

SELECT 'loan portfolio covers every loan' AS check_name,
       IF(g.n = s.n, 'PASS', 'FAIL') AS result
FROM (SELECT SUM(loan_count) AS n FROM bankflow_gold.loan_portfolio) g
CROSS JOIN (SELECT COUNT(*) AS n FROM bankflow_silver.cbs_loans) s;

SELECT 'feature usage covers every app event' AS check_name,
       IF(g.n = s.n, 'PASS', 'FAIL') AS result
FROM (SELECT SUM(event_count) AS n FROM bankflow_gold.mobile_feature_usage) g
CROSS JOIN (SELECT COUNT(*) AS n FROM bankflow_silver.mb_app_activity) s;

-- row counts from the cleaning job
SELECT checked_at, source_database, source_table,
       raw_rows, superseded_rows, rejected_rows, written_rows
FROM bankflow_gold.data_quality_results
ORDER BY checked_at DESC, source_database, source_table
LIMIT 16;
