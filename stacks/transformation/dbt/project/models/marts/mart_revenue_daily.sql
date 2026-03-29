with orders as (
    select * from {{ ref('fct_orders') }}
    where status != 'cancelled'
)

select
    order_date as date_day,
    count(*) as order_count,
    sum(total_amount)::numeric(10,2) as revenue,
    avg(total_amount)::numeric(10,2) as avg_order_value,
    sum(item_count) as items_sold
from orders
group by order_date
order by order_date
