-- Business questions. Run one at a time.

-- 1. Which customer segments use which digital channels?
SELECT customer_segment, digital_profile, COUNT(*) AS customers
FROM bankflow_gold.customer_360
GROUP BY customer_segment, digital_profile
ORDER BY customer_segment, customers DESC;

-- 2. Who are the ten largest RWF depositors?
SELECT customer_id, customer_segment, accounts_total, balance_rwf, digital_profile
FROM bankflow_gold.customer_360
ORDER BY balance_rwf DESC
LIMIT 10;

-- 3. Monthly completed core transaction value, per currency.
SELECT DATE_TRUNC('month', transaction_date) AS month, currency,
       SUM(transaction_count) AS transactions, SUM(total_amount) AS total_amount
FROM bankflow_gold.daily_transaction_summary
WHERE source_system = 'CORE' AND status = 'COMPLETED'
GROUP BY 1, 2
ORDER BY 1, 2;

-- 4. Channel mix of the core journal.
SELECT channel, SUM(transaction_count) AS transactions,
       ROUND(100.0 * SUM(transaction_count) / SUM(SUM(transaction_count)) OVER (), 1) AS share_pct
FROM bankflow_gold.daily_transaction_summary
WHERE source_system = 'CORE'
GROUP BY channel
ORDER BY transactions DESC;

-- 5. Failure rate by source system.
SELECT source_system,
       ROUND(100.0 * SUM(CASE WHEN status = 'FAILED' THEN transaction_count ELSE 0 END)
             / SUM(transaction_count), 2) AS failed_pct
FROM bankflow_gold.daily_transaction_summary
GROUP BY source_system
ORDER BY failed_pct DESC;

-- 6. Branch ranking by deposits, with loan default rate.
SELECT branch_name, region, customers, deposits_rwf, deposits_usd,
       ROUND(100.0 * loans_defaulted / NULLIF(loans_total, 0), 1) AS default_rate_pct
FROM bankflow_gold.branch_performance
ORDER BY deposits_rwf DESC;

-- 7. Loan book and default rate by product category and currency.
SELECT product_category, currency,
       SUM(loan_count) AS loans,
       SUM(outstanding_balance) AS outstanding,
       ROUND(100.0 * SUM(CASE WHEN loan_status = 'DEFAULTED' THEN loan_count ELSE 0 END)
             / SUM(loan_count), 1) AS default_rate_pct
FROM bankflow_gold.loan_portfolio
GROUP BY product_category, currency
ORDER BY product_category, currency;

-- 8. Login failure rate and session length per month and channel.
SELECT DATE_TRUNC('month', activity_date) AS month, channel,
       ROUND(100.0 * SUM(failed_logins) / NULLIF(SUM(login_attempts), 0), 2) AS failed_login_pct,
       SUM(sessions) AS sessions,
       ROUND(SUM(avg_session_seconds * sessions) / NULLIF(SUM(sessions), 0), 1) AS avg_session_seconds
FROM bankflow_gold.digital_banking_daily
GROUP BY 1, 2
ORDER BY 1, 2;

-- 9. Most used mobile features by device.
SELECT feature_name, device_type, SUM(event_count) AS events
FROM bankflow_gold.mobile_feature_usage
GROUP BY feature_name, device_type
ORDER BY events DESC;
