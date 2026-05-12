SELECT r.name_ru AS Region,
CONCAT(p.last_name, ' ', p.first_name, ' ', p.second_name) AS Full_name,
CASE
	WHEN p.gender = 0 THEN 'Мужчина'
    WHEN p.gender = 1 THEN 'Женщина'
    ELSE 'Не указано'
END AS Gender,
COUNT(s.id) AS Nuber_of_services,
dt_reg AS date
FROM patients p
JOIN service s
ON p.code_service = s.code
JOIN region r 
ON p.id_region = r.id
WHERE dt_reg BETWEEN '2024-01-01' AND '2024-05-31'
GROUP BY Region, Full_name, Gender, date;

SELECT COUNT(*)
FROM table1 t1
JOIN table2 t2 
ON t1.IIN = t2.IIN;

SELECT IIN, COUNT(*)
FROM table1
GROUP BY IIN
HAVING COUNT(*) > 1;

SELECT IIN, COUNT(*)
FROM table2
GROUP BY IIN
HAVING COUNT(*) > 1;

SELECT IIN, birth_date,
TIMESTAMPDIFF(YEAR, birth_date, CURDATE()) AS Age
FROM table2
WHERE TIMESTAMPDIFF(YEAR, birth_date, CURDATE()) BETWEEN 30 and 70;