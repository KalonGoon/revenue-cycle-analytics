with source as (
    select * from {{ ref('raw_providers') }}
)

select
    provider_id,
    specialty,
    provider_state
from source
