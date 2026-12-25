-- Data checks for mobile_banking. Each row should say PASS.

SELECT check_name, orphan_count,
       CASE WHEN orphan_count = 0 THEN 'PASS' ELSE 'FAIL' END AS result
FROM (
    SELECT 'login_activity without a valid user' AS check_name, count(*) AS orphan_count
    FROM login_activity l LEFT JOIN users u ON u.mobile_user_id = l.mobile_user_id
    WHERE u.mobile_user_id IS NULL
    UNION ALL
    SELECT 'app_sessions without a valid user', count(*)
    FROM app_sessions s LEFT JOIN users u ON u.mobile_user_id = s.mobile_user_id
    WHERE u.mobile_user_id IS NULL
    UNION ALL
    SELECT 'transactions without a valid user', count(*)
    FROM transactions t LEFT JOIN users u ON u.mobile_user_id = t.mobile_user_id
    WHERE u.mobile_user_id IS NULL
    UNION ALL
    SELECT 'app_activity without a valid user', count(*)
    FROM app_activity a LEFT JOIN users u ON u.mobile_user_id = a.mobile_user_id
    WHERE u.mobile_user_id IS NULL
) AS checks
ORDER BY check_name;

SELECT check_name, bad_rows,
       CASE WHEN bad_rows = 0 THEN 'PASS' ELSE 'FAIL' END AS result
FROM (
    SELECT 'user registered before becoming a core customer' AS check_name, count(*) AS bad_rows
    FROM users u JOIN cbs_customer_reference c ON c.customer_id = u.customer_id
    WHERE u.registration_date < c.cbs_registration_date
    UNION ALL
    SELECT 'login before the user registered', count(*)
    FROM login_activity l JOIN users u ON u.mobile_user_id = l.mobile_user_id
    WHERE l.login_timestamp::DATE < u.registration_date
    UNION ALL
    SELECT 'activity dated in the future (after 2026-08-16)', count(*) FROM (
        SELECT 1 FROM login_activity WHERE login_timestamp    >= TIMESTAMP '2026-08-16 00:00:00'
        UNION ALL SELECT 1 FROM app_activity WHERE activity_timestamp    >= TIMESTAMP '2026-08-16 00:00:00'
        UNION ALL SELECT 1 FROM transactions WHERE transaction_timestamp >= TIMESTAMP '2026-08-16 00:00:00') d
    UNION ALL
    SELECT 'session with no matching SUCCESS login', count(*)
    FROM app_sessions s WHERE NOT EXISTS (
        SELECT 1 FROM login_activity l
        WHERE l.mobile_user_id = s.mobile_user_id
          AND l.login_timestamp = s.session_start
          AND l.login_status = 'SUCCESS')
    UNION ALL
    SELECT 'session whose device or version differs from its login', count(*)
    FROM app_sessions s WHERE NOT EXISTS (
        SELECT 1 FROM login_activity l
        WHERE l.mobile_user_id = s.mobile_user_id
          AND l.login_timestamp = s.session_start
          AND l.device_type = s.device_type
          AND l.app_version = s.app_version)
    UNION ALL
    SELECT 'session duration disagreeing with its timestamps', count(*)
    FROM app_sessions
    WHERE session_duration_seconds <> EXTRACT(EPOCH FROM (session_end - session_start))::INTEGER
    UNION ALL
    SELECT 'user holding two concurrent sessions', count(*)
    FROM app_sessions a JOIN app_sessions b
      ON a.mobile_user_id = b.mobile_user_id
     AND a.session_id < b.session_id
     AND b.session_start <= a.session_end
     AND b.session_end   >= a.session_start
    UNION ALL
    SELECT 'activity outside every session of its user', count(*)
    FROM app_activity a WHERE NOT EXISTS (
        SELECT 1 FROM app_sessions s
        WHERE s.mobile_user_id = a.mobile_user_id
          AND a.activity_timestamp BETWEEN s.session_start AND s.session_end)
    UNION ALL
    SELECT 'session not opening with a LOGIN event', count(*)
    FROM app_sessions s WHERE NOT EXISTS (
        SELECT 1 FROM app_activity a
        WHERE a.mobile_user_id = s.mobile_user_id
          AND a.activity_timestamp = s.session_start
          AND a.activity_type = 'LOGIN')
    UNION ALL
    SELECT 'activity whose version differs from its session', count(*)
    FROM app_activity a
    JOIN app_sessions s
      ON s.mobile_user_id = a.mobile_user_id
     AND a.activity_timestamp BETWEEN s.session_start AND s.session_end
    WHERE a.app_version <> s.app_version
    UNION ALL
    SELECT 'feature_name inconsistent with activity_type', count(*)
    FROM app_activity
    WHERE feature_name <> CASE activity_type
             WHEN 'LOGIN'                    THEN 'Authentication'
             WHEN 'VIEW_BALANCE'             THEN 'Accounts > Balance Enquiry'
             WHEN 'VIEW_TRANSACTION_HISTORY' THEN 'Accounts > Transaction History'
             WHEN 'VIEW_STATEMENT'           THEN 'Accounts > E-Statement'
             WHEN 'TRANSFER_MONEY'           THEN 'Payments > Send Money'
             WHEN 'PAY_BILL'                 THEN 'Payments > Bill Payment'
             WHEN 'BUY_AIRTIME'              THEN 'Payments > Airtime Top-Up'
             ELSE                                 'Loans > Apply'
          END
    UNION ALL
    SELECT 'transaction with no money-moving event behind it', count(*)
    FROM transactions t WHERE NOT EXISTS (
        SELECT 1 FROM app_activity a
        WHERE a.mobile_user_id     = t.mobile_user_id
          AND a.activity_timestamp = t.transaction_timestamp
          AND a.activity_type IN ('TRANSFER_MONEY', 'PAY_BILL', 'BUY_AIRTIME'))
    UNION ALL
    SELECT 'transaction outside every session of its user', count(*)
    FROM transactions t WHERE NOT EXISTS (
        SELECT 1 FROM app_sessions s
        WHERE s.mobile_user_id = t.mobile_user_id
          AND t.transaction_timestamp BETWEEN s.session_start AND s.session_end)
    UNION ALL
    SELECT 'app_version used before it was released', count(*)
    FROM login_activity
    WHERE (app_version = '5.1.0' AND login_timestamp < TIMESTAMP '2026-07-01')
       OR (app_version = '5.0.0' AND login_timestamp < TIMESTAMP '2026-04-01')
       OR (app_version = '4.2.1' AND login_timestamp < TIMESTAMP '2025-12-01')
       OR (app_version = '4.1.0' AND login_timestamp < TIMESTAMP '2025-07-15')
       OR (app_version = '4.0.0' AND login_timestamp < TIMESTAMP '2025-03-01')
       OR (app_version = '3.2.2' AND login_timestamp < TIMESTAMP '2024-11-05')
       OR (app_version = '3.1.0' AND login_timestamp < TIMESTAMP '2024-06-10')
       OR (app_version = '3.0.0' AND login_timestamp < TIMESTAMP '2024-01-20')
       OR (app_version = '2.3.1' AND login_timestamp < TIMESTAMP '2023-08-01')
       OR (app_version = '2.2.0' AND login_timestamp < TIMESTAMP '2023-03-15')
    UNION ALL
    SELECT 'transaction with a non-positive amount', count(*)
    FROM transactions WHERE transaction_amount <= 0
    UNION ALL
    SELECT 'transaction not in RWF (this channel is RWF only)', count(*)
    FROM transactions WHERE trim(currency) <> 'RWF'
    UNION ALL
    SELECT 'duplicate mobile_number', count(*) FROM (
        SELECT mobile_number FROM users GROUP BY mobile_number HAVING count(*) > 1) d
    UNION ALL
    SELECT 'customer holding two app registrations', count(*) FROM (
        SELECT customer_id FROM users GROUP BY customer_id HAVING count(*) > 1) d
    UNION ALL
    SELECT 'mobile_number disagreeing with the core', count(*)
    FROM users u JOIN cbs_customer_reference c ON c.customer_id = u.customer_id
    WHERE u.mobile_number <> c.mobile_number
    UNION ALL
    SELECT 'row with a missing source_system tag', count(*) FROM (
        SELECT 1 FROM users          WHERE source_system IS NULL
        UNION ALL SELECT 1 FROM login_activity WHERE source_system IS NULL
        UNION ALL SELECT 1 FROM app_sessions   WHERE source_system IS NULL
        UNION ALL SELECT 1 FROM transactions   WHERE source_system IS NULL
        UNION ALL SELECT 1 FROM app_activity   WHERE source_system IS NULL) d
    UNION ALL
    SELECT 'row with the wrong transaction_channel', count(*)
    FROM transactions WHERE transaction_channel <> 'MOBILE'
) AS checks
ORDER BY result DESC, check_name;

SELECT check_name, bad_rows,
       CASE WHEN bad_rows = 0 THEN 'PASS' ELSE 'FAIL' END AS result
FROM (
    SELECT 'users.customer_id not in the CBS snapshot' AS check_name, count(*) AS bad_rows
    FROM users u WHERE NOT EXISTS (
        SELECT 1 FROM cbs_customer_reference c WHERE c.customer_id = u.customer_id)
    UNION ALL
    SELECT 'transactions.customer_id not in the CBS snapshot', count(*)
    FROM transactions t WHERE NOT EXISTS (
        SELECT 1 FROM cbs_customer_reference c WHERE c.customer_id = t.customer_id)
    UNION ALL
    SELECT 'app_activity.customer_id not in the CBS snapshot', count(*)
    FROM app_activity a WHERE NOT EXISTS (
        SELECT 1 FROM cbs_customer_reference c WHERE c.customer_id = a.customer_id)
    UNION ALL
    SELECT 'transactions.account_id not in the CBS snapshot', count(*)
    FROM transactions t WHERE NOT EXISTS (
        SELECT 1 FROM cbs_account_reference a WHERE a.account_id = t.account_id)
    UNION ALL
    SELECT 'transaction using an account owned by another customer', count(*)
    FROM transactions t WHERE NOT EXISTS (
        SELECT 1 FROM cbs_account_reference a
        WHERE a.account_id = t.account_id AND a.customer_id = t.customer_id)
    UNION ALL
    SELECT 'transaction.customer_id disagreeing with its user', count(*)
    FROM transactions t JOIN users u ON u.mobile_user_id = t.mobile_user_id
    WHERE t.customer_id <> u.customer_id
    UNION ALL
    SELECT 'app_activity.customer_id disagreeing with its user', count(*)
    FROM app_activity a JOIN users u ON u.mobile_user_id = a.mobile_user_id
    WHERE a.customer_id <> u.customer_id
) AS checks
ORDER BY result DESC, check_name;
