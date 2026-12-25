# BankFlow Analytics

A data engineering project for a bank that runs three separate systems. It
copies their data into Amazon S3, cleans it with AWS Glue, and makes it ready
to query with Amazon Athena.

All the data is made up.

## Why I built this

I wanted to practise data engineering on a problem that looks like a real one.

In a bank, the core system, the internet banking site and the mobile app usually
have their own databases. A simple question like "do customers who use the app
also use the website?" needs data from all of them. Running big reports directly
on those databases is also a bad idea, because it slows down the apps people use.

So the goal was to pull the data into one place, check it, and build tables that
are easy to report on.

## How I built it

**1. The source data.** I set up three PostgreSQL databases: `banking_cbs`,
`internet_banking` and `mobile_banking`. A Node.js script creates them, fills
them with sample data and runs 91 data checks. The data is generated without
random numbers, so every run gives the same rows and the ids match across systems.

**2. Trying Redshift first.** My first plan was to use Amazon Redshift as the
warehouse. It did not work on my AWS free tier account: access to Redshift
Serverless was denied by a Service Control Policy, and adding IAM permissions
did not help. So I changed the design and used Athena, which queries the files
in S3 directly and needs no cluster.

**3. Extraction.** A Python script reads 16 tables and writes them to S3 as
Parquet files. I used `pg8000` to connect, because Windows blocked the DLL that
`psycopg2` needs.

**4. Cleaning.** A PySpark job on AWS Glue tidies the text, removes old copies of
rows and moves bad rows to a separate folder with the reason.

**5. Reporting tables.** A second Glue job joins the three systems into six
tables, such as one row per customer and one row per branch.

### Problems I had to handle

- All three systems have tables with the same names, like `users` and
  `transactions`. A crawler pointed at a whole folder can merge them, so each
  table gets its own crawler path and a prefix (`cbs_`, `ib_`, `mb_`).
- A transaction can be `PENDING` today and `COMPLETED` tomorrow, so the script
  reads recently updated rows again, and the cleaning job keeps the newest one.
- Title-casing text turns `SME` into `Sme`, so the segment is mapped by hand.
- The bank uses two currencies, so RWF and USD are never added together.

## How it fits together

```mermaid
flowchart LR
    A[(3 PostgreSQL databases)] --> B[Python extraction]
    B --> C[S3 raw]
    C --> D[Glue job: clean]
    D --> E[S3 processed]
    E --> F[Glue job: build tables]
    F --> G[S3 curated]
    G --> H[Athena]
    H --> I[Dashboards]
```

The S3 layers are usually called Bronze (`raw/`), Silver (`processed/`) and
Gold (`curated/`). More in [docs/architecture.md](docs/architecture.md).

**Tools:** PostgreSQL, Node.js, Python (pandas, PyArrow, boto3, pg8000),
Amazon S3, AWS Glue with PySpark, Glue Data Catalog, Amazon Athena.

## What you get

| Table | One row per | Answers |
|---|---|---|
| `customer_360` | customer | What do they hold and which channels do they use? |
| `daily_transaction_summary` | day, system, channel, type | How are volumes and failures changing? |
| `branch_performance` | branch | Which branches hold deposits and loan risk? |
| `loan_portfolio` | branch, product, status | Where are the defaults? |
| `digital_banking_daily` | day and channel | How are the website and app doing? |
| `mobile_feature_usage` | month, feature, device | Which app features get used? |

## Folders

```
database/     SQL for the three databases
scripts/      builds the databases
extraction/   PostgreSQL to S3
glue/         Glue jobs, setup script, IAM policies
athena/       checks and business queries
dashboards/   dashboard plan
tests/        tests
docs/         setup, design and table notes
```

## Running it

You need PostgreSQL, Node.js, Python 3.10 or newer, the AWS CLI and an S3 bucket.
The full steps are in [docs/setup_guide.md](docs/setup_guide.md).

```powershell
Copy-Item .env.example .env        # fill in your settings
npm install
npm run migrate

python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt

python glue/scripts/manage_pipeline.py deploy
python extraction/src/extract.py
python glue/scripts/manage_pipeline.py run
```

Then run the files in `athena/` from the Athena console.

To try it without AWS (needs Java 17):

```bash
pip install -r requirements-dev.txt
python extraction/src/extract.py --output-dir lake
python glue/jobs/raw_to_silver.py --lake_root lake
python glue/jobs/silver_to_gold.py --lake_root lake
python tests/check_athena_sql.py lake
pytest
```

## Where it stands

The databases, the extraction, both Spark jobs and the SQL have been run on a
local machine. I have **not run it on AWS yet**, and the dashboards are not built.

## Cost

Glue is the main cost. Each full run starts two jobs and seven crawlers, and
crawlers are billed for at least 10 minutes each. Athena charges by the data it
scans, which is very small here. Nothing is scheduled, so nothing runs by itself.
Check the current prices for your region.

## Limits

- Core transactions and app transactions have no shared id, so they can't be matched.
- Deleted rows in the large tables are only noticed after a `--full` run.
- The cleaning job reads all old files every time, so it will get slower.
- No history of customer changes is kept.
- No scheduling or alerts.

## What I would add next

Scheduling with alerts, partitioned or Iceberg tables, customer history, and
Terraform for the AWS resources.
