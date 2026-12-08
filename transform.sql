-- The only real logic this repo owns: read the raw date-shards and write the modelled
-- target table, transformations included. The platform runs this after loading the
-- matched files raw into crm_raw.customers_YYYYMMDD.
INSERT INTO `crm.customers` (id, email, country, ingested_date)
SELECT
  id,
  LOWER(email)                        AS email,
  UPPER(country_code)                 AS country,
  PARSE_DATE('%Y%m%d', _TABLE_SUFFIX) AS ingested_date
FROM `crm_raw.customers_*`            -- wildcard over the raw date-shards
WHERE _TABLE_SUFFIX = @run_date       -- just today's shard
