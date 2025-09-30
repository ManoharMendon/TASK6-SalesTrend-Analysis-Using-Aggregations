create database sales_orders;
use sales_orders;


select count(*) from sales1;


SELECT
    EXTRACT(YEAR FROM STR_TO_DATE(TRIM(`Order Date`), '%m/%d/%Y')) AS year,
    EXTRACT(MONTH FROM STR_TO_DATE(TRIM(`Order Date`), '%m/%d/%Y')) AS month,
    SUM(`Quantity Ordered` * `Price Each`) AS monthly_revenue,
    COUNT(DISTINCT `Order ID`) AS monthly_orders
FROM sales1
WHERE `Order Date` IS NOT NULL
  AND STR_TO_DATE(TRIM(`Order Date`), '%m/%d/%Y') IS NOT NULL
GROUP BY year, month
ORDER BY year, month;



SELECT
    EXTRACT(YEAR FROM STR_TO_DATE(TRIM(`Order Date`), '%m/%d/%Y')) AS year,
    EXTRACT(MONTH FROM STR_TO_DATE(TRIM(`Order Date`), '%m/%d/%Y')) AS month,
    SUM(`Quantity Ordered` * `Price Each`) AS monthly_revenue,
    COUNT(DISTINCT `Order ID`) AS monthly_orders
FROM sales1
WHERE STR_TO_DATE(TRIM(`Order Date`), '%m/%d/%Y') BETWEEN '2019-01-01' AND '2019-01-09'
GROUP BY year, month
ORDER BY year, month;



SELECT
    EXTRACT(YEAR FROM STR_TO_DATE(TRIM(`Order Date`), '%m/%d/%Y')) AS year,
    EXTRACT(MONTH FROM STR_TO_DATE(TRIM(`Order Date`), '%m/%d/%Y')) AS month,
    `Categorie`,
    SUM(`Quantity Ordered` * `Price Each`) AS monthly_revenue,
    COUNT(DISTINCT `Order ID`) AS monthly_orders
FROM sales1
WHERE STR_TO_DATE(TRIM(`Order Date`), '%m/%d/%Y') BETWEEN '2019-01-01' AND '2019-12-31'
GROUP BY year, month, `Categorie`
ORDER BY year, month, `Categorie`;



SELECT
    EXTRACT(YEAR FROM STR_TO_DATE(TRIM(`Order Date`), '%m/%d/%Y')) AS year,
    EXTRACT(MONTH FROM STR_TO_DATE(TRIM(`Order Date`), '%m/%d/%Y')) AS month,
    `Categorie`,
    TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(`Purchase Address`, ',', -2), ',', 1)) AS city,
    SUM(`Quantity Ordered` * `Price Each`) AS monthly_revenue,
    COUNT(DISTINCT `Order ID`) AS monthly_orders
FROM sales1
WHERE STR_TO_DATE(TRIM(`Order Date`), '%m/%d/%Y') BETWEEN '2019-01-01' AND '2019-12-31'
GROUP BY year, month, `Categorie`, city
ORDER BY year, month, `Categorie`, city;



CREATE TABLE monthly_summary (
    year INT,
    month INT,
    monthly_revenue DOUBLE DEFAULT 0,
    monthly_orders INT DEFAULT 0,
    PRIMARY KEY (year, month)
);



DELIMITER $$ 

CREATE TRIGGER after_order_insert
AFTER INSERT ON sales1
FOR EACH ROW
BEGIN
    DECLARE order_year INT;
    DECLARE order_month INT;
    
    -- Extract year and month from the new order
    SET order_year = EXTRACT(YEAR FROM STR_TO_DATE(TRIM(NEW.`Order Date`), '%m/%d/%Y'));
    SET order_month = EXTRACT(MONTH FROM STR_TO_DATE(TRIM(NEW.`Order Date`), '%m/%d/%Y'));
    
    -- If month-year exists, update revenue and order count
    IF EXISTS (SELECT 1 FROM monthly_summary WHERE year = order_year AND month = order_month) THEN
        UPDATE monthly_summary
        SET monthly_revenue = monthly_revenue + (NEW.`Quantity Ordered` * NEW.`Price Each`),
            monthly_orders = monthly_orders + 1
        WHERE year = order_year AND month = order_month;
    ELSE
        -- If not exists, insert new row
        INSERT INTO monthly_summary(year, month, monthly_revenue, monthly_orders)
        VALUES (order_year, order_month, NEW.`Quantity Ordered` * NEW.`Price Each`, 1);
    END IF;
END $$

DELIMITER ;

