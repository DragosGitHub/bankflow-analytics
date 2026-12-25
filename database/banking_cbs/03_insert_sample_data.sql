-- Loads made-up sample data. No random(), so you get the same rows every time.

BEGIN;

TRUNCATE TABLE transactions, loans, accounts, products, customers, branches
    RESTART IDENTITY CASCADE;

CREATE OR REPLACE FUNCTION seeded_value(seed_text TEXT)
RETURNS DOUBLE PRECISION
LANGUAGE SQL
IMMUTABLE STRICT PARALLEL SAFE
AS $fn$
    SELECT (('x' || substr(md5(seed_text), 1, 7))::BIT(28)::INT)::DOUBLE PRECISION
           / 268435456.0;
$fn$;

-- Branches
INSERT INTO branches (branch_id, branch_code, branch_name, city, region, country, opened_date) VALUES
    ( 1, 'BR-KGL-01', 'Kigali Main Branch',        'Kigali',    'Kigali City', 'Rwanda', DATE '2004-03-15'),
    ( 2, 'BR-KGL-02', 'Nyarugenge Branch',         'Kigali',    'Kigali City', 'Rwanda', DATE '2006-07-01'),
    ( 3, 'BR-KGL-03', 'Kicukiro Branch',           'Kigali',    'Kigali City', 'Rwanda', DATE '2008-11-20'),
    ( 4, 'BR-KGL-04', 'Gasabo Business Centre',    'Kigali',    'Kigali City', 'Rwanda', DATE '2012-05-09'),
    ( 5, 'BR-HUY-01', 'Huye Branch',               'Huye',      'Southern',    'Rwanda', DATE '2007-02-12'),
    ( 6, 'BR-NYA-01', 'Nyanza Branch',             'Nyanza',    'Southern',    'Rwanda', DATE '2011-09-05'),
    ( 7, 'BR-MUH-01', 'Muhanga Branch',            'Muhanga',   'Southern',    'Rwanda', DATE '2013-04-18'),
    ( 8, 'BR-MUS-01', 'Musanze Branch',            'Musanze',   'Northern',    'Rwanda', DATE '2009-06-22'),
    ( 9, 'BR-GIC-01', 'Gicumbi Branch',            'Gicumbi',   'Northern',    'Rwanda', DATE '2014-10-01'),
    (10, 'BR-RUB-01', 'Rubavu Branch',             'Rubavu',    'Western',     'Rwanda', DATE '2010-01-25'),
    (11, 'BR-KAR-01', 'Karongi Branch',            'Karongi',   'Western',     'Rwanda', DATE '2015-08-14'),
    (12, 'BR-RUS-01', 'Rusizi Branch',             'Rusizi',    'Western',     'Rwanda', DATE '2016-03-07'),
    (13, 'BR-RWA-01', 'Rwamagana Branch',          'Rwamagana', 'Eastern',     'Rwanda', DATE '2012-12-03'),
    (14, 'BR-NYG-01', 'Nyagatare Branch',          'Nyagatare', 'Eastern',     'Rwanda', DATE '2017-05-29'),
    (15, 'BR-KAY-01', 'Kayonza Branch',            'Kayonza',   'Eastern',     'Rwanda', DATE '2019-02-11');

-- Products
INSERT INTO products (product_id, product_name, product_category, product_type, interest_rate, minimum_balance, created_date) VALUES
    ( 1, 'Everyday Savings Account',   'Savings',         'DEPOSIT',  6.50,     5000.00, DATE '2004-03-15'),
    ( 2, 'Youth Saver Account',        'Savings',         'DEPOSIT',  7.00,     1000.00, DATE '2010-01-10'),
    ( 3, 'Diaspora Savings Account',   'Savings',         'DEPOSIT',  5.75,    50000.00, DATE '2015-06-01'),
    ( 4, 'Personal Current Account',   'Current Account', 'DEPOSIT',  0.00,    10000.00, DATE '2004-03-15'),
    ( 5, 'Business Current Account',   'Current Account', 'DEPOSIT',  0.50,   100000.00, DATE '2008-04-21'),
    ( 6, 'Corporate Current Account',  'Current Account', 'DEPOSIT',  0.75,   500000.00, DATE '2009-09-30'),
    ( 7, 'Fixed Deposit 6 Months',     'Fixed Deposit',   'DEPOSIT',  8.25,   500000.00, DATE '2006-02-01'),
    ( 8, 'Fixed Deposit 12 Months',    'Fixed Deposit',   'DEPOSIT',  9.50,  1000000.00, DATE '2006-02-01'),
    ( 9, 'Fixed Deposit 24 Months',    'Fixed Deposit',   'DEPOSIT', 10.25,  2000000.00, DATE '2011-11-11'),
    (10, 'Personal Loan Standard',     'Personal Loan',   'LOAN',    16.50,        0.00, DATE '2005-05-05'),
    (11, 'Salary Advance Loan',        'Personal Loan',   'LOAN',    18.00,        0.00, DATE '2013-08-19'),
    (12, 'SME Business Loan',          'Business Loan',   'LOAN',    15.75,        0.00, DATE '2008-04-21'),
    (13, 'Agriculture Business Loan',  'Business Loan',   'LOAN',    14.50,        0.00, DATE '2014-02-17'),
    (14, 'Residential Mortgage',       'Mortgage',        'LOAN',    13.25,        0.00, DATE '2007-07-07'),
    (15, 'Commercial Mortgage',        'Mortgage',        'LOAN',    13.90,        0.00, DATE '2012-10-08');

-- Customers
INSERT INTO customers (
    customer_id, first_name, last_name, date_of_birth, gender,
    email, phone_number, city, country, customer_segment, registration_date)
SELECT
    s.customer_id,
    s.first_name,
    s.last_name,
    s.date_of_birth,
    s.gender,
    lower(s.first_name || '.' || s.last_name || '.' || s.customer_id) || '@example.com',
    '+25078' || lpad(s.g::TEXT, 7, '0'),
    s.city,
    'Rwanda',
    s.customer_segment,
    s.registration_date
FROM (
    SELECT
        g,
        1000 + g AS customer_id,
        ref.first_names[1 + ((g * 13) % array_length(ref.first_names, 1))] AS first_name,
        ref.last_names [1 + ((g * 29) % array_length(ref.last_names , 1))] AS last_name,
        ref.cities    [1 + ((g *  7) % array_length(ref.cities     , 1))] AS city,
        DATE '1958-01-01' + ((g * 137) % 17000) AS date_of_birth,
        CASE WHEN g % 97 = 0 THEN 'OTHER'
             WHEN g % 2  = 0 THEN 'FEMALE'
             ELSE                 'MALE'
        END AS gender,
        CASE WHEN seeded_value('cust-seg-' || g) < 0.75 THEN 'Retail'
             WHEN seeded_value('cust-seg-' || g) < 0.93 THEN 'SME'
             ELSE                                          'Corporate'
        END AS customer_segment,
        DATE '2023-01-01'
            + (power(seeded_value('cust-reg-' || g), 0.95) * 1275)::INT AS registration_date
    FROM generate_series(1, 800) AS g
    CROSS JOIN (
        SELECT
            ARRAY['Aline','Eric','Claudine','Jean','Divine','Emmanuel','Chantal','Patrick',
                  'Solange','Olivier','Josiane','Fabrice','Immaculee','Thierry','Sandrine',
                  'Gilbert','Beatrice','Innocent','Yvonne','Cedric','Peace','Samuel','Grace',
                  'Vincent','Liliane','Aimable','Nadine','Bosco','Clarisse','Herve',
                  'Esperance','Damascene','Consolee','Faustin','Jeanne','Theogene','Ange',
                  'Placide','Umutoni','Kevine'] AS first_names,
            ARRAY['Mukamana','Habimana','Uwase','Niyonzima','Mugisha','Ingabire','Nsengimana',
                  'Uwimana','Bizimana','Rwigema','Kagabo','Munyaneza','Gasana','Uwitonze',
                  'Hakizimana','Mutesi','Ndayisaba','Kayitesi','Ntirenganya','Byiringiro',
                  'Iradukunda','Manzi','Shema','Karangwa','Rukundo','Cyusa','Gatete',
                  'Murenzi','Nkurunziza','Tuyishime'] AS last_names,
            ARRAY['Kigali','Kigali','Kigali','Kigali','Kigali','Huye','Musanze','Rubavu',
                  'Rusizi','Nyagatare','Muhanga','Karongi','Rwamagana','Nyanza','Kayonza',
                  'Gicumbi','Ngoma','Bugesera'] AS cities
    ) AS ref
) AS s;

-- Accounts
INSERT INTO accounts (
    account_id, account_number, customer_id, branch_id, product_id,
    account_type, account_status, opening_date, current_balance, currency)
SELECT
    y.account_id,
    'RW' || to_char(y.branch_id, 'FM00') || lpad(y.account_id::TEXT, 10, '0'),
    y.customer_id,
    y.branch_id,
    y.product_id,
    y.account_type,
    y.account_status,
    y.opening_date,
    y.current_balance,
    y.currency
FROM (
    SELECT 500000 + row_number() OVER (ORDER BY x.customer_id, x.seq) AS account_id,
           x.*
    FROM (
        SELECT
            c.customer_id,
            s.seq,
            1 + floor(seeded_value('acct-branch-' || c.customer_id || '-' || s.seq) * 15)::INT AS branch_id,
            p.product_id,
            CASE p.product_category
                WHEN 'Savings'         THEN 'SAVINGS'
                WHEN 'Current Account' THEN 'CURRENT'
                ELSE                        'FIXED_DEPOSIT'
            END AS account_type,
            CASE WHEN st.r < 0.86 THEN 'ACTIVE'
                 WHEN st.r < 0.96 THEN 'DORMANT'
                 ELSE                  'CLOSED'
            END AS account_status,
            od.opening_date,
            ROUND(
                (CASE WHEN cu.currency = 'USD' THEN bal.amount_rwf / 1300.0
                      ELSE bal.amount_rwf END)::NUMERIC,
                CASE WHEN cu.currency = 'USD' THEN 2 ELSE 0 END
            ) AS current_balance,
            cu.currency
        FROM customers c
        CROSS JOIN LATERAL generate_series(
            1,
            CASE c.customer_segment
                WHEN 'Corporate' THEN 3
                WHEN 'SME'       THEN 2
                ELSE CASE WHEN seeded_value('acct-count-' || c.customer_id) < 0.35 THEN 2 ELSE 1 END
            END
        ) AS s(seq)
        CROSS JOIN LATERAL (
            SELECT CASE c.customer_segment
                     WHEN 'Retail' THEN ARRAY[1,1,1,2,4,4,7,8,3]
                     WHEN 'SME'    THEN ARRAY[5,5,4,8,7]
                     ELSE               ARRAY[6,6,5,9,8]
                   END AS candidates
        ) AS pc
        CROSS JOIN LATERAL (
            SELECT pc.candidates[
                       1 + floor(seeded_value('acct-prod-' || c.customer_id || '-' || s.seq)
                                 * array_length(pc.candidates, 1))::INT
                   ] AS product_id
        ) AS pk
        JOIN products p
          ON p.product_id = pk.product_id
         AND p.product_type = 'DEPOSIT'
        CROSS JOIN LATERAL (
            SELECT seeded_value('acct-status-' || c.customer_id || '-' || s.seq) AS r
        ) AS st
        CROSS JOIN LATERAL (
            SELECT CASE WHEN p.product_id = 3 THEN 'USD'
                        WHEN seeded_value('acct-ccy-' || c.customer_id || '-' || s.seq) < 0.08 THEN 'USD'
                        ELSE 'RWF'
                   END AS currency
        ) AS cu
        CROSS JOIN LATERAL (
            SELECT CASE
                     WHEN s.seq = 1 THEN c.registration_date
                     ELSE LEAST(
                            c.registration_date + 30
                              + (seeded_value('acct-open-' || c.customer_id || '-' || s.seq) * 500)::INT,
                            DATE '2026-08-10')
                   END AS opening_date
        ) AS od
        CROSS JOIN LATERAL (
            SELECT GREATEST(
                     CASE c.customer_segment
                       WHEN 'Corporate' THEN 1000000 + seeded_value('acct-bal-' || c.customer_id || '-' || s.seq) * 149000000
                       WHEN 'SME'       THEN  200000 + seeded_value('acct-bal-' || c.customer_id || '-' || s.seq) *  24800000
                       ELSE                    20000 + seeded_value('acct-bal-' || c.customer_id || '-' || s.seq) *   2980000
                     END,
                     p.minimum_balance::DOUBLE PRECISION * 1.05
                   ) AS amount_rwf
        ) AS bal
    ) AS x
) AS y;

-- Loans
INSERT INTO loans (
    loan_id, customer_id, branch_id, product_id, loan_amount, interest_rate,
    loan_start_date, loan_end_date, outstanding_balance, loan_status, currency)
SELECT
    900000 + row_number() OVER (ORDER BY x.customer_id, x.seq) AS loan_id,
    x.customer_id,
    x.branch_id,
    x.product_id,
    x.loan_amount,
    x.interest_rate,
    x.loan_start_date,
    x.loan_end_date,
    x.outstanding_balance,
    x.loan_status,
    'RWF'
FROM (
    SELECT
        c.customer_id,
        s.seq,
        br.branch_id,
        p.product_id,
        amt.loan_amount,
        ROUND((p.interest_rate
               + (seeded_value('loan-rate-' || c.customer_id || '-' || s.seq) * 3.0 - 1.5))::NUMERIC, 2) AS interest_rate,
        d.loan_start_date,
        d.loan_end_date,
        st.loan_status,
        CASE st.loan_status
            WHEN 'PAID' THEN 0::NUMERIC
            WHEN 'DEFAULTED' THEN
                ROUND((amt.loan_amount
                       * (0.15 + seeded_value('loan-def-' || c.customer_id || '-' || s.seq) * 0.55))::NUMERIC, 2)
            ELSE
                GREATEST(
                    1000::NUMERIC,
                    LEAST(
                        amt.loan_amount,
                        ROUND((amt.loan_amount
                               * GREATEST(0.0,
                                          1.0 - (DATE '2026-08-15' - d.loan_start_date)::DOUBLE PRECISION
                                                / NULLIF((d.loan_end_date - d.loan_start_date), 0))
                               * (0.85 + seeded_value('loan-out-' || c.customer_id || '-' || s.seq) * 0.30)
                              )::NUMERIC, 2)
                    )
                )
        END AS outstanding_balance
    FROM customers c
    CROSS JOIN LATERAL generate_series(
        1,
        CASE c.customer_segment
            WHEN 'Corporate' THEN CASE WHEN seeded_value('loan-n-' || c.customer_id) < 0.60 THEN 2 ELSE 1 END
            WHEN 'SME'       THEN CASE WHEN seeded_value('loan-n-' || c.customer_id) < 0.30 THEN 2 ELSE 1 END
            ELSE 1
        END
    ) AS s(seq)
    CROSS JOIN LATERAL (
        SELECT a.branch_id
        FROM accounts a
        WHERE a.customer_id = c.customer_id
        ORDER BY a.account_id
        LIMIT 1
    ) AS br
    CROSS JOIN LATERAL (
        SELECT CASE c.customer_segment
                 WHEN 'Retail' THEN ARRAY[10,10,10,11,11,14]
                 WHEN 'SME'    THEN ARRAY[12,12,13,15]
                 ELSE               ARRAY[12,15,14,13]
               END AS candidates
    ) AS pc
    CROSS JOIN LATERAL (
        SELECT pc.candidates[
                   1 + floor(seeded_value('loan-prod-' || c.customer_id || '-' || s.seq)
                             * array_length(pc.candidates, 1))::INT
               ] AS product_id
    ) AS pk
    JOIN products p
      ON p.product_id = pk.product_id
     AND p.product_type = 'LOAN'
    CROSS JOIN LATERAL (
        SELECT q.sd AS loan_start_date,
               (q.sd + q.term_months * INTERVAL '1 month')::DATE AS loan_end_date
        FROM (
            SELECT c.registration_date + 30
                     + floor(seeded_value('loan-start-' || c.customer_id || '-' || s.seq)
                             * GREATEST(1, (DATE '2026-06-30' - (c.registration_date + 30))))::INT AS sd,
                   ta.terms[1 + floor(seeded_value('loan-term-' || c.customer_id || '-' || s.seq)
                                      * array_length(ta.terms, 1))::INT] AS term_months
            FROM (
                SELECT CASE p.product_category
                         WHEN 'Personal Loan' THEN ARRAY[12,12,24,24,36,48]
                         WHEN 'Business Loan' THEN ARRAY[24,24,36,48,60]
                         ELSE                      ARRAY[120,180,240,300]
                       END AS terms
            ) AS ta
        ) AS q
    ) AS d
    CROSS JOIN LATERAL (
        SELECT ROUND((CASE p.product_category
                        WHEN 'Personal Loan' THEN   300000 + power(seeded_value('loan-amt-' || c.customer_id || '-' || s.seq), 1.5) *   7700000
                        WHEN 'Business Loan' THEN  2000000 + power(seeded_value('loan-amt-' || c.customer_id || '-' || s.seq), 1.5) *  78000000
                        ELSE                      15000000 + power(seeded_value('loan-amt-' || c.customer_id || '-' || s.seq), 1.5) * 235000000
                      END)::NUMERIC, -3) AS loan_amount
    ) AS amt
    CROSS JOIN LATERAL (
        SELECT CASE
                 WHEN d.loan_end_date < DATE '2026-08-15' THEN
                      CASE WHEN seeded_value('loan-st-' || c.customer_id || '-' || s.seq) < 0.80
                           THEN 'PAID' ELSE 'DEFAULTED' END
                 ELSE
                      CASE WHEN seeded_value('loan-st-' || c.customer_id || '-' || s.seq) < 0.90 THEN 'ACTIVE'
                           WHEN seeded_value('loan-st-' || c.customer_id || '-' || s.seq) < 0.95 THEN 'DEFAULTED'
                           ELSE                                                                     'PAID' END
               END AS loan_status
    ) AS st
    WHERE c.registration_date <= DATE '2026-03-01'
      AND seeded_value('loan-pick-' || c.customer_id) < 0.45
) AS x;

-- Transactions
INSERT INTO transactions (
    transaction_id, account_id, transaction_type, transaction_amount, currency,
    transaction_timestamp, transaction_status, transaction_channel, description)
WITH usable_accounts AS (
    SELECT a.account_id,
           a.opening_date,
           a.currency,
           (DATE '2026-08-15' - a.opening_date)                                 AS lifetime_days,
           0.15 + power(seeded_value('tx-intensity-' || a.account_id), 2.5) * 3.0 AS intensity
    FROM accounts a
    WHERE a.account_status <> 'CLOSED'
),
scaling AS (
    SELECT 40000.0 / sum(lifetime_days * intensity) AS k FROM usable_accounts
),
with_amounts AS (
    SELECT o.*,
           GREATEST(3, round(o.lifetime_days * o.intensity * c.k))::INT AS txn_count
    FROM usable_accounts o
    CROSS JOIN scaling c
)
SELECT
    9000000000 + row_number() OVER (ORDER BY ts.transaction_timestamp, oa.account_id, g.seq)
        AS transaction_id,
    oa.account_id,
    tt.transaction_type,
    ROUND(
        (CASE WHEN oa.currency = 'USD' THEN amt.amount_rwf / 1300.0 ELSE amt.amount_rwf END)::NUMERIC,
        CASE WHEN oa.currency = 'USD' THEN 2 ELSE 0 END
    ) AS transaction_amount,
    oa.currency,
    ts.transaction_timestamp,
    stx.transaction_status,
    ch.transaction_channel,
    CASE tt.transaction_type
        WHEN 'DEPOSIT'    THEN 'Cash deposit via '
        WHEN 'WITHDRAWAL' THEN 'Cash withdrawal via '
        WHEN 'TRANSFER'   THEN 'Funds transfer via '
        ELSE                   'Bill payment via '
    END || ch.transaction_channel
      || ' | ref ' || upper(substr(md5('tx-ref-' || oa.account_id || '-' || g.seq), 1, 10))
        AS description
FROM with_amounts AS oa
CROSS JOIN LATERAL generate_series(1, oa.txn_count) AS g(seq)
CROSS JOIN LATERAL (
    SELECT CASE WHEN z.r < 0.30 THEN 'DEPOSIT'
                WHEN z.r < 0.65 THEN 'WITHDRAWAL'
                WHEN z.r < 0.85 THEN 'TRANSFER'
                ELSE                 'PAYMENT'
           END AS transaction_type
    FROM (SELECT seeded_value('tx-type-' || oa.account_id || '-' || g.seq) AS r) AS z
) AS tt
CROSS JOIN LATERAL (
    SELECT (CASE tt.transaction_type
              WHEN 'DEPOSIT'    THEN ARRAY['BRANCH','BRANCH','AGENT','ATM','MOBILE']
              WHEN 'WITHDRAWAL' THEN ARRAY['ATM','ATM','AGENT','BRANCH','MOBILE']
              WHEN 'TRANSFER'   THEN ARRAY['MOBILE','INTERNET','MOBILE','BRANCH','INTERNET']
              ELSE                   ARRAY['MOBILE','INTERNET','POS','POS','MOBILE']
            END)[1 + floor(seeded_value('tx-chan-' || oa.account_id || '-' || g.seq) * 5)::INT]
        AS transaction_channel
) AS ch
CROSS JOIN LATERAL (
    SELECT oa.opening_date::TIMESTAMP
           + (seeded_value('tx-day-' || oa.account_id || '-' || g.seq) * oa.lifetime_days)::INT
             * INTERVAL '1 day'
           + ((6 + floor(seeded_value('tx-hour-' || oa.account_id || '-' || g.seq) * 16))::INT * 3600
              + (seeded_value('tx-sec-' || oa.account_id || '-' || g.seq) * 3599)::INT)
             * INTERVAL '1 second'
           AS transaction_timestamp
) AS ts
CROSS JOIN LATERAL (
    SELECT CASE tt.transaction_type
             WHEN 'DEPOSIT'    THEN 5000 + power(seeded_value('tx-amt-' || oa.account_id || '-' || g.seq), 2.2) * 1995000
             WHEN 'WITHDRAWAL' THEN 2000 + power(seeded_value('tx-amt-' || oa.account_id || '-' || g.seq), 2.2) *  398000
             WHEN 'TRANSFER'   THEN 5000 + power(seeded_value('tx-amt-' || oa.account_id || '-' || g.seq), 2.2) * 1495000
             ELSE                   1000 + power(seeded_value('tx-amt-' || oa.account_id || '-' || g.seq), 2.2) *  299000
           END AS amount_rwf
) AS amt
CROSS JOIN LATERAL (
    SELECT CASE WHEN z.r < 0.950 THEN 'COMPLETED'
                WHEN z.r < 0.975 THEN 'PENDING'
                ELSE                   'FAILED'
           END AS transaction_status
    FROM (SELECT seeded_value('tx-st-' || oa.account_id || '-' || g.seq) AS r) AS z
) AS stx;

-- update balances from the transactions
UPDATE accounts a
SET current_balance = GREATEST(
        ROUND((a.current_balance
               * (0.02 + seeded_value('acct-floor-' || a.account_id) * 0.10))::NUMERIC,
              CASE WHEN a.currency = 'USD' THEN 2 ELSE 0 END),
        a.current_balance + t.net_movement),
    updated_at      = CURRENT_TIMESTAMP
FROM (
    SELECT account_id,
           SUM(CASE WHEN transaction_type = 'DEPOSIT'
                    THEN transaction_amount
                    ELSE -transaction_amount END) AS net_movement
    FROM transactions
    WHERE transaction_status = 'COMPLETED'
    GROUP BY account_id
) AS t
WHERE t.account_id = a.account_id;

UPDATE accounts
SET current_balance = 0,
    updated_at      = CURRENT_TIMESTAMP
WHERE account_status = 'CLOSED';

-- reset the id counters
DO $do$
BEGIN
    PERFORM setval(pg_get_serial_sequence('branches',     'branch_id'),      (SELECT max(branch_id)      FROM branches));
    PERFORM setval(pg_get_serial_sequence('customers',    'customer_id'),    (SELECT max(customer_id)    FROM customers));
    PERFORM setval(pg_get_serial_sequence('products',     'product_id'),     (SELECT max(product_id)     FROM products));
    PERFORM setval(pg_get_serial_sequence('accounts',     'account_id'),     (SELECT max(account_id)     FROM accounts));
    PERFORM setval(pg_get_serial_sequence('loans',        'loan_id'),        (SELECT max(loan_id)        FROM loans));
    PERFORM setval(pg_get_serial_sequence('transactions', 'transaction_id'), (SELECT max(transaction_id) FROM transactions));
END
$do$;

DROP FUNCTION IF EXISTS seeded_value(TEXT);

COMMIT;

ANALYZE;
