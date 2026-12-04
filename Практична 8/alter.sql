-- Практична №8. Демонстрація ALTER, TRUNCATE, DROP
-- Виконала: Макада Владислава, ІПЗ-42

-- 1. ALTER TABLE
ALTER TABLE college.courses ADD COLUMN description TEXT;
ALTER TABLE college.courses ALTER COLUMN description SET DEFAULT 'опис відсутній';
SELECT column_name, data_type, column_default FROM information_schema.columns
 WHERE table_schema = 'college' AND table_name = 'courses' AND column_name = 'description';
ALTER TABLE college.courses DROP COLUMN description;

-- 2. TRUNCATE на тимчасовій таблиці (структура зберігається)
CREATE TEMP TABLE tmp_demo (id INTEGER, note TEXT);
INSERT INTO tmp_demo VALUES (1, 'a'), (2, 'b'), (3, 'c');
SELECT count(*) AS rows_before FROM tmp_demo;
TRUNCATE TABLE tmp_demo;
SELECT count(*) AS rows_after_truncate FROM tmp_demo;
SELECT column_name FROM information_schema.columns WHERE table_name = 'tmp_demo';

-- 3. DROP видаляє і дані, і структуру
DROP TABLE tmp_demo;
SELECT to_regclass('tmp_demo') AS table_after_drop;

-- 4. Спроба видалити таблицю, на яку посилається зовнішній ключ (очікується помилка)
DROP TABLE college.departments;
