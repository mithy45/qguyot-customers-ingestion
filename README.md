# customers-ingestion

An example **ingestion leaf repo**. It holds only the *use case* — no CI/CD, no
orchestration, no deployment code. Because its name ends in `-ingestion`, it inherits the
whole ingestion pipeline (test → build → deploy to Cloud Composer) from the central
[qguyot-data-cicd](https://github.com/mithy45/qguyot-data-cicd).

Companion to the write-up:
**[One central CI/CD for a fleet of repos](https://mithy45.github.io/qguyot-personal-site/blog/central-cicd-multi-repo/)**.

## What the developer writes — and nothing else

- **`flow.json`** — the ingestion contract:
  - `bucket` + `glob` — where to read. A **glob** (`*` wildcards), not a regex: Cloud
    Storage and BigQuery match a wildcard in the source URI natively.
  - `file_format` — so the load is typed correctly (`NEWLINE_DELIMITED_JSON` here).
  - `project` + `dataset` + `table` — the **target** table. The matched files land raw in a
    date-sharded staging table derived from it (`<project>.<dataset>.<table>_raw_YYYYMMDD`),
    and the transform writes the target.
- **`transform.sql`** — one `INSERT INTO \`{{ params.project }}.{{ params.dataset }}.{{ params.table }}\`
  SELECT … FROM \`{{ params.raw }}\``: the platform injects the target (project/dataset/table)
  and the fully-resolved raw staging source, so the destination and the date-sharded suffix
  are never hard-coded — flow.json is the only place the exact table name lives.

That's it. The DAG that orchestrates *load → transform*, the tests, the build and the
Composer deployment are all provided by the central pipeline, generated from the repo type.

## The entire CI/CD of this repo

```yaml
# .github/workflows/pipeline.yml
jobs:
  run:
    uses: mithy45/qguyot-data-cicd/.github/workflows/ingestion.yml@main
    secrets: inherit
```

> Example configuration + query, written from scratch to illustrate the approach.
