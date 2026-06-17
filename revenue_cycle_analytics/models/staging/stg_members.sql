with source as (
    select * from {{ ref('raw_members') }}
)

select
    member_id,
    plan_type,
    cast(risk_score as double)       as risk_score,
    cast(enrollment_date as date)    as enrollment_date,
    state
from source
