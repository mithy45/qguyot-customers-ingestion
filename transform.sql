-- Transform the raw date-shards into the target table. project/dataset/table and the raw
-- staging base (params.raw) both come from flow.json — nothing is derived by the platform.
INSERT INTO `{{ params.project }}.{{ params.dataset }}.{{ params.table }}` (id, email, country, ingested_date)
SELECT
  id,
  LOWER(email)                        AS email,
  UPPER(country_code)                 AS country,
  PARSE_DATE('%Y%m%d', _TABLE_SUFFIX) AS ingested_date
FROM `{{ params.raw }}_*`             -- wildcard over the raw staging's date shards
WHERE _TABLE_SUFFIX = @run_date       -- just today's shard
