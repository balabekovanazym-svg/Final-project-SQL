CREATE DATABASE Customers_Transactions;
UPDATE customers_final SET Gender = NULL WHERE Gender = "";
UPDATE customers_final SET Age = NULL WHERE Age = "";
ALTER TABLE customers_final MODIFY AGE INT NULL;

SELECT * FROM customers_final;

CREATE TABLE Transactions
(date_new DATE,
Id_check INT,
ID_client INT,
Count_products DECIMAL(10,3),
Sum_payment DECIMAL(10,2));

LOAD DATA INFILE "C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\TRANSACTIONS_FINAL.csv"
INTO TABLE Transactions
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SHOW VARIABLES LIKE 'secure_file_priv';

SELECT * FROM base;

CREATE TEMPORARY TABLE base AS
SELECT 
t.date_new,
DATE_FORMAT(t.date_new, '%Y-%m') AS month,
t.Id_check,
t.Id_client,
t.Sum_payment,
c.Gender,
c.Age
FROM transactions t
LEFT JOIN customers_final c 
ON t.Id_client = c.Id_client;

CREATE TEMPORARY TABLE full_clients AS
SELECT Id_client
FROM base
GROUP BY Id_client
HAVING COUNT(DISTINCT month) = 12;

CREATE TEMPORARY TABLE checks AS
SELECT 
Id_check,
Id_client,
DATE_FORMAT(date_new, '%Y-%m') AS month,
SUM(Sum_payment) AS check_sum
FROM transactions
GROUP BY Id_check, Id_client, DATE_FORMAT(date_new, '%Y-%m');

CREATE TEMPORARY TABLE month_sum AS
SELECT 
    Id_client,
    DATE_FORMAT(date_new, '%Y-%m') AS month,
    SUM(Sum_payment) AS month_sum
FROM transactions
GROUP BY Id_client, DATE_FORMAT(date_new, '%Y-%m');

# TASK 1. список клиентов с непрерывной историей за год, то есть каждый месяц на регулярной основе без пропусков за указанный годовой период, 
#средний чек за период с 01.06.2015 по 01.06.2016, средняя сумма покупок за месяц, количество всех операций по клиенту за период:

SELECT 
    fc.Id_client,
    AVG(ch.check_sum) AS avg_check,
    COUNT(DISTINCT ch.Id_check) AS total_operations,
    AVG(ms.month_sum) AS avg_monthly_spend
FROM full_clients fc
JOIN checks ch 
    ON fc.Id_client = ch.Id_client
JOIN month_sum ms 
    ON fc.Id_client = ms.Id_client
GROUP BY fc.Id_client;

#TASK 2 a) средняя сумма чека в месяц:

SELECT 
    month,
    AVG(check_sum) AS avg_check
FROM (
    SELECT 
        Id_check,
        DATE_FORMAT(date_new, '%Y-%m') AS month,
        SUM(Sum_payment) AS check_sum
    FROM transactions
    GROUP BY Id_check, DATE_FORMAT(date_new, '%Y-%m')
) t
GROUP BY month;

#TASK 2 b) среднее количество операций в месяц:

SELECT 
    DATE_FORMAT(date_new, '%Y-%m') AS month,
    COUNT(DISTINCT Id_check) AS operations
FROM transactions
GROUP BY month;

#TASK 2 c) среднее количество клиентов, которые совершали операции:

SELECT 
    DATE_FORMAT(date_new, '%Y-%m') AS month,
    COUNT(DISTINCT Id_client) AS clients
FROM transactions
GROUP BY month;

#TASK 2 d) долю от общего количества операций за год и долю в месяц от общей суммы операций:

SET @total_ops = (SELECT COUNT(DISTINCT Id_check) FROM transactions);
SELECT 
    DATE_FORMAT(date_new, '%Y-%m') AS month,
    COUNT(DISTINCT Id_check) AS operations,
    COUNT(DISTINCT Id_check) / @total_ops AS share_operations
FROM transactions
GROUP BY month;
SET @total_sum = (SELECT SUM(Sum_payment) FROM transactions);
SELECT 
    DATE_FORMAT(date_new, '%Y-%m') AS month,
    SUM(Sum_payment) AS total_sum,
    SUM(Sum_payment) / @total_sum AS share_sum
FROM transactions
GROUP BY month;

#TASK 2 e) вывести % соотношение M/F/NA в каждом месяце с их долей затрат:

SELECT 
    month,
    Gender,
    clients,
    total_sum,
    total_sum / SUM(total_sum) OVER (PARTITION BY month) AS share_spend
FROM (
    SELECT 
        DATE_FORMAT(t.date_new, '%Y-%m') AS month,
        IFNULL(c.Gender, 'NA') AS Gender,
        COUNT(DISTINCT t.Id_client) AS clients,
        SUM(t.Sum_payment) AS total_sum
    FROM transactions t
    LEFT JOIN customers_final c 
        ON t.Id_client = c.Id_client
    GROUP BY month, IFNULL(c.Gender, 'NA')
) t;

#TASK 3. возрастные группы клиентов с шагом 10 лет и отдельно клиентов, у которых нет данной информации, с параметрами сумма и количество операций 
#за весь период, и поквартально - средние показатели и %.

SELECT 
    CASE 
        WHEN c.Age IS NULL THEN 'NA'
        WHEN c.Age BETWEEN 0 AND 9 THEN '0-9'
        WHEN c.Age BETWEEN 10 AND 19 THEN '10-19'
        WHEN c.Age BETWEEN 20 AND 29 THEN '20-29'
        WHEN c.Age BETWEEN 30 AND 39 THEN '30-39'
        WHEN c.Age BETWEEN 40 AND 49 THEN '40-49'
        WHEN c.Age BETWEEN 50 AND 59 THEN '50-59'
        WHEN c.Age BETWEEN 60 AND 69 THEN '60-69'
        ELSE '70+'
    END AS age_group,
    SUM(t.Sum_payment) AS total_sum,
    COUNT(DISTINCT t.Id_check) AS operations
FROM transactions t
LEFT JOIN customers_final c 
ON t.Id_client = c.Id_client
GROUP BY age_group;

SELECT 
    age_group,
    quarter,
    avg_sum,
    operations,
    avg_sum / SUM(avg_sum) OVER (PARTITION BY quarter) AS share_sum
FROM (
    SELECT 
        CASE 
            WHEN c.Age IS NULL THEN 'NA'
            WHEN c.Age BETWEEN 0 AND 9 THEN '0-9'
            WHEN c.Age BETWEEN 10 AND 19 THEN '10-19'
            WHEN c.Age BETWEEN 20 AND 29 THEN '20-29'
            WHEN c.Age BETWEEN 30 AND 39 THEN '30-39'
            WHEN c.Age BETWEEN 40 AND 49 THEN '40-49'
            WHEN c.Age BETWEEN 50 AND 59 THEN '50-59'
            WHEN c.Age BETWEEN 60 AND 69 THEN '60-69'
            ELSE '70+'
        END AS age_group,
        QUARTER(t.date_new) AS quarter,
        AVG(t.Sum_payment) AS avg_sum,
        COUNT(DISTINCT t.Id_check) AS operations
    FROM transactions t
    LEFT JOIN customers_final c 
    ON t.Id_client = c.Id_client
    GROUP BY age_group, QUARTER(t.date_new)
) t;