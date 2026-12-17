
-- how to give recommendation to the sales expert to the sales team 
-- with CTE 



WITH stages AS (
    SELECT
        COUNT(DISTINCT CASE WHEN event_type = 'page_view' THEN user_id END) AS stage_1_views,
        COUNT(DISTINCT CASE WHEN event_type = 'add_to_cart' THEN user_id END) AS stage_2_cart,
        COUNT(DISTINCT CASE WHEN event_type = 'checkout_start' THEN user_id END) AS stage_3_checkout,
        COUNT(DISTINCT CASE WHEN event_type = 'payment_info' THEN user_id END) AS stage_4_payment,
        COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_id END) AS stage_5_purchase

    FROM `n8nproject-516115.sql_parctice.sql`
    
)
SELECT * 
FROM stages  



-- conversional rage through the funnel 
WITH stages AS (
    SELECT
        COUNT(DISTINCT CASE WHEN event_type = 'page_view' THEN user_id END) AS stage_1_views,
        COUNT(DISTINCT CASE WHEN event_type = 'add_to_cart' THEN user_id END) AS stage_2_cart,
        COUNT(DISTINCT CASE WHEN event_type = 'checkout_start' THEN user_id END) AS stage_3_checkout,
        COUNT(DISTINCT CASE WHEN event_type = 'payment_info' THEN user_id END) AS stage_4_payment,
        COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_id END) AS stage_5_purchase
    FROM `n8nproject-516115.sql_parctice.sql`
)
SELECT 
stage_1_views,
stage_2_cart,
round(stage_2_cart * 100 / stage_1_views) AS view_to_cart_rate ,

stage_3_checkout,
round(stage_3_checkout * 100 / stage_2_cart) AS cart_to_checkout_rate ,


stage_4_payment,
round(stage_4_payment * 100 / stage_3_checkout) AS checkout_to_payment_rate,

stage_5_purchase,
round(stage_5_purchase * 100 / stage_4_payment) AS payment_to_purchase_rate,

round(stage_5_purchase * 100 / stage_1_views) AS overall_conversion_rate,



FROM stages;
   


-- funnely by source 
with source_funnel as (
select 
traffic_source, 

        COUNT(DISTINCT CASE WHEN event_type = 'page_view' THEN user_id END) AS views,
        COUNT(DISTINCT CASE WHEN event_type = 'add_to_cart' THEN user_id END) AS cart,
        COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_id END) AS purchase
    FROM `n8nproject-516115.sql_parctice.sql`
    group by traffic_source 
)
select 
 traffic_source,
 views,
 cart,
 purchase,
  round(cart * 100 / views) as cart_conversion_rate,
  round(purchase * 100 / views) as purchase_conversion_rate,
  round(purchase * 100 / cart) as car_to_purchase_conversion_rate,

from source_funnel 
order by purchase desc 




-- time to conversion analysis 
with user_journey as (
select 
user_id, 

    min( CASE WHEN event_type = 'page_view' THEN event_date END) AS view_time,
    min( CASE WHEN event_type = 'add_to_cart' THEN event_date END) AS cart_time,
    min( CASE WHEN event_type = 'purchase' THEN event_date END) AS purchase_time
    FROM `n8nproject-516115.sql_parctice.sql`
    group by user_id 
    having min( CASE WHEN event_type = 'purchase' THEN event_date END) is not null

)
select 
 count(*) as converted_users,
 round(avg(timestamp_diff(cart_time, view_time, MINUTE)),2) as avg_view_to_chart_minutes,
 round(avg(timestamp_diff(purchase_time, cart_time, MINUTE)),2) as avg_cart_to_purchase_minutes,
  round(avg(timestamp_diff(purchase_time, view_time, MINUTE)),2) as avg_total_journey_minutes,
from user_journey 



--- revenue funnel analysis 
with funnel_revenue as (
select 


 count(distinct CASE WHEN event_type = 'page_view' THEN user_id END) AS total_visitors,
  count(distinct CASE WHEN event_type = 'purchase' THEN user_id END) AS total_buyers, 
  sum( CASE WHEN event_type = 'purchase' THEN amount END) AS total_revenue,
  count(case when event_type = 'purchase' then 1 end  ) as total_orders,
    FROM `n8nproject-516115.sql_parctice.sql`
)
select 
 total_visitors,
 total_buyers, 
 total_orders,
 round(total_revenue /  total_orders,2) as avg_order_value,
 round(total_revenue/ total_buyers,2) as revenue_per_buyer ,
 round(total_revenue / total_visitors,2) as revenue_per_visitors,

from funnel_revenue 




SELECT
  traffic_source,
  COUNT(*) AS orders,
  ROUND(SUM(amount), 2) AS revenue,
  ROUND(AVG(amount), 2) AS avg_order_value
FROM `n8nproject-516115.sql_parctice.sql`
WHERE event_type = 'purchase'
GROUP BY traffic_source
ORDER BY revenue DESC;