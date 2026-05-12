#TASK 1

#Напишите запрос SQL, выводящий одним числом количество уникальных пользователей в этой таблице в период с 2023-11-07 по 2023-11-15.
SELECT COUNT(DISTINCT user_id) 
FROM users WHERE date BETWEEN '2023-11-07' AND '2023-11-15';

#Определите пользователя, который за весь период посмотрел наибольшее количество объявлений. 

SELECT user_id, view_adverts FROM users
WHERE view_adverts = (
SELECT  MAX(view_adverts) FROM users);

#Определите день с наибольшим средним количеством просмотренных рекламных объявлений на пользователя, но учитывайте только дни с более чем 500 уникальными пользователями.

SELECT date, AVG(view_adverts)
FROM users 
GROUP by date 
HAVING COUNT(DISTINCT(user_id)) > 500
ORDER BY AVG(view_adverts) DESC
LIMIT 1;

#Напишите запрос возвращающий LT (продолжительность присутствия пользователя на сайте) по каждому пользователю. Отсортировать LT по убыванию.

SELECT user_id, TIMESTAMPDIFF(DAY, MIN(date), MAX(date) ) AS LT
FROM users
GROUP BY user_id
ORDER BY LT DESC;

#Для каждого пользователя подсчитайте среднее количество просмотренной рекламы за день, а затем выясните, у кого самый высокий средний показатель среди тех, кто был активен как минимум в 5 разных дней.

SELECT user_id, AVG(view_adverts), COUNT(DISTINCT(date)) 
FROM users
GROUP BY user_id
HAVING COUNT(DISTINCT(date)) > 5
ORDER BY AVG(view_adverts) DESC
LIMIT 1

#TASK 2
#Создайте новую базу данных mini_project. В этой базе данных будут 2 таблицы:

CREATE DATABASE mini_project;
CREATE TABLE T_TAB1 (
ID INT UNIQUE,
GOODS_TYPE VARCHAR(50),
QUANTITY INT,
AMOUNT INT,
SELLER_NAME VARCHAR(50)
);
INSERT INTO T_TAB1
(ID,GOODS_TYPE,QUANTITY,AMOUNT,SELLER_NAME)
VALUES 
(1 , 'MOBILE PHONE', 2 , 400000 , 'MIKE'),
(2 , 'KEYBOARD', 1 , 10000 , 'MIKE'),
(3 , 'MOBILE PHONE', 1 , 50000 , 'JANE'),
(4 ,'MONITOR' , 1 , 110000 , 'JOE'),
(5 , 'MONITOR', 2 , 80000 , 'JANE'),
(6 , 'MOBILE PHONE' , 1 , 130000 ,'JOE'),
(7 , 'MOBILE PHONE', 1 , 60000 , 'ANNA'),
(8 , 'PRINTER' , 1 , 90000 , 'ANNA'),
(9 , 'KEYBOARD', 2 , 10000 , 'ANNA'),
(10 , 'PRINTER', 1 , 80000 , 'MIKE');

CREATE TABLE T_TAB2 (
ID INT UNIQUE,
NAME VARCHAR(50),
SALARY INT,
AGE INT);
INSERT INTO T_TAB2
(ID , NAME , SALARY , AGE)
VALUES 
(1 , 'ANNA' , 110000 , 27),
(2 , 'JANE' , 80000 , 25),
(3 , 'MIKE' , 120000 , 25),
(4 , 'JOE' , 70000 , 24),
(5 , 'RITA' , 120000 , 29);

#Напишите запрос, который вернёт список уникальных категорий товаров (GOODS_TYPE). Какое количество уникальных категорий товаров вернёт запрос?
SELECT DISTINCT(GOODS_TYPE) FROM T_TAB1;
SELECT COUNT(DISTINCT(GOODS_TYPE)) FROM T_TAB1;
#4

#Напишите запрос, который вернет суммарное количество и суммарную стоимость проданных мобильных телефонов. Какое суммарное количество и суммарную стоимость вернул запрос?
SELECT SUM(quantity), SUM(amount) 
FROM t_tab1
WHERE GOODS_TYPE = 'MOBILE PHONE';
#5, 640000

#Напишите запрос, который вернёт список сотрудников с заработной платой > 100000. Какое кол-во сотрудников вернул запрос?
SELECT * FROM t_tab2
WHERE SALARY > 100000;
#3

#Напишите запрос, который вернёт минимальный и максимальный возраст сотрудников, а также минимальную и максимальную заработную плату.
SELECT MIN(age) AS min_age, MAX(age) AS max_age, MIN(salary) AS min_salary, MAX(salary) AS max_salary 
FROM t_tab2;

#Напишите запрос, который вернёт среднее количество проданных клавиатур и принтеров.
SELECT goods_type, AVG(quantity) 
FROM t_tab1
WHERE goods_type = 'KEYBOARD' OR goods_type = 'PRINTER'
GROUP BY goods_type;

#Напишите запрос, который вернёт имя сотрудника и суммарную стоимость проданных им товаров.
SELECT e.NAME, IFNULL(SUM(s.amount),0) AS sum_amount
FROM t_tab2 e
LEFT JOIN t_tab1 s
ON s.SELLER_NAME = e.NAME
GROUP BY e.NAME;

#Напишите запрос, который вернёт имя сотрудника, тип товара, кол-во товара, стоимость товара, заработную плату и возраст сотрудника MIKE.
SELECT e.NAME, s.GOODS_TYPE, s.QUANTITY, s.AMOUNT, e.SALARY, e.AGE 
FROM t_tab1 s
JOIN t_tab2 e
ON s.SELLER_NAME = e.NAME
WHERE e.NAME = 'MIKE';

#Напишите запрос, который вернёт имя и возраст сотрудника, который ничего не продал. Сколько таких сотрудников?
SELECT NAME, AGE
FROM t_tab2 e WHERE NAME NOT IN (SELECT SELLER_NAME FROM t_tab1);
#1

#Напишите запрос, который вернёт имя сотрудника и его заработную плату с возрастом меньше 26 лет? Какое количество строк вернул запрос?
SELECT NAME, SALARY 
FROM t_tab2
WHERE AGE < '26';
#3

#Сколько строк вернёт следующий запрос:
SELECT * FROM T_TAB1 t
JOIN T_TAB2 t2 
ON t2.name = t.seller_name
WHERE t2.name = 'RITA';
#Запрос вернёт 0 строк, так как в таблице T_TAB1 отсутствуют записи с seller_name = 'RITA',.








