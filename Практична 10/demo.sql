-- Демонстрації (виконувати після integrity.sql)
-- 1. CASCADE: видалення курсу видаляє його матеріали
SELECT material_id, course_id, title FROM college.course_materials ORDER BY 1;
DELETE FROM college.courses WHERE course_id = 2;
SELECT material_id, course_id, title FROM college.course_materials ORDER BY 1;

-- 2. RESTRICT: видалення підрозділу з курсами (помилка)
DELETE FROM college.departments WHERE department_id = 1;
-- Підрозділ без курсів видаляється без проблем
DELETE FROM college.departments WHERE code = 'FIZ';

-- 3. UNIQUE і NULL: кілька рядків із NULL допускається
INSERT INTO college.students (full_name, group_code, email) VALUES
    ('Мельник Андрій', 'ІПЗ-41', NULL),
    ('Шевчук Ірина', 'ІПЗ-42', NULL),
    ('Бондар Максим', 'ІПЗ-42', NULL);
SELECT student_id, full_name, email FROM college.students ORDER BY 1;
-- Дубль не-NULL значення не допускається
INSERT INTO college.students (full_name, group_code, email)
VALUES ('Дубль', 'ІПЗ-41', 'koval@example.com');

-- 4. DEFAULT спрацьовує, коли стовпець не вказано в INSERT
INSERT INTO college.courses (department_id, code, title, credits)
VALUES (1, 'NET', 'Мережі', 5)
RETURNING course_id, tuition_fee;
INSERT INTO college.enrollments (student_id, course_id) VALUES (3, 1)
RETURNING status, enrolled_on;

-- 5. CHECK і NULL: NULL не порушує CHECK (результат UNKNOWN)
UPDATE college.enrollments SET grade = NULL WHERE student_id = 3 AND course_id = 1;
SELECT student_id, grade FROM college.enrollments WHERE student_id = 3;
SELECT NULL BETWEEN 0 AND 100 AS check_result;
