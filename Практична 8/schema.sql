-- Практична №7. Схема college бази college
-- Виконала: Макада Владислава, ІПЗ-42
CREATE SCHEMA IF NOT EXISTS college;

DROP TABLE IF EXISTS college.enrollments;
DROP TABLE IF EXISTS college.courses;
DROP TABLE IF EXISTS college.students;
DROP TABLE IF EXISTS college.departments;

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
    title VARCHAR(150) NOT NULL,
    credits SMALLINT NOT NULL,
    tuition_fee NUMERIC(10, 2) NOT NULL DEFAULT 0,
    CONSTRAINT pk_courses PRIMARY KEY (course_id),
    CONSTRAINT fk_courses_departments FOREIGN KEY (department_id)
        REFERENCES college.departments (department_id),
    CONSTRAINT ck_courses_credits CHECK (credits BETWEEN 1 AND 30),
    CONSTRAINT ck_courses_tuition_fee CHECK (tuition_fee >= 0)
);

CREATE TABLE college.students (
    student_id INTEGER GENERATED ALWAYS AS IDENTITY,
    full_name VARCHAR(100) NOT NULL,
    group_code VARCHAR(10) NOT NULL,
    CONSTRAINT pk_students PRIMARY KEY (student_id)
);

CREATE TABLE college.enrollments (
    student_id INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    enrolled_on DATE NOT NULL DEFAULT CURRENT_DATE,
    grade SMALLINT,
    CONSTRAINT pk_enrollments PRIMARY KEY (student_id, course_id),
    CONSTRAINT fk_enrollments_students FOREIGN KEY (student_id)
        REFERENCES college.students (student_id),
    CONSTRAINT fk_enrollments_courses FOREIGN KEY (course_id)
        REFERENCES college.courses (course_id),
    CONSTRAINT ck_enrollments_grade CHECK (grade BETWEEN 0 AND 100)
);
