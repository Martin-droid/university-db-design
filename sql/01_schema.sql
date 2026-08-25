-- ============================================================
-- University Relational Database — Schema (normalized to 3NF)
-- See docs/schema-design.md for the normalization reasoning
-- behind every table and constraint below.
-- ============================================================

CREATE TABLE instructors (
  instructor_id INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(100) NOT NULL,
  department    VARCHAR(100) NOT NULL
);

CREATE TABLE students (
  student_id INT AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(100) NOT NULL,
  email      VARCHAR(150) NOT NULL UNIQUE,
  age        INT NOT NULL CHECK (age > 17)
);

CREATE TABLE courses (
  course_id     INT AUTO_INCREMENT PRIMARY KEY,
  title         VARCHAR(150) NOT NULL UNIQUE,
  credits       INT NOT NULL CHECK (credits > 0),
  instructor_id INT NOT NULL,
  CONSTRAINT fk_courses_instructor
    FOREIGN KEY (instructor_id) REFERENCES instructors(instructor_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT   -- an instructor can't be deleted out from under a course they teach
);

CREATE TABLE enrollments (
  enrollment_id INT AUTO_INCREMENT PRIMARY KEY,
  student_id    INT NOT NULL,
  course_id     INT NOT NULL,
  grade         CHAR(1),   -- NULL = currently enrolled, no final grade yet
  CONSTRAINT fk_enrollments_student
    FOREIGN KEY (student_id) REFERENCES students(student_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,    -- removing a student removes their enrollment history with them
  CONSTRAINT fk_enrollments_course
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,   -- a course with active enrollments can't be deleted out from under them
  CONSTRAINT uq_enrollment_student_course UNIQUE (student_id, course_id),
  CONSTRAINT chk_enrollment_grade CHECK (grade IN ('A', 'B', 'C', 'D', 'F'))
);
