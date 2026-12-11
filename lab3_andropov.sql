-- Практическая работа №3. Межтабличные связи
-- Вариант 29
-- Андропов Алексей, 25ИС2-5

-- Вариант 29:
-- Вывести информацию обо всех путях и их занятости при условии, что:
-- 1) если путь ни разу не занимали, оставить пустое поле;
-- 2) если был занят незарегистрированный путь, оставить пустое поле.

-- 1. Проверить обеспечение ссылочной целостности данных в базе данных.
SELECT conname, pg_get_constraintdef(oid)
FROM pg_constraint
WHERE conrelid = 'public.track_occupancy'::regclass
AND contype = 'f';
-- Проверяем наличие внешнего ключа между таблицами.

-- 2. Нарушить ссылочную целостность данных.
BEGIN;

ALTER TABLE track_occupancy
DROP CONSTRAINT track_occupancy_fkey;

INSERT INTO track_occupancy
VALUES (99, 99, CURRENT_TIMESTAMP, NULL, 999,
        'Незарегистрированный путь');
-- Временно удаляем внешний ключ и добавляем занятость отсутствующего пути.

SELECT *
FROM track_occupancy
WHERE depot_no = 99;
-- Проверяем добавление записи.

-- 3. Выполнить запрос с левосторонним соединением.
-- Если путь ни разу не занимали, оставить пустое поле.
SELECT *
FROM tracks t
LEFT JOIN track_occupancy o
ON t.depot_no = o.depot_no
AND t.track_no = o.track_no;
-- Выводим все пути. При отсутствии занятости её поля содержат NULL.

-- 4. Выполнить запрос с правосторонним соединением.
-- Если был занят незарегистрированный путь, оставить пустое поле.
SELECT *
FROM tracks t
RIGHT JOIN track_occupancy o
ON t.depot_no = o.depot_no
AND t.track_no = o.track_no;
-- Выводим всю занятость. Для незарегистрированного пути поля tracks содержат NULL.

-- Дополнительно. Симметричное внешнее соединение.
SELECT *
FROM tracks t
FULL OUTER JOIN track_occupancy o
ON t.depot_no = o.depot_no
AND t.track_no = o.track_no;
-- Выводим записи обеих таблиц, включая записи без совпадений.

-- 5. Выявить нарушение ссылочной целостности.
SELECT o.*
FROM tracks t
RIGHT JOIN track_occupancy o
ON t.depot_no = o.depot_no
AND t.track_no = o.track_no
WHERE t.depot_no IS NULL;
-- Находим записи о занятости незарегистрированных путей.

-- Восстановить ссылочную целостность данных.
ROLLBACK;
-- Отменяем изменения транзакции: удаление ключа и добавление ошибочной записи.

-- Проверка отсутствия нарушений.
SELECT o.*
FROM tracks t
RIGHT JOIN track_occupancy o
ON t.depot_no = o.depot_no
AND t.track_no = o.track_no
WHERE t.depot_no IS NULL;
-- Результат: 0 строк.

-- Проверка восстановления внешнего ключа.
SELECT conname, pg_get_constraintdef(oid)
FROM pg_constraint
WHERE conrelid = 'public.track_occupancy'::regclass
AND contype = 'f';
-- Внешний ключ track_occupancy_fkey восстановлен.

-- Отличия соединений:
-- LEFT JOIN — все строки левой таблицы и совпадения правой.
-- RIGHT JOIN — все строки правой таблицы и совпадения левой.
-- FULL OUTER JOIN — все строки обеих таблиц, включая несовпадающие.
-- INNER JOIN — только совпадающие строки.
-- NULL обозначает отсутствующее или неизвестное значение.
