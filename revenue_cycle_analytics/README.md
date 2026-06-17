# Revenue Cycle Analytics — dbt + DuckDB + Looker

A portfolio analytics-engineering project that models synthetic **healthcare claims** data
through **dbt**, runs it on a local **DuckDB** warehouse, and surfaces the results in
**Looker** (LookML model, view, and dashboard included). The theme — denial rates, claim
submission timeliness, payment turnaround, and collection rate — mirrors real revenue-cycle
KPIs used by payers and provider organizations.

> Built to demonstrate the modern analytics stack end to end: **SQL → dbt models → tests →
> BI layer → version control.** No cloud warehouse required; everything runs locally.

---

## Architecture

```
seeds/ (raw CSVs)            models/staging/        models/intermediate/      models/marts/
─────────────────           ───────────────        ────────────────────      ────────────
raw_claims          ─┐      stg_claims         ┐                            ┌ fct_claims
raw_members          ├──▶   stg_members        ├──▶  int_claims_enriched ──▶├ agg_revenue_cycle_monthly
raw_providers        │      stg_providers      │     (joins + metrics)      └ agg_denials_by_reason
raw_denial_reasons  ─┘      stg_denial_reasons ┘                                     │
                                                                                     ▼
                                                                          Looker (LookML)
                                                                          explore + dashboard
```

- **Staging** — one model per source: type-casting, renaming, light cleaning. Materialized as views.
- **Intermediate** — `int_claims_enriched` joins claims to members, providers, and denial reasons,
  and derives the revenue-cycle metrics (days-to-submission, days-to-payment, status flags).
- **Marts** — analytics-ready tables:
  - `fct_claims` — claim-grain fact table (the Looker explore sits here)
  - `agg_revenue_cycle_monthly` — monthly KPI summary (denial rate, days-to-payment, collection rate)
  - `agg_denials_by_reason` — denial counts and dollar impact by reason/category
- **Tests** — uniqueness, not-null, accepted-values, and relationship tests (14 total) defined in the `_*.yml` files.

## Data

Synthetic and generated deterministically by `generate_data.py` (seed = 42): 4,000 claims,
600 members (with plan type + risk-adjustment score), 80 providers across 8 specialties, and
8 standard denial reason codes (e.g., CO-16, CO-29, CO-97). No real PHI.

## How to run

```bash
pip install dbt-duckdb
python generate_data.py            # regenerate the seed CSVs (optional; already included)

export DBT_PROFILES_DIR=$(pwd)     # use the bundled profiles.yml
dbt seed                           # load raw CSVs into DuckDB
dbt run                            # build staging -> intermediate -> marts
dbt test                           # run data-quality tests
dbt docs generate && dbt docs serve   # browse lineage + documentation
```

Results land in `claims.duckdb`. Query any mart directly, e.g.:

```sql
select * from agg_revenue_cycle_monthly order by service_month_start;
```

## Looker layer

The `looker/` folder contains a deployable LookML project:

- `revenue_cycle.model.lkml` — connection + `fct_claims` explore
- `views/fct_claims.view.lkml` — dimensions, dimension groups, and measures including
  ratio metrics (`denial_rate`, `first_pass_acceptance_rate`, `collection_rate`)
- `dashboards/revenue_cycle.dashboard.lkml` — a four-tile **Revenue Cycle Overview** dashboard

To deploy: point a Looker connection named `claims_warehouse` at the warehouse, drop the
`looker/` contents into a LookML project, and validate. `dashboard_preview.png` shows the
rendered output.

> **Looker Studio (free) alternative:** export any mart to CSV/Google Sheet
> (`copy agg_revenue_cycle_monthly to 'monthly.csv' (header)`) and connect it as a data source
> — the same four tiles rebuild in minutes.

## Key findings (from the synthetic data)

- Overall denial rate ≈ **21%** of adjudicated claims; **Administrative** (missing-information,
  CO-16) is the single largest driver, followed by Bundling and Medical Necessity.
- Average **days-to-payment ≈ 32**; collection rate ≈ **42%** of billed.
- Timely-filing denials concentrate in the late-submission cohort — an actionable,
  process-fixable category.

## Skills demonstrated

`SQL` · `dbt` (sources, staging/intermediate/marts layering, tests, docs) · `data modeling` ·
`Looker / LookML` · `DuckDB` · `Git` · revenue-cycle / healthcare-claims domain.
