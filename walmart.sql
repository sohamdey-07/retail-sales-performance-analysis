SELECT * FROM walmart;

-- 1. Business Overview

-- a. Total Revenue
SELECT
    ROUND(SUM(total), 2) AS total_revenue
FROM walmart;

-- b. Total Orders
SELECT
    COUNT(DISTINCT invoice_id) AS total_orders
FROM walmart;

-- c. Average Order value 
SELECT
    ROUND(AVG(total), 2) AS average_order_value
FROM walmart;

-- d. Total Quantity Sold
SELECT
    SUM(quantity) AS total_quantity_sold
FROM walmart;

-- e. Average Customer Rating 
SELECT 
	AVG(rating) AS avg_customer_rating
FROM walmart;

-- 2. Branch Performance 

-- a. Which Branch generates the highest revenue?
SELECT 
      branch, 
      ROUND(SUM(total),2) AS total_revenue
FROM walmart
GROUP BY branch
ORDER BY total_revenue DESC
LIMIT 1;

-- b. Revenue Contribution of each branch
SELECT
    branch,
    ROUND(SUM(total), 2) AS revenue,
    ROUND(
        (SUM(total) * 100.0) /
        (SELECT SUM(total) FROM walmart),
        2
    ) AS revenue_contribution_pct
FROM walmart
GROUP BY branch
ORDER BY revenue DESC;

-- c. Branch Ranking by Revenue
SELECT
    branch,
    ROUND(SUM(total), 2) AS revenue,
    RANK() OVER (
        ORDER BY SUM(total) DESC
    ) AS revenue_rank
FROM walmart
GROUP BY branch;

-- d. Branch Efficiency
SELECT
    branch,
    ROUND(SUM(total),2) AS revenue,
    COUNT(DISTINCT invoice_id) AS orders,
    ROUND(SUM(total)/COUNT(DISTINCT invoice_id),2) AS avg_order_value,
    ROUND(AVG(rating),2) AS avg_rating
FROM walmart
GROUP BY branch
ORDER BY revenue DESC;

-- 3. City Performance

-- a. Which city generates the highest revenue 
SELECT
    city,
    ROUND(SUM(total), 2) AS total_revenue
FROM walmart
GROUP BY city
ORDER BY total_revenue DESC;

-- b. Revenue Share by City
SELECT 
	city,
    ROUND(SUM(total),2) AS revenue,
    ROUND((SUM(total)*100/(SELECT SUM(total) FROM walmart)),2) AS revenue_share
FROM walmart
GROUP BY city
ORDER BY revenue_share DESC;
    
-- c. City Ranking by Revenue
SELECT
    city,
    ROUND(SUM(total), 2) AS revenue,
    RANK() OVER (
        ORDER BY SUM(total) DESC
    ) AS revenue_rank
FROM walmart
GROUP BY city;

-- d. Average Basket Size by City
SELECT
    city,
    ROUND(AVG(quantity), 2) AS average_basket_size
FROM walmart
GROUP BY city
ORDER BY average_basket_size DESC;

-- e. Most Profitable City
SELECT
    city,
    ROUND(SUM(profit_margin * total), 2) AS total_profit
FROM walmart
GROUP BY city
ORDER BY total_profit DESC;
    
-- 4. Product Category Analysis

-- a. Best Selling Category 
SELECT
    category,
    ROUND(SUM(total),2) AS revenue
FROM walmart
GROUP BY category
ORDER BY revenue DESC;

-- b. Most Profitable Category
SELECT
    category,
    ROUND(SUM(profit_margin*total),2) AS total_profit
FROM walmart
GROUP BY category
ORDER BY total_profit DESC;

-- c. Category Revenue Contribution
SELECT
    category,
    ROUND(SUM(total),2) AS revenue,
    ROUND(
        SUM(total)*100/
        (SELECT SUM(total) FROM walmart),
        2
    ) AS revenue_share
FROM walmart
GROUP BY category
ORDER BY revenue DESC;

-- 5. Payment Analysis

-- a. Payment Analysis 
SELECT
    payment_method,
    ROUND(SUM(total),2) AS revenue
FROM walmart
GROUP BY payment_method
ORDER BY revenue DESC;

-- b. Average Order Value by Payment Method
SELECT
    payment_method,
    ROUND(AVG(total),2) AS avg_order_value
FROM walmart
GROUP BY payment_method
ORDER BY avg_order_value DESC;

-- c. Customer Rating by Payment Method
SELECT
    payment_method,
    ROUND(AVG(rating),2) AS avg_rating
FROM walmart
GROUP BY payment_method
ORDER BY avg_rating DESC;

-- 6. Customer Behaviour 

-- a. Basket Size Classification
SELECT
CASE
    WHEN quantity<=3 THEN 'Small Basket'
    WHEN quantity<=6 THEN 'Medium Basket'
    ELSE 'Large Basket'
END AS basket_type,
COUNT(*) AS transactions,
ROUND(AVG(total),2) AS avg_bill
FROM walmart
GROUP BY basket_type;

-- b. High Value Orders
SELECT
invoice_id,
city,
category,
ROUND(total,2) AS total
FROM walmart
WHERE total>(
SELECT AVG(total)
FROM walmart)
ORDER BY total DESC;

-- 7. Time Analysis

-- a. Monthly Revenue
SELECT
    MONTH(date) AS month,
    ROUND(SUM(total),2) AS revenue
FROM walmart
GROUP BY month
ORDER BY month;

-- b. Weekday Sales
SELECT
    DAYNAME(date) AS weekday,
    ROUND(SUM(total),2) AS revenue
FROM walmart
GROUP BY weekday
ORDER BY revenue DESC;

-- c. Peak Sales Hours
SELECT
   HOUR(time) AS hour,
   ROUND(SUM(total),2) AS revenue
FROM walmart
GROUP BY hour
ORDER BY revenue DESC;

-- Advanced Window Functions

-- a. Running Revenue
SELECT
   date,
   ROUND(SUM(total),2) AS daily_sales,
   ROUND(
         SUM(SUM(total))
   OVER(
        ORDER BY date
          ),2) AS cumulative_sales
FROM walmart
GROUP BY date;

-- b. Daily Revenue Growth

WITH daily_sales AS(
  SELECT
     date,
     SUM(total) AS revenue
  FROM walmart
  GROUP BY date
)

SELECT
   date,
   revenue,
   LAG(revenue)
   OVER(ORDER BY date) AS previous_day,
   ROUND(
    (revenue-
      LAG(revenue)
   OVER(ORDER BY date))
   /
   LAG(revenue)
   OVER(ORDER BY date)
    *100,2) AS growth_pct
FROM daily_sales;

-- 9. Ranking

-- a. Best Category in Every City
WITH category_sales AS
(
SELECT
   city,
   category,
   SUM(total) revenue,
   ROW_NUMBER()
     OVER(
	     PARTITION BY city
         ORDER BY SUM(total) DESC
		) rn
FROM walmart
GROUP BY city,category
)

SELECT city, category, revenue
FROM category_sales
WHERE rn=1;

-- 10. Pareto Analysis

-- a. Revenue Contribution of Categories (Running %)
WITH category_sales AS(
    SELECT
       category,
       SUM(total) revenue
    FROM walmart
    GROUP BY category
)

SELECT
   category,
   revenue,
   ROUND(
         SUM(revenue)
		 OVER(ORDER BY revenue DESC)
         /
         SUM(revenue)
         OVER()
         *100,2
         ) cumulative_pct
FROM category_sales;

-- 11. Executive Query

-- a. Top 5 Highest Revenue Transactions
SELECT
   invoice_id,
   city,
   branch,
   category,
   payment_method,
   quantity,
   ROUND(total,2) AS revenue,
   RANK()
   OVER(
        ORDER BY total DESC
        ) AS revenue_rank
FROM walmart
LIMIT 5;