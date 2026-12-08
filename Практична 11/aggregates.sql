-- Практична №11. Агрегація, групування та операції над множинами
-- Виконала: Макада Владислава, ІПЗ-42
-- Передумова: схему створено скриптом integrity.sql (практична №10).

-- 0. Підготовка тестових даних
TRUNCATE college.course_materials, college.enrollments, college.students,
         college.courses, college.departments RESTART IDENTITY CASCADE;
INSERT INTO college.departments (code, name) VALUES
    ('IT', 'Інформаційні технології'), ('FIZ', 'Фізика');
INSERT INTO college.courses (department_id, code, title, credits) VALUES
    (1, 'DB',   'Бази даних',     4),
    (1, 'WEB',  'Вебтехнології',  3),
    (1, 'NET',  'Мережі',         5),
    (2, 'PHY',  'Загальна фізика', 6),
    (2, 'MECH', 'Механіка',       4);
INSERT INTO college.students (full_name, group_code) VALUES
    ('Коваль Олена', 'ІПЗ-41'), ('Мельник Андрій', 'ІПЗ-41'),
    ('Шевчук Ірина', 'ІПЗ-42'), ('Бондар Максим', 'ІПЗ-42'),
    ('Ткачук Софія', 'ІПЗ-42'), ('Лисенко Дмитро', 'ІПЗ-41');
INSERT INTO college.enrollments (student_id, course_id, grade) VALUES
    (1, 1, 90), (2, 1, 75), (3, 1, NULL), (4, 1, 60),
    (1, 2, 85), (2, 2, NULL), (5, 2, 70),
    (1, 3, 55), (3, 3, 88),
    (6, 4, 95);

-- 1.1 Кількість курсів у кожному підрозділі
SELECT d.code AS "Підрозділ", COUNT(c.course_id) AS "Курсів"
FROM college.departments AS d
LEFT JOIN college.courses AS c ON c.department_id = d.department_id
GROUP BY d.code
ORDER BY "Курсів" DESC;

-- 1.2 Середня кількість кредитів
SELECT ROUND(AVG(credits), 2) AS "Середні кредити" FROM college.courses;

-- 1.3 Мінімальна та максимальна оцінка; COUNT(*) і COUNT(grade) (вплив NULL)
SELECT MIN(grade) AS "Мін", MAX(grade) AS "Макс",
       COUNT(*) AS "Реєстрацій", COUNT(grade) AS "З оцінкою",
       ROUND(AVG(grade), 2) AS "Середня оцінка"
FROM college.enrollments;

-- 1.4 Кількість реєстрацій на курс, лише курси з >= 2 реєстраціями
SELECT course_id, COUNT(*) AS enrollments
FROM college.enrollments
GROUP BY course_id
HAVING COUNT(*) >= 2
ORDER BY course_id;

-- 2. WHERE проти HAVING
-- 2.1 Фільтр за незгрупованим стовпцем через WHERE (до групування)
SELECT course_id, COUNT(*) AS enrollments
FROM college.enrollments
WHERE course_id <= 2
GROUP BY course_id
ORDER BY course_id;
-- 2.2 Той самий результат через HAVING (після групування, менш ефективно)
SELECT course_id, COUNT(*) AS enrollments
FROM college.enrollments
GROUP BY course_id
HAVING course_id <= 2
ORDER BY course_id;
-- 2.3 Умова на агрегат можлива лише в HAVING; WHERE COUNT(*) >= 2 дає помилку
SELECT course_id, COUNT(*) FROM college.enrollments
WHERE COUNT(*) >= 2 GROUP BY course_id;
-- 2.4 Поєднання: WHERE відбирає рядки (лише з оцінкою), HAVING — групи
SELECT course_id, COUNT(*) AS rated, ROUND(AVG(grade), 1) AS avg_grade
FROM college.enrollments
WHERE grade IS NOT NULL
GROUP BY course_id
HAVING COUNT(*) >= 2
ORDER BY course_id;

-- 3. Операції над множинами
-- A: курси з кредитами >= 4; B: курси підрозділу IT
SELECT code FROM college.courses WHERE credits >= 4 ORDER BY code;
SELECT c.code FROM college.courses c
JOIN college.departments d USING (department_id) WHERE d.code = 'IT' ORDER BY c.code;
-- 3.1 UNION (без дублікатів)
SELECT code FROM college.courses WHERE credits >= 4
UNION
SELECT c.code FROM college.courses c JOIN college.departments d USING (department_id) WHERE d.code = 'IT'
ORDER BY code;
-- 3.2 UNION ALL (з дублікатами)
SELECT code FROM college.courses WHERE credits >= 4
UNION ALL
SELECT c.code FROM college.courses c JOIN college.departments d USING (department_id) WHERE d.code = 'IT'
ORDER BY code;
-- 3.3 INTERSECT (спільні)
SELECT code FROM college.courses WHERE credits >= 4
INTERSECT
SELECT c.code FROM college.courses c JOIN college.departments d USING (department_id) WHERE d.code = 'IT'
ORDER BY code;
-- 3.4 EXCEPT (є в A, немає в B)
SELECT code FROM college.courses WHERE credits >= 4
EXCEPT
SELECT c.code FROM college.courses c JOIN college.departments d USING (department_id) WHERE d.code = 'IT'
ORDER BY code;

-- 4. Топ курсів за кількістю студентів
SELECT c.code AS "Код", c.title AS "Курс",
       COUNT(e.student_id) AS "Студентів"
FROM college.courses AS c
LEFT JOIN college.enrollments AS e ON e.course_id = c.course_id
GROUP BY c.course_id, c.code, c.title
ORDER BY "Студентів" DESC, c.title
LIMIT 3;

-- COUNT(*) за відсутності рядків
SELECT COUNT(*) AS cnt, SUM(grade) AS sum_grade
FROM college.enrollments WHERE false;
