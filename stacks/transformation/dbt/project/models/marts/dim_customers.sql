with customers as (
    select * from {{ ref('stg_customers') }}
),

orders as (
    select * from {{ ref('fct_orders') }}
    where status != 'cancelled'
),

customer_metrics as (
    select
        customer_id,
        count(*) as total_orders,
        sum(total_amount) as total_spent,
        avg(total_amount)::numeric(10,2) as avg_order_value,
        min(order_date) as first_order_date,
        max(order_date) as last_order_date
    from orders
    group by customer_id
)

select
    c.customer_id,
    c.full_name,
    c.email,
    c.country,
    c.created_at,
    coalesce(m.total_orders, 0) as total_orders,
    coalesce(m.total_spent, 0) as total_spent,
    coalesce(m.avg_order_value, 0) as avg_order_value,
    m.first_order_date,
    m.last_order_date
from customers c
left join customer_metrics m on c.customer_id = m.customer_id
