-- CTAS example: save an aggregate as a new Parquet table.
-- Athena fails if the target folder already has files. To rebuild it:
--   DROP TABLE bankflow_gold.monthly_channel_volume;
--   aws s3 rm s3://bankflow-analytics/curated/monthly_channel_volume/ --recursive

CREATE TABLE bankflow_gold.monthly_channel_volume
WITH (
    format = 'PARQUET',
    write_compression = 'SNAPPY',
    external_location = 's3://bankflow-analytics/curated/monthly_channel_volume/'
) AS
SELECT DATE_TRUNC('month', transaction_date) AS month,
       source_system, channel,
       SUM(transaction_count) AS transaction_count
FROM bankflow_gold.daily_transaction_summary
GROUP BY 1, 2, 3;
