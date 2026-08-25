-- ============================================================
-- Step 4 — required queries
-- ============================================================

-- 1. Retrieve all students enrolled in the course "Database Systems".
SELECT
  s.student_id,
  s.name,
  s.email,
  e.grade
FROM students s
JOIN enrollments e ON e.student_id = s.student_id
JOIN courses c      ON c.course_id = e.course_id
WHERE c.title = 'Database Systems';

-- 2. List all courses along with the names of their instructors.
-- INNER JOIN is correct (not LEFT JOIN): courses.instructor_id is NOT NULL,
-- so every course is guaranteed to have exactly one instructor.
SELECT
  c.course_id,
  c.title,
  c.credits,
  i.name AS instructor_name
FROM courses c
JOIN instructors i ON i.instructor_id = c.instructor_id
ORDER BY c.course_id;

-- 3. Find students who are not enrolled in any course.
-- LEFT JOIN + IS NULL: keep every student row, attach enrollments where
-- they exist, then keep only the rows where nothing attached.
SELECT
  s.student_id,
  s.name,
  s.email
FROM students s
LEFT JOIN enrollments e ON e.student_id = s.student_id
WHERE e.enrollment_id IS NULL;

-- 4. Update the email address of a student.
UPDATE students
SET email = 'amina.yusuf.newmail@example.com'
WHERE student_id = 1;

-- 5. Delete a course by its ID.
-- Deletes course_id 4 ("Intro to Philosophy"), which has no enrollments —
-- see the bonus demonstration below for what happens when a course *does*
-- have active enrollments.
DELETE FROM courses
WHERE course_id = 4;


-- ============================================================
-- Bonus — demonstrating that the constraints are actually enforced,
-- not just declared. Not part of Step 4's required five; run these
-- separately to see the schema reject bad data instead of silently
-- accepting it.
-- ============================================================

-- (a) CHECK (age > 17) rejects an underage student.
-- Expected: fails with a CONSTRAINT violation (chk equivalent), not a
-- silently-accepted row — MariaDB enforces CHECK; older MySQL (<8.0.16)
-- famously parsed but ignored it, so this is worth actually running,
-- not assuming.
-- INSERT INTO students (name, email, age) VALUES ('Too Young', 'young@example.com', 15);

-- (b) UNIQUE (student_id, course_id) rejects a duplicate enrollment.
-- Expected: fails — Amina is already enrolled in Database Systems (course_id 1).
-- INSERT INTO enrollments (student_id, course_id, grade) VALUES (1, 1, 'A');

-- (c) ON DELETE RESTRICT protects a course that has active enrollments.
-- Expected: fails — Database Systems (course_id 1) has two enrollments.
-- DELETE FROM courses WHERE course_id = 1;

-- (d) CHECK (grade IN (...)) rejects a nonsense grade, but still allows NULL.
-- Expected: the first fails, the second succeeds (grade NULL = "in progress").
-- INSERT INTO enrollments (student_id, course_id, grade) VALUES (3, 3, 'Z');
-- INSERT INTO enrollments (student_id, course_id, grade) VALUES (3, 3, NULL);
