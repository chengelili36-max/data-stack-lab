with source as (
    select * from {{ ref('orders') }}
)

select
    order_id,
    customer_id,
    order_date::date as order_date,
    status,
    total_amount::numeric(10,2) as total_amount
from source
