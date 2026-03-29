with source as (
    select * from {{ ref('order_items') }}
)

select
    item_id,
    order_id,
    product_id,
    quantity,
    unit_price::numeric(10,2) as unit_price,
    (quantity * unit_price)::numeric(10,2) as line_total
from source
