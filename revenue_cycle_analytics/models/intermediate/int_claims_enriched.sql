-- Enriches each claim with member, provider, and denial-reason attributes,
-- and derives the core revenue-cycle date/flag metrics used across the marts.

with claims as (
    select * from {{ ref('stg_claims') }}
),
members as (
    select * from {{ ref('stg_members') }}
),
providers as (
    select * from {{ ref('stg_providers') }}
),
denials as (
    select * from {{ ref('stg_denial_reasons') }}
)

select
    c.claim_id,
    c.member_id,
    c.provider_id,
    c.payer_id,
    c.procedure_code,
    c.place_of_service,
    c.claim_status,

    m.plan_type,
    m.risk_score,
    m.state            as member_state,
    p.specialty        as provider_specialty,

    c.denial_reason_code,
    d.denial_reason_desc,
    d.denial_category,

    c.service_date,
    c.submission_date,
    c.adjudication_date,
    c.paid_date,
    date_part('month', c.service_date) as service_month,
    date_trunc('month', c.service_date) as service_month_start,

    -- revenue-cycle timing metrics
    date_diff('day', c.service_date,    c.submission_date) as days_to_submission,
    date_diff('day', c.submission_date, c.paid_date)       as days_to_payment,

    -- status flags
    case when c.claim_status = 'denied'  then 1 else 0 end as is_denied,
    case when c.claim_status = 'paid'    then 1 else 0 end as is_paid,
    case when c.claim_status = 'pending' then 1 else 0 end as is_pending,
    -- adjudicated = decision reached (paid or denied)
    case when c.claim_status in ('paid','denied') then 1 else 0 end as is_adjudicated,

    c.billed_amount,
    c.allowed_amount,
    c.paid_amount
from claims c
left join members   m on c.member_id   = m.member_id
left join providers p on c.provider_id = p.provider_id
left join denials   d on c.denial_reason_code = d.denial_reason_code
