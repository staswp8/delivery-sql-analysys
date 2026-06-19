select * from bootcamp_schema.order_table ot 


--1
select platform, count(order_number) as orders_cnt
from bootcamp_schema.order_table 
group by platform
order by orders_cnt desc
limit 3 

--2
with prep as(
select branch, count(*) as cnt
from bootcamp_schema.order_table
group by branch 
order by 2 desc 
limit 5
),
asd as(
select branch, avg(order_rating) as avg_rating
from bootcamp_schema.order_table 
group by branch
order by avg_rating desc)
select asd.branch, asd.avg_rating, prep.cnt
from prep 
join asd 
on asd.branch=prep.branch

--3
--Укажите % заказов, доставленных с опозданием для топ-10 филиалов по объему заказов 
WITH prep AS (select 
    branch, 
    count(*) AS total_orders,
    sum (CASE WHEN delay_minutes > 0 THEN 1 ELSE 0 END) AS delayed_orders,
    DENSE_RANK() over(ORDER BY count(*) desc) AS rn 
from bootcamp_schema.order_table
GROUP BY branch 
ORDER BY 2 DESC)
SELECT 
    sum(total_orders), 
    sum(delayed_orders),   
    round(sum(delayed_orders) / sum(total_orders) * 100) 
FROM prep 
WHERE rn<=10

--4
--Выясните в какое время суток курьеры больше всего опаздывают: 
--утром (5:00-10:59) днем (11:00-16:59) вечером (17:00-00:59).

WITH prep AS (select 
    CASE 
        WHEN specified_delivery_time BETWEEN '05:00:00' AND '10:59:00' THEN 'Утро'
        WHEN specified_delivery_time BETWEEN '11:00:00' AND '16:59:00' THEN 'День'
        WHEN (specified_delivery_time BETWEEN '17:00:00' AND '23:59:00')
                OR
            (specified_delivery_time BETWEEN '00:00:00' AND '00:59:00')
        THEN 'Вечер'
    ELSE 'Ночь'
    END AS daily_group,
    delay_minutes 
FROM bootcamp_schema.order_table ot )
select 
    daily_group,
    sum (CASE WHEN delay_minutes > 0 THEN 1 ELSE 0 END) AS delayed_orders
from prep
GROUP BY daily_group

-