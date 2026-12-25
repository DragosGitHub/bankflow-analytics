# Tables

## Source tables

| Database | Tables |
|---|---|
| `banking_cbs` | branches, products, customers, accounts, loans, transactions |
| `internet_banking` | users, login_activity, sessions, transactions, payments |
| `mobile_banking` | users, login_activity, app_sessions, app_activity, transactions |

The two app databases also have `cbs_*_reference` tables, which are local copies of core ids.

The systems are linked by `customer_id` and `account_id`. There are no foreign keys between databases.

Column definitions for the sources are in `database/*/02_create_tables.sql`.

## Reporting tables

### customer_360

`customer_id`, `first_name`, `last_name`, `gender`, `city`, `country`, `customer_segment`, `registration_date`, `age`, `accounts_total`, `accounts_active`, `balance_rwf`, `balance_usd`, `loans_total`, `loans_defaulted`, `loan_outstanding_rwf`, `loan_outstanding_usd`, `core_txn_completed`, `last_core_txn_at`, `has_internet_banking`, `has_mobile_banking`, `internet_logins`, `mobile_sessions`, `internet_txn_completed`, `mobile_txn_completed`, `digital_profile`

### daily_transaction_summary

`transaction_date`, `source_system`, `channel`, `transaction_type`, `currency`, `status`, `transaction_count`, `total_amount`

### branch_performance

`branch_id`, `branch_name`, `city`, `region`, `accounts_total`, `accounts_active`, `customers`, `deposits_rwf`, `deposits_usd`, `completed_txn_count`, `completed_value_rwf`, `completed_value_usd`, `loans_total`, `loans_defaulted`, `loan_outstanding_rwf`, `loan_outstanding_usd`

### loan_portfolio

`branch_id`, `branch_name`, `region`, `product_name`, `product_category`, `currency`, `loan_status`, `start_year`, `loan_count`, `principal_amount`, `outstanding_balance`, `avg_interest_rate`

### digital_banking_daily

`activity_date`, `login_attempts`, `failed_logins`, `active_users`, `sessions`, `avg_session_seconds`, `channel`

### mobile_feature_usage

`usage_month`, `feature_name`, `activity_type`, `device_type`, `event_count`, `unique_users`

### data_quality_results

`source_database`, `source_table`, `raw_rows`, `superseded_rows`, `rejected_rows`, `written_rows`, `checked_at`
