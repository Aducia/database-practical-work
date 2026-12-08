-- Практична №9. DML: INSERT, UPDATE, DELETE, SELECT
-- Виконала: Макада Владислава, ІПЗ-42

-- 0. Доповнення схеми з практичної №8 стовпцями, які використовує завдання
ALTER TABLE college.courses
    ADD COLUMN code VARCHAR(10) NOT NULL,
    ADD CONSTRAINT uq_courses_code UNIQUE (code);
ALTER TABLE college.enrollments
    ADD COLUMN status VARCHAR(20) NOT NULL DEFAULT 'active',
    ADD CONSTRAINT ck_enrollments_status
        CHECK (status IN ('active', 'completed', 'dropped'));

-- 1. Тестові дані: підрозділи й курси
INSERT INTO college.departments (code, name) VALUES
    ('IT', 'Інформаційні технології'),
    ('FIZ', 'Фізика');

INSERT INTO college.courses (department_id, code, title, credits)
VALUES
    (1, 'DB', 'Бази даних', 4),
    (1, 'WEB', 'Вебтехнології', 3);

-- 2. Студенти (id задано явно, щоб відповідати прикладу UPDATE) і реєстрації
INSERT INTO college.students (student_id, full_name, group_code)
OVERRIDING SYSTEM VALUE VALUES
    (101, 'Коваль Олена', 'ІПЗ-41'),
    (102, 'Мельник Андрій', 'ІПЗ-41'),
    (103, 'Шевчук Ірина', 'ІПЗ-42'),
    (104, 'Бондар Максим', 'ІПЗ-42');

INSERT INTO college.enrollments (student_id, course_id, grade) VALUES
    (101, 1, 90),
    (101, 2, 75),
    (102, 1, NULL)
RETURNING student_id, course_id, status, enrolled_on;

INSERT INTO college.enrollments (student_id, course_id)
VALUES (103, 1);

-- Стан ДО змін
SELECT * FROM college.enrollments ORDER BY student_id, course_id;

-- 3. UPDATE з WHERE
UPDATE college.enrollments SET status = 'completed'
WHERE course_id = 1 AND student_id = 101;

-- Стан ПІСЛЯ UPDATE
SELECT * FROM college.enrollments ORDER BY student_id, course_id;

-- 4. DELETE з WHERE
DELETE FROM college.enrollments
WHERE student_id = 103 AND course_id = 1;

SELECT * FROM college.enrollments ORDER BY student_id, course_id;

-- Спроба видалити студента, на якого посилається реєстрація (очікується помилка)
DELETE FROM college.students WHERE student_id = 101;

-- 5. Базові запити SELECT
-- 5.1 Псевдоніми, обчислюваний стовпець, сортування
SELECT code AS "Код", title AS "Назва", credits AS "Кредити",
       credits * 15 AS "Годин (15 на кредит)"
FROM college.courses
ORDER BY credits DESC;

-- 5.2 Студенти за алфавітом
SELECT full_name AS "ПІБ", group_code AS "Група"
FROM college.students
ORDER BY full_name;

-- 5.3 Курси та їхні підрозділи
SELECT c.title AS "Курс", d.name AS "Підрозділ"
FROM college.courses AS c
JOIN college.departments AS d ON d.department_id = c.department_id
ORDER BY d.name, c.title;

-- 5.4 Оцінки з обчислюваним стовпцем, NULL останніми
SELECT student_id AS "Студент", course_id AS "Курс", status AS "Статус",
       COALESCE(grade, 0) AS "Оцінка (0, якщо немає)"
FROM college.enrollments
ORDER BY grade DESC NULLS LAST;

-- 5.5 Довжина назв підрозділів
SELECT code AS "Код", name AS "Назва", length(name) AS "Символів"
FROM college.departments
ORDER BY length(name) DESC;
