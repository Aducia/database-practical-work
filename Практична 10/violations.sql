-- Команди, що порушують обмеження (кожна має завершитися помилкою)
-- PRIMARY KEY pk_enrollments
INSERT INTO college.enrollments (student_id, course_id) VALUES (1, 1);

-- UNIQUE uq_departments_code
INSERT INTO college.departments (code, name) VALUES ('IT', 'Дубль');

-- NOT NULL (students.full_name)
INSERT INTO college.students (full_name, group_code) VALUES (NULL, 'ІПЗ-41');

-- CHECK ck_courses_credits
INSERT INTO college.courses (department_id, code, title, credits) VALUES (1, 'X1', 'Тест', 31);

-- CHECK ck_courses_tuition_fee
INSERT INTO college.courses (department_id, code, title, credits, tuition_fee) VALUES (1, 'X2', 'Тест', 5, -100);

-- CHECK ck_enrollments_grade
UPDATE college.enrollments SET grade = 101 WHERE student_id = 1 AND course_id = 1;

-- CHECK ck_enrollments_status
UPDATE college.enrollments SET status = 'unknown' WHERE student_id = 1 AND course_id = 1;

-- FOREIGN KEY fk_courses_departments
INSERT INTO college.courses (department_id, code, title, credits) VALUES (99, 'X3', 'Тест', 3);

-- FOREIGN KEY fk_enrollments_students
INSERT INTO college.enrollments (student_id, course_id) VALUES (999, 1);

-- ON DELETE RESTRICT (підрозділ із курсами)
DELETE FROM college.departments WHERE department_id = 1;
