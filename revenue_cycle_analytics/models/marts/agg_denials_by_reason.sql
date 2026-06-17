-- Denial breakdown by reason and category, with dollar impact.
with denied as (
    select * from {{ ref('int_claims_enriched') }}
    where is_denied = 1
)

select
    denial_category,
    denial_reason_code,
    denial_reason_desc,
    count(*)                          as denied_claims,
    round(count(*) * 1.0
          / sum(count(*)) over (), 4) as pct_of_denials,
    round(sum(billed_amount), 2)      as billed_amount_denied
from denied
group by 1, 2, 3
order by denied_claims desc
