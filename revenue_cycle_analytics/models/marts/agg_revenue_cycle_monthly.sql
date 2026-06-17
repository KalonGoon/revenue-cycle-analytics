-- Monthly revenue-cycle KPI summary (denial rate, days-to-payment, collection rate).
with claims as (
    select * from {{ ref('int_claims_enriched') }}
)

select
    service_month_start,

    count(*)                                   as total_claims,
    sum(is_adjudicated)                        as adjudicated_claims,
    sum(is_denied)                             as denied_claims,
    sum(is_paid)                               as paid_claims,
    sum(is_pending)                            as pending_claims,

    -- denial rate among adjudicated claims
    round(sum(is_denied) * 1.0
          / nullif(sum(is_adjudicated), 0), 4) as denial_rate,
    -- first-pass acceptance among adjudicated claims
    round(sum(is_paid) * 1.0
          / nullif(sum(is_adjudicated), 0), 4) as first_pass_acceptance_rate,

    round(avg(days_to_submission), 1)          as avg_days_to_submission,
    round(avg(days_to_payment), 1)             as avg_days_to_payment,

    round(sum(billed_amount), 2)               as total_billed,
    round(sum(coalesce(paid_amount, 0)), 2)    as total_paid,
    -- collection rate = paid / billed
    round(sum(coalesce(paid_amount, 0))
          / nullif(sum(billed_amount), 0), 4)  as collection_rate
from claims
group by 1
order by 1
