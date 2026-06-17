with source as (
    select * from {{ ref('raw_denial_reasons') }}
)

select
    denial_reason_code,
    denial_reason_desc,
    denial_category
from source
