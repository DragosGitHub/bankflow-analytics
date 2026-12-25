# Design notes

## Choices

- **Athena, not Redshift.** Redshift was blocked on my account. Athena needs no
  server. The downside is that it is not a full warehouse: no indexes and no
  updating rows in place.
- **Python for extraction, not Glue.** The databases are on my machine and Glue
  can't reach them without extra network setup.
- **Glue jobs read S3 folders directly.** This way the same code also runs on a laptop.
- **One crawler path per table.** Table names stay predictable.
- **No partitions after the raw layer.** The biggest table has about 52,000 rows.

## Where things go in S3

| Path | What is there |
|---|---|
| `raw/<database>/<table>/ingest_date=.../run_id=.../` | rows as they were in the source |
| `processed/<database>/<table>/` | latest clean copy of each row |
| `processed/_rejected/` | rows that failed a check, with the reason |
| `curated/<table>/` | reporting tables |
| `control/` | where each table got to, and a log of each run |

Glue databases: `bankflow_bronze`, `bankflow_silver`, `bankflow_gold`.

## How extraction decides what to read

| Type | Tables | Reads |
|---|---|---|
| full | small or changing tables | everything |
| append | logins, sessions, app activity | only new ids |
| upsert | transactions and payments | new ids and rows updated in the last 7 days |

The sample data is all stamped with the time it was loaded, so for the first 7
days the upsert tables are read in full. The cleaning job removes the repeats.

## Checks

1. PostgreSQL constraints and the 91 checks (`npm run validate`).
2. The cleaning job: required fields, allowed values, positive amounts, and that
   an account really belongs to the customer on the row. It fails if more than
   5% of a table is rejected.
3. `athena/validation/validate_gold.sql` compares totals with the clean data.
