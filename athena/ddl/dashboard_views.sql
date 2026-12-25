-- Views used by the dashboards. Run each statement once after the gold crawler.

CREATE OR REPLACE VIEW bankflow_gold.v_monthly_transactions AS
SELECT DATE_TRUNC('month', transaction_date) AS month,
       source_system, channel, transaction_type, currency, status,
       SUM(transaction_count) AS transaction_count,
       SUM(total_amount) AS total_amount
FROM bankflow_gold.daily_transaction_summary
GROUP BY 1, 2, 3, 4, 5, 6;

CREATE OR REPLACE VIEW bankflow_gold.v_customer_segments AS
SELECT customer_segment, city, digital_profile,
       COUNT(*) AS customers,
       SUM(balance_rwf) AS balance_rwf,
       SUM(balance_usd) AS balance_usd
FROM bankflow_gold.customer_360
GROUP BY customer_segment, city, digital_profile;
