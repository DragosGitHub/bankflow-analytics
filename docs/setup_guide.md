# Setup guide

Commands are for Windows PowerShell from the project root.

## 1. PostgreSQL and source data

Create a login that can create databases (in `psql` as an administrator):

```sql
CREATE ROLE banking_admin LOGIN CREATEDB PASSWORD 'choose-a-password';
```

```powershell
Copy-Item .env.example .env     # set DB_HOST, DB_USER, DB_PASSWORD
npm install
npm run migrate                 # expect 91/91 PASS
```

`npm run reset` drops and rebuilds the three databases. Run
`python extraction/src/extract.py --full` after a reset.

## 2. Python

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

## 3. Check the bucket for old files

If the bucket already has files in it, look first:

```powershell
aws s3 ls s3://bankflow-analytics/ --recursive
```

Old files under `raw/banking_cbs/` have a different schema and can break the new
job and crawler. If you do not need them, delete that folder. This cannot be undone.

```powershell
aws s3 rm s3://bankflow-analytics/raw/banking_cbs/ --recursive
```

## 4. IAM role for Glue

```powershell
aws iam create-role --role-name BankFlowGlueRole --assume-role-policy-document file://glue/iam/trust-policy.json
aws iam attach-role-policy --role-name BankFlowGlueRole --policy-arn arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole
aws iam put-role-policy --role-name BankFlowGlueRole --policy-name BankFlowLakeAccess --policy-document file://glue/iam/lake-access-policy.json
aws iam get-role --role-name BankFlowGlueRole --query Role.Arn --output text
```

Put the printed ARN in `.env` as `GLUE_ROLE_ARN`. If your account does not allow
creating roles, use an existing Glue role with the same access. Your own user
needs `iam:PassRole` on it. If you use another bucket, edit
`glue/iam/lake-access-policy.json` and the `s3://` path in
`athena/ddl/ctas_monthly_channel_volume.sql`.

## 5. Deploy and run

```powershell
python glue/scripts/manage_pipeline.py deploy
python extraction/src/extract.py
python glue/scripts/manage_pipeline.py run
```

`run` does: Bronze crawlers, Silver job, Silver crawlers, Gold job, Gold crawler.
It stops at the first failure. Job logs are in CloudWatch.

## 6. Athena

Set the result location to `s3://bankflow-analytics/athena-results/`, then run
the files in `athena/validation/`, `athena/queries/` and `athena/ddl/`, one
statement at a time.

## 7. Check the AWS run

| Check | Expected |
|---|---|
| Extraction log | `16 ok, 0 failed` |
| Glue console | 2 jobs succeeded, 7 crawlers succeeded |
| Athena tables | 16 in `bankflow_bronze`, 16 in `bankflow_silver`, 7 in `bankflow_gold` |
| `validate_gold.sql` | all `PASS` |

## Troubleshooting

| Problem | Check |
|---|---|
| `Cannot connect to ...` | PostgreSQL is running and `.env` is correct |
| `AccessDenied` from S3 or Glue | Your IAM permissions or an account Service Control Policy |
| `No full extract found` | Run `extract.py --full` |
| Crawler succeeded but no table | The S3 folder for that table is empty |
