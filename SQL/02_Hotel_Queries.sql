-- 1) Last booked room for every user
SELECT u.user_id, b.room_no
FROM users u
LEFT JOIN bookings b ON u.user_id = b.user_id
WHERE b.booking_date = (
    SELECT MAX(b2.booking_date) FROM bookings b2 WHERE b2.user_id = u.user_id
);

-- 2) Booking_id and total billing amount for bookings in November 2021
SELECT bc.booking_id,
       SUM(bc.item_quantity * i.item_rate) AS total_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
JOIN bookings b ON bc.booking_id = b.booking_id
WHERE MONTH(b.booking_date) = 11 AND YEAR(b.booking_date) = 2021
GROUP BY bc.booking_id;

-- 3) Bills in Oct 2021 with value > 1000
SELECT bc.bill_id,
       SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE MONTH(bc.bill_date) = 10 AND YEAR(bc.bill_date) = 2021
GROUP BY bc.bill_id
HAVING bill_amount > 1000;

-- 4) Most & least ordered item of each month (2021)
WITH monthly_items AS (
    SELECT
        DATE_FORMAT(bc.bill_date, '%Y-%m') AS month,
        bc.item_id,
        SUM(bc.item_quantity) AS qty
    FROM booking_commercials bc
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY month, bc.item_id
),
ranked AS (
    SELECT *,
        RANK() OVER (PARTITION BY month ORDER BY qty DESC) AS most_rank,
        RANK() OVER (PARTITION BY month ORDER BY qty ASC) AS least_rank
    FROM monthly_items
)
SELECT month, item_id, qty,
       CASE WHEN most_rank = 1 THEN 'Most Ordered'
            WHEN least_rank = 1 THEN 'Least Ordered'
       END AS category
FROM ranked
WHERE most_rank = 1 OR least_rank = 1;

-- 5) Customer with 2nd highest bill each month (2021)
WITH bill_values AS (
    SELECT
        b.user_id,
        DATE_FORMAT(bc.bill_date, '%Y-%m') AS month,
        SUM(bc.item_quantity * i.item_rate) AS bill_value
    FROM booking_commercials bc
    JOIN items i ON bc.item_id = i.item_id
    JOIN bookings b ON bc.booking_id = b.booking_id
    GROUP BY month, b.user_id
),
ranked AS (
    SELECT *,
        DENSE_RANK() OVER (PARTITION BY month ORDER BY bill_value DESC) AS bill_rank
    FROM bill_values
)
SELECT month, user_id, bill_value
FROM ranked
WHERE bill_rank = 2;
