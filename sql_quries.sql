create table customers(
	customer_id INT NOT NULL,
	signup_date date,
	country text,
	plan text
);

create table subs (
	customer_id INT NOT NULL,
	start_date date,
	end_date date,
	monthly_price numeric(12,2)
);

create table payments (
	payment_date date NOT NULL,
	customer_id int,
	amount numeric(12,2)
);

-- How much money did we make each month?

select extract(month from payment_date) as mnth,
sum(amount) as mrr
from payments
group by extract(month from payment_date)
order by mnth;

-- How much money did we make each year?

select extract(year from payment_date) as years,
sum(amount) as yrr
from payments
group by extract(year from payment_date)
order by years;

-- How many customers are still paying?

select count(distinct customer_id) as active_customers
from subs
where end_date is null;

-- How many customers are finished plan?

select count(distinct customer_id) as inactive_customers
from subs
where end_date is not null;

-- Which plan makes the most money?

select c.plan, sum(p.amount) as amnt
from customers c
join payments p
on c.customer_id = p.customer_id
group by c.plan
order by amnt desc;

-- How fast are we growing?
select date_trunc('month',signup_date) as mnth,
count(*) as new_customer
from customers
group by date_trunc('month',signup_date)
order by mnth;


-- Which signup months produced customers who later churned

select extract(month from start_date) as dates,
count(distinct customer_id) as customers_left
from subs
where end_date is not null
group by extract(month from start_date)
order by dates;

-- How many customers left each month?

select date_trunc('month',end_date) as churn_month,
count(distinct customer_id) as customer_left
from subs
where end_date is not null
group by date_trunc('month',end_date)
order by churn_month;


-- How many customers left each year?

select date_trunc('year',end_date) as churn_year,
count(distinct customer_id) as churned_customer
from subs
where end_date is not null
group by date_trunc('year',end_date)
order by churn_year;

-- What % of customers quit?

WITH churned_customers AS (
    -- Customers who ended their subscription each month
    SELECT
        DATE_TRUNC('month', end_date) AS month,
        COUNT(DISTINCT customer_id) AS churned_customers
    FROM subs
    WHERE end_date IS NOT NULL
    GROUP BY 1
),

active_customers AS (
    -- Customers active during each month
    SELECT
        month,
        COUNT(DISTINCT customer_id) AS active_customers
    FROM (
        SELECT
            customer_id,
            generate_series(
                DATE_TRUNC('month', start_date),
                DATE_TRUNC('month', COALESCE(end_date, CURRENT_DATE)),
                INTERVAL '1 month'
            ) AS month
        FROM subs
    ) s
    GROUP BY month
)

SELECT
    a.month,
    a.active_customers,
    COALESCE(c.churned_customers, 0) AS churned_customers,
    ROUND(
        COALESCE(c.churned_customers, 0)::numeric * 100
        / a.active_customers,
        2
    ) AS churn_rate_percent
FROM active_customers a
LEFT JOIN churned_customers c
    ON a.month = c.month
ORDER BY a.month;

-- What would a CEO want to see in 30 seconds?

delete from customers
where plan is null;

-- dashboard materialized views
-- KPIs
-- 
