-- Практична №12. Нормалізація до 3НФ і BCNF
-- Виконала: Макада Владислава, ІПЗ-42
DROP SCHEMA IF EXISTS nf0 CASCADE;
DROP SCHEMA IF EXISTS nf3 CASCADE;
DROP SCHEMA IF EXISTS bcnf CASCADE;
CREATE SCHEMA nf0; CREATE SCHEMA nf3; CREATE SCHEMA bcnf;

-- ===== Вихідне відношення (1НФ, але без нормалізації) =====
-- R(student_id, student_name, group_code, course_code, course_title, credits,
--   dept_code, dept_name, teacher, grade)
-- ФЗ: student_id -> student_name, group_code
--     course_code -> course_title, credits, dept_code
--     dept_code -> dept_name
--     teacher -> course_code            (викладач веде лише один курс)
--     (student_id, course_code) -> teacher, grade
-- Кандидатні ключі: {student_id, course_code}, {student_id, teacher}
CREATE TABLE nf0.r (
    student_id   INTEGER NOT NULL,
    student_name VARCHAR(100) NOT NULL,
    group_code   VARCHAR(10) NOT NULL,
    course_code  VARCHAR(10) NOT NULL,
    course_title VARCHAR(150) NOT NULL,
    credits      SMALLINT NOT NULL,
    dept_code    VARCHAR(10) NOT NULL,
    dept_name    TEXT NOT NULL,
    teacher      VARCHAR(100) NOT NULL,
    grade        SMALLINT,
    PRIMARY KEY (student_id, course_code),
    UNIQUE (student_id, teacher)
);
INSERT INTO nf0.r VALUES
 (101,'Коваль Олена','ІПЗ-41','DB','Бази даних',4,'IT','Інформаційні технології','Петренко',90),
 (101,'Коваль Олена','ІПЗ-41','WEB','Вебтехнології',3,'IT','Інформаційні технології','Сидоренко',85),
 (102,'Мельник Андрій','ІПЗ-41','DB','Бази даних',4,'IT','Інформаційні технології','Петренко',75),
 (103,'Шевчук Ірина','ІПЗ-42','DB','Бази даних',4,'IT','Інформаційні технології','Іваненко',60),
 (103,'Шевчук Ірина','ІПЗ-42','PHY','Загальна фізика',6,'FIZ','Фізика','Мельничук',88);

-- ===== Крок 2НФ→3НФ: схема nf3 =====
CREATE TABLE nf3.students (
    student_id INTEGER PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    group_code VARCHAR(10) NOT NULL
);
CREATE TABLE nf3.departments (
    dept_code VARCHAR(10) PRIMARY KEY,
    dept_name TEXT NOT NULL
);
CREATE TABLE nf3.courses (
    course_code VARCHAR(10) PRIMARY KEY,
    course_title VARCHAR(150) NOT NULL,
    credits SMALLINT NOT NULL CHECK (credits BETWEEN 1 AND 30),
    dept_code VARCHAR(10) NOT NULL REFERENCES nf3.departments (dept_code)
);
CREATE TABLE nf3.enrollments (
    student_id INTEGER NOT NULL REFERENCES nf3.students (student_id),
    course_code VARCHAR(10) NOT NULL REFERENCES nf3.courses (course_code),
    teacher VARCHAR(100) NOT NULL,
    grade SMALLINT CHECK (grade BETWEEN 0 AND 100),
    PRIMARY KEY (student_id, course_code),
    UNIQUE (student_id, teacher)
);

-- ===== Крок 3НФ→BCNF: схема bcnf (усунення teacher -> course_code) =====
CREATE TABLE bcnf.students (
    student_id INTEGER PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    group_code VARCHAR(10) NOT NULL
);
CREATE TABLE bcnf.departments (
    dept_code VARCHAR(10) PRIMARY KEY,
    dept_name TEXT NOT NULL
);
CREATE TABLE bcnf.courses (
    course_code VARCHAR(10) PRIMARY KEY,
    course_title VARCHAR(150) NOT NULL,
    credits SMALLINT NOT NULL CHECK (credits BETWEEN 1 AND 30),
    dept_code VARCHAR(10) NOT NULL REFERENCES bcnf.departments (dept_code)
);
CREATE TABLE bcnf.teachers (
    teacher VARCHAR(100) PRIMARY KEY,
    course_code VARCHAR(10) NOT NULL REFERENCES bcnf.courses (course_code)
);
CREATE TABLE bcnf.enrollments (
    student_id INTEGER NOT NULL REFERENCES bcnf.students (student_id),
    teacher VARCHAR(100) NOT NULL REFERENCES bcnf.teachers (teacher),
    grade SMALLINT CHECK (grade BETWEEN 0 AND 100),
    PRIMARY KEY (student_id, teacher)
);

-- ===== Перенесення даних із R =====
INSERT INTO nf3.departments SELECT DISTINCT dept_code, dept_name FROM nf0.r;
INSERT INTO nf3.courses SELECT DISTINCT course_code, course_title, credits, dept_code FROM nf0.r;
INSERT INTO nf3.students SELECT DISTINCT student_id, student_name, group_code FROM nf0.r;
INSERT INTO nf3.enrollments SELECT student_id, course_code, teacher, grade FROM nf0.r;

INSERT INTO bcnf.departments SELECT * FROM nf3.departments;
INSERT INTO bcnf.courses SELECT * FROM nf3.courses;
INSERT INTO bcnf.students SELECT * FROM nf3.students;
INSERT INTO bcnf.teachers SELECT DISTINCT teacher, course_code FROM nf3.enrollments;
INSERT INTO bcnf.enrollments SELECT student_id, teacher, grade FROM nf3.enrollments;

-- ===== Перевірка безвтратності: з'єднання відновлює R =====
SELECT (SELECT COUNT(*) FROM nf0.r) AS rows_in_r,
       (SELECT COUNT(*) FROM (
            SELECT s.student_id, s.student_name, s.group_code, c.course_code,
                   c.course_title, c.credits, d.dept_code, d.dept_name,
                   t.teacher, e.grade
            FROM bcnf.enrollments e
            JOIN bcnf.students s USING (student_id)
            JOIN bcnf.teachers t USING (teacher)
            JOIN bcnf.courses c USING (course_code)
            JOIN bcnf.departments d USING (dept_code)) j) AS rows_in_join;

SELECT 'R minus join' AS check_name, COUNT(*) AS cnt FROM (
    SELECT * FROM nf0.r
    EXCEPT
    SELECT s.student_id, s.student_name, s.group_code, c.course_code,
           c.course_title, c.credits, d.dept_code, d.dept_name, t.teacher, e.grade
    FROM bcnf.enrollments e
    JOIN bcnf.students s USING (student_id)
    JOIN bcnf.teachers t USING (teacher)
    JOIN bcnf.courses c USING (course_code)
    JOIN bcnf.departments d USING (dept_code)) x
UNION ALL
SELECT 'join minus R', COUNT(*) FROM (
    SELECT s.student_id, s.student_name, s.group_code, c.course_code,
           c.course_title, c.credits, d.dept_code, d.dept_name, t.teacher, e.grade
    FROM bcnf.enrollments e
    JOIN bcnf.students s USING (student_id)
    JOIN bcnf.teachers t USING (teacher)
    JOIN bcnf.courses c USING (course_code)
    JOIN bcnf.departments d USING (dept_code)
    EXCEPT
    SELECT * FROM nf0.r) y;

-- ===== Аномалія оновлення: до і після нормалізації =====
-- До: змінюємо назву підрозділу IT лише в одному рядку R (забули решту)
UPDATE nf0.r SET dept_name = 'IT-факультет'
WHERE student_id = 101 AND course_code = 'DB';
SELECT DISTINCT dept_code, dept_name FROM nf0.r WHERE dept_code = 'IT' ORDER BY 2;
-- Після: назва зберігається в одному місці, одне UPDATE змінює її для всіх курсів
UPDATE bcnf.departments SET dept_name = 'IT-факультет' WHERE dept_code = 'IT';
SELECT c.course_code, d.dept_name FROM bcnf.courses c
JOIN bcnf.departments d USING (dept_code) WHERE d.dept_code = 'IT' ORDER BY 1;

-- ===== Аномалія вставки: підрозділ без студентів =====
-- До: у R не можна додати підрозділ без реєстрації (потрібні student_id тощо)
-- Після: це звичайний INSERT
INSERT INTO bcnf.departments VALUES ('MATH', 'Математика');
SELECT * FROM bcnf.departments ORDER BY dept_code;

-- ===== Ціна BCNF: ФЗ (student_id, course_code) -> teacher більше не захищена ключем =====
-- Студент 101 уже навчається на DB у Петренка, але БД дозволяє додати другого викладача того ж курсу:
INSERT INTO bcnf.enrollments VALUES (101, 'Іваненко', NULL);
SELECT e.student_id, t.course_code, e.teacher
FROM bcnf.enrollments e JOIN bcnf.teachers t USING (teacher)
WHERE e.student_id = 101 ORDER BY 2, 3;
-- У схемі nf3 такий дубль неможливий (PRIMARY KEY (student_id, course_code)):
INSERT INTO nf3.enrollments VALUES (101, 'DB', 'Іваненко', NULL);
