with order_items as (
    select
        oi.*,
        o.status
    from {{ ref('stg_order_items') }} oi
    join {{ ref('stg_orders') }} o on oi.order_id = o.order_id
    where o.status != 'cancelled'
),

products as (
    select * from {{ ref('stg_products') }}
)

select
    p.product_id,
    p.product_name,
    p.category,
    p.price as current_price,
    count(distinct oi.order_id) as order_count,
    sum(oi.quantity) as total_quantity_sold,
    sum(oi.line_total)::numeric(10,2) as total_revenue
from products p
left join order_items oi on p.product_id = oi.product_id
group by p.product_id, p.product_name, p.category, p.price
order by total_revenue desc nulls last
