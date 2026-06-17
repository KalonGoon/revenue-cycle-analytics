with source as (
    select * from {{ ref('raw_claims') }}
)

select
    claim_id,
    member_id,
    provider_id,
    payer_id,
    procedure_code,
    place_of_service,
    cast(service_date    as date)   as service_date,
    cast(submission_date as date)   as submission_date,
    try_cast(adjudication_date as date) as adjudication_date,
    try_cast(paid_date         as date) as paid_date,
    lower(claim_status)             as claim_status,
    nullif(denial_reason_code, '')  as denial_reason_code,
    cast(billed_amount as double)        as billed_amount,
    try_cast(allowed_amount as double)   as allowed_amount,
    try_cast(paid_amount as double)      as paid_amount
from source
