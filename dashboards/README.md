# Dashboards

I have not built these yet. This is the plan for once the tables are in Athena.

I plan to use Power BI Desktop because it is free. QuickSight would also work,
but it is a paid service.

## Connecting Power BI

1. Install the Amazon Athena ODBC driver and set up a DSN for `ap-southeast-2`.
2. Run the two statements in `athena/ddl/dashboard_views.sql`.
3. In Power BI choose Get data, then Amazon Athena.
4. Use Import mode, so Athena is not queried on every click.

## Pages

| Page | Table in `bankflow_gold` | What to show |
|---|---|---|
| Customers | `customer_360` | customers by segment, city and digital channel |
| Transactions | `v_monthly_transactions` | monthly trend, channel split |
| Branches | `branch_performance` | deposits, accounts, loan defaults per branch |
| Loans | `loan_portfolio` | outstanding amount by product and status |
| Digital | `digital_banking_daily`, `mobile_feature_usage` | active users, failed logins, popular features |

Keep RWF and USD separate in every visual.
