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
  - `target: { project, dataset, table }` — the destination table.
  - `params` — free-form: whatever's in there is injected verbatim into the SQL's Jinja
    params, on top of `project`/`dataset`/`table`. Nothing is derived automatically — this
    flow names its own raw staging table here (`params.raw`), there's no platform magic.
  - flow.json itself is a **Jinja template**: `{{ env }}` is usable anywhere in it (see the
    `target.project` and `params.raw` values below) — not wired to a real multi-environment
    pipeline yet, it always resolves to `"dev"`.
- **`transform.sql`** — `INSERT INTO \`{{ params.project }}.{{ params.dataset }}.{{ params.table }}\`
  SELECT … FROM \`{{ params.raw }}_*\``: the destination and the raw staging base both come
  from flow.json; the SQL only adds the standard BigQuery date-shard wildcard (`_*`) itself.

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
