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
  - `target: { project, dataset, table }` — where `load_raw` itself writes (the
    `GCSToBigQueryOperator` destination). `table` is the raw staging's *base* name, no
    wildcard; the platform only appends the run's date to it.
  - `sql_params: { target, source }` — both `{ project, dataset, table }`, a separate dict
    injected into the SQL tasks **as-is**: nothing is derived or guessed by the platform.
    `source.table` carries the wildcard pattern (`customers_raw_*`) exactly as this flow
    wants it read — a different concern from `target` above, which the builder never touches.
  - flow.json itself is a **Jinja template**: `{{ env }}` is usable anywhere in it — not
    wired to a real multi-environment pipeline yet, it always resolves to `"dev"`.
- **`transform.sql`** — `INSERT INTO \`{{ params.target.project }}.{{ params.target.dataset }}.{{ params.target.table }}\`
  SELECT … FROM \`{{ params.source.project }}.{{ params.source.dataset }}.{{ params.source.table }}\``:
  both tables come straight from `sql_params`, verbatim.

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
