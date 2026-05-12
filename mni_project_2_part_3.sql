Выведите сколько пользователей добавили книгу 'Coraline', сколько пользователей прослушало больше 10%. 

SELECT COUNT(c.id) 
FROM audiobooks b
JOIN audio_cards c
ON b.uuid = c.audiobook_uuid
WHERE b.title = 'Coraline';

SELECT COUNT(DISTINCT(user_id))
FROM listenings l
JOIN audiobooks b
ON b.uuid = l.audiobook_uuid
WHERE l.position_to > b.duration * 0.1
AND b.title = 'Coraline';

По каждой операционной системе и названию книги выведите количество пользователей, 
сумму прослушивания в часах, не учитывая тестовые прослушивания. 

SELECT l.os_name, b.title, COUNT(DISTINCT l.user_id) AS users_cnt, SUM(EXTRACT(EPOCH FROM (l.finished_at - l.started_at))) / 3600 AS listening_hours
FROM listenings l
JOIN audiobooks b
ON b.uuid = l.audiobook_uuid
WHERE l.is_test = 0
GROUP BY l.os_name, b.title;

Найдите книгу, которую слушает больше всего людей. 

SELECT title FROM audiobooks WHERE uuid = (
SELECT audiobook_uuid FROM listenings 
GROUP BY audiobook_uuid
ORDER BY COUNT(DISTINCT user_id) DESC
LIMIT 1
);

Найдите книгу, которую чаще всего дослушивают до конца.

SELECT b.title
FROM listenings l
JOIN audiobooks b
ON b.uuid = l.audiobook_uuid
WHERE l.position_to >= b.duration
GROUP BY b.title
ORDER BY COUNT(*) DESC
LIMIT 1;