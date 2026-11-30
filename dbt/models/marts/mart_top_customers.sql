-- Exercise 4: customers with the highest total spending (top 10).
with customer_sales as (
    select
        c.customer_id,
        c.customer_name,
        c.region,
        count(distinct f.order_id) as orders,
        sum(f.quantity)            as units_bought,
        sum(f.total_amount)        as total_spent
    from {{ ref('fact_sales') }}   f
    join {{ ref('dim_customer') }} c on f.customer_id = c.customer_id
    group by c.customer_id, c.customer_name, c.region
)

select
    rank() over (order by total_spent desc)       as spending_rank,
    customer_id,
    customer_name,
    region,
    orders,
    units_bought,
    total_spent,
    round(total_spent / orders, 2)                 as avg_order_value
from customer_sales
qualify spending_rank <= 10
order by spending_rank, customer_id
