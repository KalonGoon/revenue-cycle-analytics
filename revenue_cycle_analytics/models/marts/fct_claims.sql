-- Grain: one row per claim. The analytics-ready fact table that LookML explores.
select * from {{ ref('int_claims_enriched') }}
