-- Data checks for internet_banking. Each row should say PASS.

SELECT check_name, orphan_count,
       CASE WHEN orphan_count = 0 THEN 'PASS' ELSE 'FAIL' END AS result
FROM (
    SELECT 'login_activity without a valid user' AS check_name, count(*) AS orphan_count
    FROM login_activity l LEFT JOIN users u ON u.internet_user_id = l.internet_user_id
    WHERE u.internet_user_id IS NULL
    UNION ALL
    SELECT 'sessions without a valid user', count(*)
    FROM sessions s LEFT JOIN users u ON u.internet_user_id = s.internet_user_id
    WHERE u.internet_user_id IS NULL
    UNION ALL
    SELECT 'transactions without a valid user', count(*)
    FROM transactions t LEFT JOIN users u ON u.internet_user_id = t.internet_user_id
    WHERE u.internet_user_id IS NULL
    UNION ALL
    SELECT 'payments without a valid user', count(*)
    FROM payments p LEFT JOIN users u ON u.internet_user_id = p.internet_user_id
    WHERE u.internet_user_id IS NULL
) AS checks
ORDER BY check_name;

SELECT check_name, bad_rows,
       CASE WHEN bad_rows = 0 THEN 'PASS' ELSE 'FAIL' END AS result
FROM (
    SELECT 'user enrolled before becoming a core customer' AS check_name, count(*) AS bad_rows
    FROM users u JOIN cbs_customer_reference c ON c.customer_id = u.customer_id
    WHERE u.registration_date < c.cbs_registration_date
    UNION ALL
    SELECT 'login before the user was registered', count(*)
    FROM login_activity l JOIN users u ON u.internet_user_id = l.internet_user_id
    WHERE l.login_timestamp::DATE < u.registration_date
    UNION ALL
    SELECT 'activity dated in the future (after 2026-08-16)', count(*) FROM (
        SELECT 1 FROM login_activity WHERE login_timestamp >= TIMESTAMP '2026-08-16 00:00:00'
        UNION ALL SELECT 1 FROM transactions WHERE transaction_timestamp >= TIMESTAMP '2026-08-16 00:00:00'
        UNION ALL SELECT 1 FROM payments     WHERE payment_timestamp     >= TIMESTAMP '2026-08-16 00:00:00') d
    UNION ALL
    SELECT 'session with no matching SUCCESS login', count(*)
    FROM sessions s WHERE NOT EXISTS (
        SELECT 1 FROM login_activity l
        WHERE l.internet_user_id = s.internet_user_id
          AND l.login_timestamp  = s.session_start
          AND l.login_status     = 'SUCCESS')
    UNION ALL
    SELECT 'session duration disagreeing with its timestamps', count(*)
    FROM sessions
    WHERE session_duration_seconds <> EXTRACT(EPOCH FROM (session_end - session_start))::INTEGER
    UNION ALL
    SELECT 'session ending before it starts', count(*)
    FROM sessions WHERE session_end <= session_start
    UNION ALL
    SELECT 'transaction outside every session of its user', count(*)
    FROM transactions t WHERE NOT EXISTS (
        SELECT 1 FROM sessions s
        WHERE s.internet_user_id = t.internet_user_id
          AND t.transaction_timestamp BETWEEN s.session_start AND s.session_end)
    UNION ALL
    SELECT 'payment outside every session of its user', count(*)
    FROM payments p WHERE NOT EXISTS (
        SELECT 1 FROM sessions s
        WHERE s.internet_user_id = p.internet_user_id
          AND p.payment_timestamp BETWEEN s.session_start AND s.session_end)
    UNION ALL
    SELECT 'last_login that is not a real successful login', count(*)
    FROM users u WHERE u.last_login IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM login_activity l
        WHERE l.internet_user_id = u.internet_user_id
          AND l.login_timestamp  = u.last_login
          AND l.login_status     = 'SUCCESS')
    UNION ALL
    SELECT 'transaction with a non-positive amount', count(*)
    FROM transactions WHERE transaction_amount <= 0
    UNION ALL
    SELECT 'payment with a non-positive amount', count(*)
    FROM payments WHERE payment_amount <= 0
    UNION ALL
    SELECT 'duplicate username', count(*) FROM (
        SELECT username FROM users GROUP BY username HAVING count(*) > 1) d
    UNION ALL
    SELECT 'customer holding two internet profiles', count(*) FROM (
        SELECT customer_id FROM users GROUP BY customer_id HAVING count(*) > 1) d
    UNION ALL
    SELECT 'row with a missing source_system tag', count(*) FROM (
        SELECT 1 FROM users          WHERE source_system IS NULL
        UNION ALL SELECT 1 FROM login_activity WHERE source_system IS NULL
        UNION ALL SELECT 1 FROM sessions       WHERE source_system IS NULL
        UNION ALL SELECT 1 FROM transactions   WHERE source_system IS NULL
        UNION ALL SELECT 1 FROM payments       WHERE source_system IS NULL) d
    UNION ALL
    SELECT 'row with the wrong transaction_channel', count(*) FROM (
        SELECT 1 FROM transactions WHERE transaction_channel <> 'INTERNET'
        UNION ALL SELECT 1 FROM payments WHERE transaction_channel <> 'INTERNET') d
) AS checks
ORDER BY result DESC, check_name;

SELECT check_name, bad_rows,
       CASE WHEN bad_rows = 0 THEN 'PASS' ELSE 'FAIL' END AS result
FROM (
    SELECT 'users.customer_id not present in the CBS snapshot' AS check_name, count(*) AS bad_rows
    FROM users u WHERE NOT EXISTS (
        SELECT 1 FROM cbs_customer_reference c WHERE c.customer_id = u.customer_id)
    UNION ALL
    SELECT 'transactions.customer_id not present in the CBS snapshot', count(*)
    FROM transactions t WHERE NOT EXISTS (
        SELECT 1 FROM cbs_customer_reference c WHERE c.customer_id = t.customer_id)
    UNION ALL
    SELECT 'payments.customer_id not present in the CBS snapshot', count(*)
    FROM payments p WHERE NOT EXISTS (
        SELECT 1 FROM cbs_customer_reference c WHERE c.customer_id = p.customer_id)
    UNION ALL
    SELECT 'transactions.account_id not present in the CBS snapshot', count(*)
    FROM transactions t WHERE NOT EXISTS (
        SELECT 1 FROM cbs_account_reference a WHERE a.account_id = t.account_id)
    UNION ALL
    SELECT 'payments.account_id not present in the CBS snapshot', count(*)
    FROM payments p WHERE NOT EXISTS (
        SELECT 1 FROM cbs_account_reference a WHERE a.account_id = p.account_id)
    UNION ALL
    SELECT 'transaction using an account owned by another customer', count(*)
    FROM transactions t WHERE NOT EXISTS (
        SELECT 1 FROM cbs_account_reference a
        WHERE a.account_id = t.account_id AND a.customer_id = t.customer_id)
    UNION ALL
    SELECT 'payment using an account owned by another customer', count(*)
    FROM payments p WHERE NOT EXISTS (
        SELECT 1 FROM cbs_account_reference a
        WHERE a.account_id = p.account_id AND a.customer_id = p.customer_id)
    UNION ALL
    SELECT 'transaction.customer_id disagreeing with its user', count(*)
    FROM transactions t JOIN users u ON u.internet_user_id = t.internet_user_id
    WHERE t.customer_id <> u.customer_id
    UNION ALL
    SELECT 'payment.customer_id disagreeing with its user', count(*)
    FROM payments p JOIN users u ON u.internet_user_id = p.internet_user_id
    WHERE p.customer_id <> u.customer_id
    UNION ALL
    SELECT 'transaction currency disagreeing with the account currency', count(*)
    FROM transactions t JOIN cbs_account_reference a ON a.account_id = t.account_id
    WHERE trim(t.currency) <> trim(a.currency)
    UNION ALL
    SELECT 'payment currency disagreeing with the account currency', count(*)
    FROM payments p JOIN cbs_account_reference a ON a.account_id = p.account_id
    WHERE trim(p.currency) <> trim(a.currency)
) AS checks
ORDER BY result DESC, check_name;
