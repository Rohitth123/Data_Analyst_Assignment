-- 1) Revenue from each sales channel
SELECT sales_channel, SUM(amount) AS total_revenue
FROM clinic_sales
GROUP BY sales_channel;

-- 2) Top 10 valuable customers
SELECT uid, SUM(amount) AS total_amount
FROM clinic_sales
GROUP BY uid
ORDER BY total_amount DESC
LIMIT 10;

-- 3) Month-wise revenue, expense, profit, status
WITH revenue AS (
    SELECT DATE_FORMAT(datetime, '%Y-%m') AS month, SUM(amount) AS rev
    FROM clinic_sales
    GROUP BY month
),
expense AS (
    SELECT DATE_FORMAT(datetime, '%Y-%m') AS month, SUM(amount) AS exp
    FROM expenses
    GROUP BY month
)
SELECT r.month, r.rev AS revenue, e.exp AS expense,
       (r.rev - e.exp) AS profit,
       CASE WHEN (r.rev - e.exp) > 0 THEN 'Profitable'
            ELSE 'Not Profitable'
       END AS status
FROM revenue r
LEFT JOIN expense e ON r.month = e.month;

-- 4) Most profitable clinic per city (for the month of September 2021)
WITH profits AS (
    SELECT cs.cid, c.city,
           SUM(cs.amount) AS revenue,
           (SELECT SUM(amount) FROM expenses e WHERE e.cid = cs.cid AND MONTH(e.datetime)=9) AS expense
    FROM clinic_sales cs
    JOIN clinics c ON cs.cid = c.cid
    WHERE MONTH(cs.datetime) = 9
    GROUP BY cs.cid, c.city
)
SELECT city, cid, (revenue - expense) AS profit
FROM profits
ORDER BY city, profit DESC;

-- 5) Second least profitable clinic per state (September 2021)
WITH profits AS (
    SELECT cs.cid, c.state,
           SUM(cs.amount) AS revenue,
           (SELECT SUM(amount) FROM expenses e WHERE e.cid = cs.cid AND MONTH(e.datetime)=9) AS expense
    FROM clinic_sales cs
    JOIN clinics c ON cs.cid = c.cid
    WHERE MONTH(cs.datetime) = 9
    GROUP BY cs.cid, c.state
),
ranked AS (
    SELECT *, DENSE_RANK() OVER (PARTITION BY state ORDER BY (revenue - expense) ASC) AS rnk
    FROM profits
)
SELECT state, cid, (revenue - expense) AS profit
FROM ranked
WHERE rnk = 2;
