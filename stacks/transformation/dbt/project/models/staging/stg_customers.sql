with source as (
    select * from {{ ref('customers') }}
)

select
    customer_id,
    first_name,
    last_name,
    first_name || ' ' || last_name as full_name,
    email,
    country,
    created_at::timestamp as created_at
from source
