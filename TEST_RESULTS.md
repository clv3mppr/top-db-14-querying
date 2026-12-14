# Фактические прогоны SQLite

```text

## Полная сборка 1

SQL: PRAGMA foreign_keys=ON;

SQL: DROP TABLE IF EXISTS payments_archive;

SQL: DROP TABLE IF EXISTS payments;

SQL: DROP TABLE IF EXISTS rentals_archive;

SQL: DROP TABLE IF EXISTS tools_import;

SQL: DROP TABLE IF EXISTS rentals;

SQL: DROP TABLE IF EXISTS tools;

SQL: DROP TABLE IF EXISTS clients;

SQL: CREATE TABLE clients (
  id      INTEGER PRIMARY KEY,
  name    TEXT NOT NULL,
  phone   TEXT
);

SQL: CREATE TABLE tools (
  id            INTEGER PRIMARY KEY,
  name          TEXT NOT NULL UNIQUE,
  category      TEXT NOT NULL,
  price_per_day REAL NOT NULL
);

SQL: CREATE TABLE rentals (
  id          INTEGER PRIMARY KEY,
  client_id   INTEGER NOT NULL REFERENCES clients(id),
  tool_id     INTEGER NOT NULL REFERENCES tools(id),
  rent_date   TEXT NOT NULL,
  return_date TEXT,
  deposit     REAL NOT NULL
);

SQL: INSERT INTO clients (id, name, phone) VALUES
  (1, 'Учебный клиент 1',   'TEST 001'),
  (2, 'Учебный клиент 2', NULL),
  (3, 'Учебный клиент 3', 'TEST 003'),
  (4, 'Учебный клиент 4',  'TEST 004'),
  (5, 'Учебный клиент 5',  NULL);
affected: 5

SQL: INSERT INTO tools (id, name, category, price_per_day) VALUES
  (1, 'Дрель ударная',    'Электроинструмент', 350),
  (2, 'Шуруповёрт',       'Электроинструмент', 280),
  (3, 'Перфоратор',       'Электроинструмент', 420),
  (4, 'Молоток',          'Ручной инструмент', 90),
  (5, 'Стамеска',         'Ручной инструмент', 60),
  (6, 'Рубанок',          'Ручной инструмент', 120),
  (7, 'Уровень лазерный', 'Измерение', 240),
  (8, 'Рулетка',          'Измерение', 40);
affected: 8

SQL: INSERT INTO rentals (id, client_id, tool_id, rent_date, return_date, deposit) VALUES
  (1, 1, 1, '2026-10-05', '2026-10-09', 1000),
  (2, 2, 4, '2026-10-12', '2026-10-14', 300),
  (3, 3, 3, '2026-10-18', '2026-10-25', 1200),
  (4, 1, 6, '2026-10-20', '2026-10-27', 400),
  (5, 4, 2, '2026-11-02', NULL,         800),
  (6, 5, 7, '2026-11-05', NULL,         600),
  (7, 2, 8, '2026-11-08', '2026-11-10', 150),
  (8, 3, 1, '2026-11-12', NULL,         1000);
affected: 8

SQL: -- 1. Сортировки и стабильная страница
SELECT * FROM tools ORDER BY category ASC,price_per_day DESC,id;
id | name | category | price_per_day
7 | Уровень лазерный | Измерение | 240.0
8 | Рулетка | Измерение | 40.0
6 | Рубанок | Ручной инструмент | 120.0
4 | Молоток | Ручной инструмент | 90.0
5 | Стамеска | Ручной инструмент | 60.0
3 | Перфоратор | Электроинструмент | 420.0
1 | Дрель ударная | Электроинструмент | 350.0
2 | Шуруповёрт | Электроинструмент | 280.0

SQL: SELECT * FROM tools ORDER BY price_per_day DESC,id LIMIT 3 OFFSET 2;
id | name | category | price_per_day
2 | Шуруповёрт | Электроинструмент | 280.0
7 | Уровень лазерный | Измерение | 240.0
6 | Рубанок | Ручной инструмент | 120.0

SQL: SELECT * FROM clients ORDER BY phone IS NULL,phone,name; -- явно ставим неизвестные телефоны в конец
id | name | phone
1 | Учебный клиент 1 | TEST 001
3 | Учебный клиент 3 | TEST 003
4 | Учебный клиент 4 | TEST 004
2 | Учебный клиент 2 | NULL
5 | Учебный клиент 5 | NULL

SQL: SELECT * FROM rentals ORDER BY return_date; -- SQLite ASC ставит NULL раньше текстовых дат
id | client_id | tool_id | rent_date | return_date | deposit
5 | 4 | 2 | 2026-11-02 | NULL | 800.0
6 | 5 | 7 | 2026-11-05 | NULL | 600.0
8 | 3 | 1 | 2026-11-12 | NULL | 1000.0
1 | 1 | 1 | 2026-10-05 | 2026-10-09 | 1000.0
2 | 2 | 4 | 2026-10-12 | 2026-10-14 | 300.0
3 | 3 | 3 | 2026-10-18 | 2026-10-25 | 1200.0
4 | 1 | 6 | 2026-10-20 | 2026-10-27 | 400.0
7 | 2 | 8 | 2026-11-08 | 2026-11-10 | 150.0

SQL: -- 2. Диапазон, множества и NULL
SELECT * FROM tools WHERE price_per_day BETWEEN 100 AND 300 ORDER BY price_per_day;
id | name | category | price_per_day
6 | Рубанок | Ручной инструмент | 120.0
7 | Уровень лазерный | Измерение | 240.0
2 | Шуруповёрт | Электроинструмент | 280.0

SQL: SELECT * FROM tools WHERE price_per_day>=100 AND price_per_day<=300 ORDER BY price_per_day;
id | name | category | price_per_day
6 | Рубанок | Ручной инструмент | 120.0
7 | Уровень лазерный | Измерение | 240.0
2 | Шуруповёрт | Электроинструмент | 280.0

SQL: SELECT * FROM clients WHERE id IN(1,3,5);
id | name | phone
1 | Учебный клиент 1 | TEST 001
3 | Учебный клиент 3 | TEST 003
5 | Учебный клиент 5 | NULL

SQL: SELECT * FROM rentals WHERE return_date IS NULL;
id | client_id | tool_id | rent_date | return_date | deposit
5 | 4 | 2 | 2026-11-02 | NULL | 800.0
6 | 5 | 7 | 2026-11-05 | NULL | 600.0
8 | 3 | 1 | 2026-11-12 | NULL | 1000.0

SQL: SELECT COUNT(*) FROM rentals WHERE return_date=NULL; -- 0
COUNT(*)
0

SQL: SELECT * FROM rentals WHERE rent_date BETWEEN '2026-11-01' AND '2026-11-30';
id | client_id | tool_id | rent_date | return_date | deposit
5 | 4 | 2 | 2026-11-02 | NULL | 800.0
6 | 5 | 7 | 2026-11-05 | NULL | 600.0
7 | 2 | 8 | 2026-11-08 | 2026-11-10 | 150.0
8 | 3 | 1 | 2026-11-12 | NULL | 1000.0

SQL: SELECT * FROM tools WHERE price_per_day NOT BETWEEN 100 AND 300;
id | name | category | price_per_day
1 | Дрель ударная | Электроинструмент | 350.0
3 | Перфоратор | Электроинструмент | 420.0
4 | Молоток | Ручной инструмент | 90.0
5 | Стамеска | Ручной инструмент | 60.0
8 | Рулетка | Измерение | 40.0

SQL: -- 3. Поиск по тексту и регистр: встроенный LIKE нечувствителен к ASCII, но не ко всей кириллице
SELECT 'ABC' LIKE 'abc' AS ascii_case,'ДРЕЛЬ' LIKE 'дрель' AS cyrillic_case; -- 1,0
ascii_case | cyrillic_case
1 | 0

SQL: SELECT * FROM tools WHERE name LIKE '%ов%';
id | name | category | price_per_day
2 | Шуруповёрт | Электроинструмент | 280.0
7 | Уровень лазерный | Измерение | 240.0

SQL: SELECT 'кот' LIKE 'к_т' AS one_char,'крот' LIKE 'к_т' AS too_many; -- 1,0
one_char | too_many
1 | 0

SQL: SELECT * FROM clients WHERE name LIKE '%Учебный клиент 1%';
id | name | phone
1 | Учебный клиент 1 | TEST 001

SQL: SELECT * FROM tools WHERE name LIKE '%Дрель%';
id | name | category | price_per_day
1 | Дрель ударная | Электроинструмент | 350.0

SQL: -- 4. AND против OR и осмысленная группировка
SELECT * FROM tools WHERE category='Электроинструмент' AND price_per_day>=300;
id | name | category | price_per_day
1 | Дрель ударная | Электроинструмент | 350.0
3 | Перфоратор | Электроинструмент | 420.0

SQL: SELECT * FROM tools WHERE category='Электроинструмент' OR price_per_day>=300;
id | name | category | price_per_day
1 | Дрель ударная | Электроинструмент | 350.0
2 | Шуруповёрт | Электроинструмент | 280.0
3 | Перфоратор | Электроинструмент | 420.0

SQL: SELECT * FROM rentals WHERE return_date IS NULL AND (client_id=1 OR client_id=4) AND deposit>=500;
id | client_id | tool_id | rent_date | return_date | deposit
5 | 4 | 2 | 2026-11-02 | NULL | 800.0

SQL: -- Два шага: имя хранится в справочнике, выдачи — по найденному id
SELECT id,name FROM clients WHERE name LIKE '%Учебный клиент 1%'; -- 1
id | name
1 | Учебный клиент 1

SQL: SELECT * FROM rentals WHERE client_id=1;
id | client_id | tool_id | rent_date | return_date | deposit
1 | 1 | 1 | 2026-10-05 | 2026-10-09 | 1000.0
4 | 1 | 6 | 2026-10-20 | 2026-10-27 | 400.0

SQL: SELECT id,name FROM tools WHERE name LIKE '%Дрель%'; -- 1
id | name
1 | Дрель ударная

SQL: SELECT * FROM rentals WHERE tool_id=1;
id | client_id | tool_id | rent_date | return_date | deposit
1 | 1 | 1 | 2026-10-05 | 2026-10-09 | 1000.0
8 | 3 | 1 | 2026-11-12 | NULL | 1000.0

SQL: -- 5. Карта десяти запросов: каждая группа соответствует требованиям итоговой части
SELECT name,category,price_per_day FROM tools ORDER BY category,price_per_day DESC;
name | category | price_per_day
Уровень лазерный | Измерение | 240.0
Рулетка | Измерение | 40.0
Рубанок | Ручной инструмент | 120.0
Молоток | Ручной инструмент | 90.0
Стамеска | Ручной инструмент | 60.0
Перфоратор | Электроинструмент | 420.0
Дрель ударная | Электроинструмент | 350.0
Шуруповёрт | Электроинструмент | 280.0

SQL: SELECT id,name,price_per_day FROM tools ORDER BY price_per_day DESC,id LIMIT 3 OFFSET 1;
id | name | price_per_day
1 | Дрель ударная | 350.0
2 | Шуруповёрт | 280.0
7 | Уровень лазерный | 240.0

SQL: SELECT name,phone FROM clients ORDER BY phone,name;
name | phone
Учебный клиент 2 | NULL
Учебный клиент 5 | NULL
Учебный клиент 1 | TEST 001
Учебный клиент 3 | TEST 003
Учебный клиент 4 | TEST 004

SQL: SELECT * FROM tools WHERE price_per_day BETWEEN 100 AND 300;
id | name | category | price_per_day
2 | Шуруповёрт | Электроинструмент | 280.0
6 | Рубанок | Ручной инструмент | 120.0
7 | Уровень лазерный | Измерение | 240.0

SQL: SELECT * FROM clients WHERE id IN(1,3,5);
id | name | phone
1 | Учебный клиент 1 | TEST 001
3 | Учебный клиент 3 | TEST 003
5 | Учебный клиент 5 | NULL

SQL: SELECT * FROM rentals WHERE return_date IS NULL;
id | client_id | tool_id | rent_date | return_date | deposit
5 | 4 | 2 | 2026-11-02 | NULL | 800.0
6 | 5 | 7 | 2026-11-05 | NULL | 600.0
8 | 3 | 1 | 2026-11-12 | NULL | 1000.0

SQL: SELECT name FROM tools WHERE name LIKE '%дрель%' OR name LIKE '%Дрель%'; -- учитываем кириллицу явно
name
Дрель ударная

SQL: SELECT 'Д_ель' AS template,name FROM tools WHERE name LIKE 'Д_ель%'; -- _ означает ровно один символ
template | name
Д_ель | Дрель ударная

SQL: SELECT * FROM rentals WHERE return_date IS NULL AND (client_id=1 OR client_id=4) AND deposit>=500;
id | client_id | tool_id | rent_date | return_date | deposit
5 | 4 | 2 | 2026-11-02 | NULL | 800.0

SQL: SELECT id,name FROM clients WHERE name LIKE '%Учебный клиент 1%';
id | name
1 | Учебный клиент 1

SQL: SELECT * FROM rentals WHERE client_id=1;
id | client_id | tool_id | rent_date | return_date | deposit
1 | 1 | 1 | 2026-10-05 | 2026-10-09 | 1000.0
4 | 1 | 6 | 2026-10-20 | 2026-10-27 | 400.0

## Полная сборка 2

SQL: PRAGMA foreign_keys=ON;

SQL: DROP TABLE IF EXISTS payments_archive;

SQL: DROP TABLE IF EXISTS payments;

SQL: DROP TABLE IF EXISTS rentals_archive;

SQL: DROP TABLE IF EXISTS tools_import;

SQL: DROP TABLE IF EXISTS rentals;

SQL: DROP TABLE IF EXISTS tools;

SQL: DROP TABLE IF EXISTS clients;

SQL: CREATE TABLE clients (
  id      INTEGER PRIMARY KEY,
  name    TEXT NOT NULL,
  phone   TEXT
);

SQL: CREATE TABLE tools (
  id            INTEGER PRIMARY KEY,
  name          TEXT NOT NULL UNIQUE,
  category      TEXT NOT NULL,
  price_per_day REAL NOT NULL
);

SQL: CREATE TABLE rentals (
  id          INTEGER PRIMARY KEY,
  client_id   INTEGER NOT NULL REFERENCES clients(id),
  tool_id     INTEGER NOT NULL REFERENCES tools(id),
  rent_date   TEXT NOT NULL,
  return_date TEXT,
  deposit     REAL NOT NULL
);

SQL: INSERT INTO clients (id, name, phone) VALUES
  (1, 'Учебный клиент 1',   'TEST 001'),
  (2, 'Учебный клиент 2', NULL),
  (3, 'Учебный клиент 3', 'TEST 003'),
  (4, 'Учебный клиент 4',  'TEST 004'),
  (5, 'Учебный клиент 5',  NULL);
affected: 5

SQL: INSERT INTO tools (id, name, category, price_per_day) VALUES
  (1, 'Дрель ударная',    'Электроинструмент', 350),
  (2, 'Шуруповёрт',       'Электроинструмент', 280),
  (3, 'Перфоратор',       'Электроинструмент', 420),
  (4, 'Молоток',          'Ручной инструмент', 90),
  (5, 'Стамеска',         'Ручной инструмент', 60),
  (6, 'Рубанок',          'Ручной инструмент', 120),
  (7, 'Уровень лазерный', 'Измерение', 240),
  (8, 'Рулетка',          'Измерение', 40);
affected: 8

SQL: INSERT INTO rentals (id, client_id, tool_id, rent_date, return_date, deposit) VALUES
  (1, 1, 1, '2026-10-05', '2026-10-09', 1000),
  (2, 2, 4, '2026-10-12', '2026-10-14', 300),
  (3, 3, 3, '2026-10-18', '2026-10-25', 1200),
  (4, 1, 6, '2026-10-20', '2026-10-27', 400),
  (5, 4, 2, '2026-11-02', NULL,         800),
  (6, 5, 7, '2026-11-05', NULL,         600),
  (7, 2, 8, '2026-11-08', '2026-11-10', 150),
  (8, 3, 1, '2026-11-12', NULL,         1000);
affected: 8

SQL: -- 1. Сортировки и стабильная страница
SELECT * FROM tools ORDER BY category ASC,price_per_day DESC,id;
id | name | category | price_per_day
7 | Уровень лазерный | Измерение | 240.0
8 | Рулетка | Измерение | 40.0
6 | Рубанок | Ручной инструмент | 120.0
4 | Молоток | Ручной инструмент | 90.0
5 | Стамеска | Ручной инструмент | 60.0
3 | Перфоратор | Электроинструмент | 420.0
1 | Дрель ударная | Электроинструмент | 350.0
2 | Шуруповёрт | Электроинструмент | 280.0

SQL: SELECT * FROM tools ORDER BY price_per_day DESC,id LIMIT 3 OFFSET 2;
id | name | category | price_per_day
2 | Шуруповёрт | Электроинструмент | 280.0
7 | Уровень лазерный | Измерение | 240.0
6 | Рубанок | Ручной инструмент | 120.0

SQL: SELECT * FROM clients ORDER BY phone IS NULL,phone,name; -- явно ставим неизвестные телефоны в конец
id | name | phone
1 | Учебный клиент 1 | TEST 001
3 | Учебный клиент 3 | TEST 003
4 | Учебный клиент 4 | TEST 004
2 | Учебный клиент 2 | NULL
5 | Учебный клиент 5 | NULL

SQL: SELECT * FROM rentals ORDER BY return_date; -- SQLite ASC ставит NULL раньше текстовых дат
id | client_id | tool_id | rent_date | return_date | deposit
5 | 4 | 2 | 2026-11-02 | NULL | 800.0
6 | 5 | 7 | 2026-11-05 | NULL | 600.0
8 | 3 | 1 | 2026-11-12 | NULL | 1000.0
1 | 1 | 1 | 2026-10-05 | 2026-10-09 | 1000.0
2 | 2 | 4 | 2026-10-12 | 2026-10-14 | 300.0
3 | 3 | 3 | 2026-10-18 | 2026-10-25 | 1200.0
4 | 1 | 6 | 2026-10-20 | 2026-10-27 | 400.0
7 | 2 | 8 | 2026-11-08 | 2026-11-10 | 150.0

SQL: -- 2. Диапазон, множества и NULL
SELECT * FROM tools WHERE price_per_day BETWEEN 100 AND 300 ORDER BY price_per_day;
id | name | category | price_per_day
6 | Рубанок | Ручной инструмент | 120.0
7 | Уровень лазерный | Измерение | 240.0
2 | Шуруповёрт | Электроинструмент | 280.0

SQL: SELECT * FROM tools WHERE price_per_day>=100 AND price_per_day<=300 ORDER BY price_per_day;
id | name | category | price_per_day
6 | Рубанок | Ручной инструмент | 120.0
7 | Уровень лазерный | Измерение | 240.0
2 | Шуруповёрт | Электроинструмент | 280.0

SQL: SELECT * FROM clients WHERE id IN(1,3,5);
id | name | phone
1 | Учебный клиент 1 | TEST 001
3 | Учебный клиент 3 | TEST 003
5 | Учебный клиент 5 | NULL

SQL: SELECT * FROM rentals WHERE return_date IS NULL;
id | client_id | tool_id | rent_date | return_date | deposit
5 | 4 | 2 | 2026-11-02 | NULL | 800.0
6 | 5 | 7 | 2026-11-05 | NULL | 600.0
8 | 3 | 1 | 2026-11-12 | NULL | 1000.0

SQL: SELECT COUNT(*) FROM rentals WHERE return_date=NULL; -- 0
COUNT(*)
0

SQL: SELECT * FROM rentals WHERE rent_date BETWEEN '2026-11-01' AND '2026-11-30';
id | client_id | tool_id | rent_date | return_date | deposit
5 | 4 | 2 | 2026-11-02 | NULL | 800.0
6 | 5 | 7 | 2026-11-05 | NULL | 600.0
7 | 2 | 8 | 2026-11-08 | 2026-11-10 | 150.0
8 | 3 | 1 | 2026-11-12 | NULL | 1000.0

SQL: SELECT * FROM tools WHERE price_per_day NOT BETWEEN 100 AND 300;
id | name | category | price_per_day
1 | Дрель ударная | Электроинструмент | 350.0
3 | Перфоратор | Электроинструмент | 420.0
4 | Молоток | Ручной инструмент | 90.0
5 | Стамеска | Ручной инструмент | 60.0
8 | Рулетка | Измерение | 40.0

SQL: -- 3. Поиск по тексту и регистр: встроенный LIKE нечувствителен к ASCII, но не ко всей кириллице
SELECT 'ABC' LIKE 'abc' AS ascii_case,'ДРЕЛЬ' LIKE 'дрель' AS cyrillic_case; -- 1,0
ascii_case | cyrillic_case
1 | 0

SQL: SELECT * FROM tools WHERE name LIKE '%ов%';
id | name | category | price_per_day
2 | Шуруповёрт | Электроинструмент | 280.0
7 | Уровень лазерный | Измерение | 240.0

SQL: SELECT 'кот' LIKE 'к_т' AS one_char,'крот' LIKE 'к_т' AS too_many; -- 1,0
one_char | too_many
1 | 0

SQL: SELECT * FROM clients WHERE name LIKE '%Учебный клиент 1%';
id | name | phone
1 | Учебный клиент 1 | TEST 001

SQL: SELECT * FROM tools WHERE name LIKE '%Дрель%';
id | name | category | price_per_day
1 | Дрель ударная | Электроинструмент | 350.0

SQL: -- 4. AND против OR и осмысленная группировка
SELECT * FROM tools WHERE category='Электроинструмент' AND price_per_day>=300;
id | name | category | price_per_day
1 | Дрель ударная | Электроинструмент | 350.0
3 | Перфоратор | Электроинструмент | 420.0

SQL: SELECT * FROM tools WHERE category='Электроинструмент' OR price_per_day>=300;
id | name | category | price_per_day
1 | Дрель ударная | Электроинструмент | 350.0
2 | Шуруповёрт | Электроинструмент | 280.0
3 | Перфоратор | Электроинструмент | 420.0

SQL: SELECT * FROM rentals WHERE return_date IS NULL AND (client_id=1 OR client_id=4) AND deposit>=500;
id | client_id | tool_id | rent_date | return_date | deposit
5 | 4 | 2 | 2026-11-02 | NULL | 800.0

SQL: -- Два шага: имя хранится в справочнике, выдачи — по найденному id
SELECT id,name FROM clients WHERE name LIKE '%Учебный клиент 1%'; -- 1
id | name
1 | Учебный клиент 1

SQL: SELECT * FROM rentals WHERE client_id=1;
id | client_id | tool_id | rent_date | return_date | deposit
1 | 1 | 1 | 2026-10-05 | 2026-10-09 | 1000.0
4 | 1 | 6 | 2026-10-20 | 2026-10-27 | 400.0

SQL: SELECT id,name FROM tools WHERE name LIKE '%Дрель%'; -- 1
id | name
1 | Дрель ударная

SQL: SELECT * FROM rentals WHERE tool_id=1;
id | client_id | tool_id | rent_date | return_date | deposit
1 | 1 | 1 | 2026-10-05 | 2026-10-09 | 1000.0
8 | 3 | 1 | 2026-11-12 | NULL | 1000.0

SQL: -- 5. Карта десяти запросов: каждая группа соответствует требованиям итоговой части
SELECT name,category,price_per_day FROM tools ORDER BY category,price_per_day DESC;
name | category | price_per_day
Уровень лазерный | Измерение | 240.0
Рулетка | Измерение | 40.0
Рубанок | Ручной инструмент | 120.0
Молоток | Ручной инструмент | 90.0
Стамеска | Ручной инструмент | 60.0
Перфоратор | Электроинструмент | 420.0
Дрель ударная | Электроинструмент | 350.0
Шуруповёрт | Электроинструмент | 280.0

SQL: SELECT id,name,price_per_day FROM tools ORDER BY price_per_day DESC,id LIMIT 3 OFFSET 1;
id | name | price_per_day
1 | Дрель ударная | 350.0
2 | Шуруповёрт | 280.0
7 | Уровень лазерный | 240.0

SQL: SELECT name,phone FROM clients ORDER BY phone,name;
name | phone
Учебный клиент 2 | NULL
Учебный клиент 5 | NULL
Учебный клиент 1 | TEST 001
Учебный клиент 3 | TEST 003
Учебный клиент 4 | TEST 004

SQL: SELECT * FROM tools WHERE price_per_day BETWEEN 100 AND 300;
id | name | category | price_per_day
2 | Шуруповёрт | Электроинструмент | 280.0
6 | Рубанок | Ручной инструмент | 120.0
7 | Уровень лазерный | Измерение | 240.0

SQL: SELECT * FROM clients WHERE id IN(1,3,5);
id | name | phone
1 | Учебный клиент 1 | TEST 001
3 | Учебный клиент 3 | TEST 003
5 | Учебный клиент 5 | NULL

SQL: SELECT * FROM rentals WHERE return_date IS NULL;
id | client_id | tool_id | rent_date | return_date | deposit
5 | 4 | 2 | 2026-11-02 | NULL | 800.0
6 | 5 | 7 | 2026-11-05 | NULL | 600.0
8 | 3 | 1 | 2026-11-12 | NULL | 1000.0

SQL: SELECT name FROM tools WHERE name LIKE '%дрель%' OR name LIKE '%Дрель%'; -- учитываем кириллицу явно
name
Дрель ударная

SQL: SELECT 'Д_ель' AS template,name FROM tools WHERE name LIKE 'Д_ель%'; -- _ означает ровно один символ
template | name
Д_ель | Дрель ударная

SQL: SELECT * FROM rentals WHERE return_date IS NULL AND (client_id=1 OR client_id=4) AND deposit>=500;
id | client_id | tool_id | rent_date | return_date | deposit
5 | 4 | 2 | 2026-11-02 | NULL | 800.0

SQL: SELECT id,name FROM clients WHERE name LIKE '%Учебный клиент 1%';
id | name
1 | Учебный клиент 1

SQL: SELECT * FROM rentals WHERE client_id=1;
id | client_id | tool_id | rent_date | return_date | deposit
1 | 1 | 1 | 2026-10-05 | 2026-10-09 | 1000.0
4 | 1 | 6 | 2026-10-20 | 2026-10-27 | 400.0
PASS: две полные сборки, ограничения, контрольные числа и отсутствие разорванных ссылок.

```
