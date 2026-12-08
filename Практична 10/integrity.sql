-- Практична №10. Цілісність даних: ключі та обмеження
-- Виконала: Макада Владислава, ІПЗ-42
DROP SCHEMA IF EXISTS college CASCADE;
CREATE SCHEMA college;

CREATE TABLE college.departments (
    department_id INTEGER GENERATED ALWAYS AS IDENTITY,
    code VARCHAR(10) NOT NULL,
    name TEXT NOT NULL,
    CONSTRAINT pk_departments PRIMARY KEY (department_id),
    CONSTRAINT uq_departments_code UNIQUE (code)
);

CREATE TABLE college.courses (
    course_id INTEGER GENERATED ALWAYS AS IDENTITY,
    department_id INTEGER NOT NULL,
    code VARCHAR(10) NOT NULL,
    title VARCHAR(150) NOT NULL,
    credits SMALLINT NOT NULL,
    tuition_fee NUMERIC(10, 2) NOT NULL DEFAULT 0,
    CONSTRAINT pk_courses PRIMARY KEY (course_id),
    CONSTRAINT uq_courses_code UNIQUE (code),
    CONSTRAINT fk_courses_departments FOREIGN KEY (department_id)
        REFERENCES college.departments (department_id)
        ON DELETE RESTRICT,
    CONSTRAINT ck_courses_credits CHECK (credits BETWEEN 1 AND 30),
    CONSTRAINT ck_courses_tuition_fee CHECK (tuition_fee >= 0)
);

CREATE TABLE college.students (
    student_id INTEGER GENERATED ALWAYS AS IDENTITY,
    full_name VARCHAR(100) NOT NULL,
    group_code VARCHAR(10) NOT NULL,
    email VARCHAR(100),
    CONSTRAINT pk_students PRIMARY KEY (student_id),
    CONSTRAINT uq_students_email UNIQUE (email)
);

CREATE TABLE college.enrollments (
    student_id INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    enrolled_on DATE NOT NULL DEFAULT CURRENT_DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'active',
    grade SMALLINT,
    CONSTRAINT pk_enrollments PRIMARY KEY (student_id, course_id),
    CONSTRAINT fk_enrollments_students FOREIGN KEY (student_id)
        REFERENCES college.students (student_id),
    CONSTRAINT fk_enrollments_courses FOREIGN KEY (course_id)
        REFERENCES college.courses (course_id),
    CONSTRAINT ck_enrollments_grade CHECK (grade BETWEEN 0 AND 100),
    CONSTRAINT ck_enrollments_status
        CHECK (status IN ('active', 'completed', 'dropped'))
);

-- Дочірня таблиця з каскадним видаленням
CREATE TABLE college.course_materials (
    material_id INTEGER GENERATED ALWAYS AS IDENTITY,
    course_id INTEGER NOT NULL,
    title VARCHAR(150) NOT NULL,
    CONSTRAINT pk_course_materials PRIMARY KEY (material_id),
    CONSTRAINT fk_course_materials_courses FOREIGN KEY (course_id)
        REFERENCES college.courses (course_id)
        ON DELETE CASCADE
);

-- Початкові дані
INSERT INTO college.departments (code, name) VALUES
    ('IT', 'Інформаційні технології'), ('FIZ', 'Фізика');
INSERT INTO college.courses (department_id, code, title, credits) VALUES
    (1, 'DB', 'Бази даних', 4), (1, 'WEB', 'Вебтехнології', 3);
INSERT INTO college.students (full_name, group_code, email) VALUES
    ('Коваль Олена', 'ІПЗ-41', 'koval@example.com');
INSERT INTO college.enrollments (student_id, course_id) VALUES (1, 1);
INSERT INTO college.course_materials (course_id, title) VALUES
    (2, 'Конспект лекцій'), (2, 'Лабораторний практикум');
