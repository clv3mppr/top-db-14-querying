-- 1. Сортировки и стабильная страница
SELECT * FROM tools ORDER BY category ASC,price_per_day DESC,id;
SELECT * FROM tools ORDER BY price_per_day DESC,id LIMIT 3 OFFSET 2;
SELECT * FROM clients ORDER BY phone IS NULL,phone,name; -- явно ставим неизвестные телефоны в конец
SELECT * FROM rentals ORDER BY return_date; -- SQLite ASC ставит NULL раньше текстовых дат
-- 2. Диапазон, множества и NULL
SELECT * FROM tools WHERE price_per_day BETWEEN 100 AND 300 ORDER BY price_per_day;
SELECT * FROM tools WHERE price_per_day>=100 AND price_per_day<=300 ORDER BY price_per_day;
SELECT * FROM clients WHERE id IN(1,3,5);
SELECT * FROM rentals WHERE return_date IS NULL;
SELECT COUNT(*) FROM rentals WHERE return_date=NULL; -- 0
SELECT * FROM rentals WHERE rent_date BETWEEN '2026-11-01' AND '2026-11-30';
SELECT * FROM tools WHERE price_per_day NOT BETWEEN 100 AND 300;
-- 3. Поиск по тексту и регистр: встроенный LIKE нечувствителен к ASCII, но не ко всей кириллице
SELECT 'ABC' LIKE 'abc' AS ascii_case,'ДРЕЛЬ' LIKE 'дрель' AS cyrillic_case; -- 1,0
SELECT * FROM tools WHERE name LIKE '%ов%';
SELECT 'кот' LIKE 'к_т' AS one_char,'крот' LIKE 'к_т' AS too_many; -- 1,0
SELECT * FROM clients WHERE name LIKE '%Учебный клиент 1%';
SELECT * FROM tools WHERE name LIKE '%Дрель%';
-- 4. AND против OR и осмысленная группировка
SELECT * FROM tools WHERE category='Электроинструмент' AND price_per_day>=300;
SELECT * FROM tools WHERE category='Электроинструмент' OR price_per_day>=300;
SELECT * FROM rentals WHERE return_date IS NULL AND (client_id=1 OR client_id=4) AND deposit>=500;
-- Два шага: имя хранится в справочнике, выдачи — по найденному id
SELECT id,name FROM clients WHERE name LIKE '%Учебный клиент 1%'; -- 1
SELECT * FROM rentals WHERE client_id=1;
SELECT id,name FROM tools WHERE name LIKE '%Дрель%'; -- 1
SELECT * FROM rentals WHERE tool_id=1;
-- 5. Карта десяти запросов: каждая группа соответствует требованиям итоговой части
SELECT name,category,price_per_day FROM tools ORDER BY category,price_per_day DESC;
SELECT id,name,price_per_day FROM tools ORDER BY price_per_day DESC,id LIMIT 3 OFFSET 1;
SELECT name,phone FROM clients ORDER BY phone,name;
SELECT * FROM tools WHERE price_per_day BETWEEN 100 AND 300;
SELECT * FROM clients WHERE id IN(1,3,5);
SELECT * FROM rentals WHERE return_date IS NULL;
SELECT name FROM tools WHERE name LIKE '%дрель%' OR name LIKE '%Дрель%'; -- учитываем кириллицу явно
SELECT 'Д_ель' AS template,name FROM tools WHERE name LIKE 'Д_ель%'; -- _ означает ровно один символ
SELECT * FROM rentals WHERE return_date IS NULL AND (client_id=1 OR client_id=4) AND deposit>=500;
SELECT id,name FROM clients WHERE name LIKE '%Учебный клиент 1%';
SELECT * FROM rentals WHERE client_id=1;
