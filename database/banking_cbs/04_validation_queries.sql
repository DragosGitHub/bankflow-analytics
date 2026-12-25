-- Data checks for banking_cbs. Each row should say PASS.

SELECT check_name, orphan_count,
       CASE WHEN orphan_count = 0 THEN 'PASS' ELSE 'FAIL' END AS result
FROM (
    SELECT 'accounts without a valid customer' AS check_name, count(*) AS orphan_count
    FROM accounts a LEFT JOIN customers c ON c.customer_id = a.customer_id
    WHERE c.customer_id IS NULL
    UNION ALL
    SELECT 'accounts without a valid branch', count(*)
    FROM accounts a LEFT JOIN branches b ON b.branch_id = a.branch_id
    WHERE b.branch_id IS NULL
    UNION ALL
    SELECT 'accounts without a valid product', count(*)
    FROM accounts a LEFT JOIN products p ON p.product_id = a.product_id
    WHERE p.product_id IS NULL
    UNION ALL
    SELECT 'loans without a valid customer', count(*)
    FROM loans l LEFT JOIN customers c ON c.customer_id = l.customer_id
    WHERE c.customer_id IS NULL
    UNION ALL
    SELECT 'loans without a valid branch', count(*)
    FROM loans l LEFT JOIN branches b ON b.branch_id = l.branch_id
    WHERE b.branch_id IS NULL
    UNION ALL
    SELECT 'loans without a valid product', count(*)
    FROM loans l LEFT JOIN products p ON p.product_id = l.product_id
    WHERE p.product_id IS NULL
    UNION ALL
    SELECT 'transactions without a valid account', count(*)
    FROM transactions t LEFT JOIN accounts a ON a.account_id = t.account_id
    WHERE a.account_id IS NULL
) AS checks
ORDER BY check_name;

SELECT check_name, bad_rows,
       CASE WHEN bad_rows = 0 THEN 'PASS' ELSE 'FAIL' END AS result
FROM (
    SELECT 'account opened before customer registered' AS check_name, count(*) AS bad_rows
    FROM accounts a JOIN customers c ON c.customer_id = a.customer_id
    WHERE a.opening_date < c.registration_date
    UNION ALL
    SELECT 'loan started before customer registered', count(*)
    FROM loans l JOIN customers c ON c.customer_id = l.customer_id
    WHERE l.loan_start_date < c.registration_date
    UNION ALL
    SELECT 'transaction dated before its account opened', count(*)
    FROM transactions t JOIN accounts a ON a.account_id = t.account_id
    WHERE t.transaction_timestamp::DATE < a.opening_date
    UNION ALL
    SELECT 'transaction dated in the future (after 2026-08-16)', count(*)
    FROM transactions WHERE transaction_timestamp >= TIMESTAMP '2026-08-16 00:00:00'
    UNION ALL
    SELECT 'account opened on a LOAN product', count(*)
    FROM accounts a JOIN products p ON p.product_id = a.product_id
    WHERE p.product_type <> 'DEPOSIT'
    UNION ALL
    SELECT 'loan booked on a DEPOSIT product', count(*)
    FROM loans l JOIN products p ON p.product_id = l.product_id
    WHERE p.product_type <> 'LOAN'
    UNION ALL
    SELECT 'account with a negative balance', count(*)
    FROM accounts WHERE current_balance < 0
    UNION ALL
    SELECT 'CLOSED account still holding a balance', count(*)
    FROM accounts WHERE account_status = 'CLOSED' AND current_balance <> 0
    UNION ALL
    SELECT 'transaction posted to a CLOSED account', count(*)
    FROM transactions t JOIN accounts a ON a.account_id = t.account_id
    WHERE a.account_status = 'CLOSED'
    UNION ALL
    SELECT 'transaction with a non-positive amount', count(*)
    FROM transactions WHERE transaction_amount <= 0
    UNION ALL
    SELECT 'PAID loan still showing an outstanding balance', count(*)
    FROM loans WHERE loan_status = 'PAID' AND outstanding_balance <> 0
    UNION ALL
    SELECT 'open loan with a zero outstanding balance', count(*)
    FROM loans WHERE loan_status <> 'PAID' AND outstanding_balance <= 0
    UNION ALL
    SELECT 'loan owing more than was ever borrowed', count(*)
    FROM loans WHERE outstanding_balance > loan_amount
    UNION ALL
    SELECT 'loan ending on or before it starts', count(*)
    FROM loans WHERE loan_end_date <= loan_start_date
    UNION ALL
    SELECT 'duplicate account_number', count(*) FROM (
        SELECT account_number FROM accounts GROUP BY account_number HAVING count(*) > 1) d
    UNION ALL
    SELECT 'duplicate customer email', count(*) FROM (
        SELECT email FROM customers GROUP BY email HAVING count(*) > 1) d
    UNION ALL
    SELECT 'duplicate customer phone_number', count(*) FROM (
        SELECT phone_number FROM customers GROUP BY phone_number HAVING count(*) > 1) d
    UNION ALL
    SELECT 'duplicate branch_code', count(*) FROM (
        SELECT branch_code FROM branches GROUP BY branch_code HAVING count(*) > 1) d
    UNION ALL
    SELECT 'customer holding no account at all', count(*)
    FROM customers c WHERE NOT EXISTS (
        SELECT 1 FROM accounts a WHERE a.customer_id = c.customer_id)
    UNION ALL
    SELECT 'open account with no transaction history', count(*)
    FROM accounts a WHERE a.account_status <> 'CLOSED' AND NOT EXISTS (
        SELECT 1 FROM transactions t WHERE t.account_id = a.account_id)
    UNION ALL
    SELECT 'branch with no accounts', count(*)
    FROM branches b WHERE NOT EXISTS (
        SELECT 1 FROM accounts a WHERE a.branch_id = b.branch_id)
    UNION ALL
    SELECT 'row with a missing source_system tag', count(*) FROM (
        SELECT 1 FROM branches     WHERE source_system IS NULL
        UNION ALL SELECT 1 FROM customers    WHERE source_system IS NULL
        UNION ALL SELECT 1 FROM products     WHERE source_system IS NULL
        UNION ALL SELECT 1 FROM accounts     WHERE source_system IS NULL
        UNION ALL SELECT 1 FROM loans        WHERE source_system IS NULL
        UNION ALL SELECT 1 FROM transactions WHERE source_system IS NULL) d
) AS checks
ORDER BY result DESC, check_name;
