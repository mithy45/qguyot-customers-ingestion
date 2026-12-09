-- Transform the raw date-shards into the target table. The platform injects
-- project/dataset/table, so the destination is never hard-coded here.
INSERT INTO `{{ params.project }}.{{ params.dataset }}.{{ params.table }}` (id, email, country, ingested_date)
SELECT
  id,
  LOWER(email)                        AS email,
  UPPER(country_code)                 AS country,
  PARSE_DATE('%Y%m%d', _TABLE_SUFFIX) AS ingested_date
FROM `{{ params.raw }}`               -- the date-sharded raw staging, fully resolved by the platform
WHERE _TABLE_SUFFIX = @run_date       -- just today's shard
