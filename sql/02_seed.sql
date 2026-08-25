-- ============================================================
-- Sample data. Deliberately includes:
--  - a student with no enrollments (David)      -> for Step 4's "not enrolled" query
--  - a course with no enrollments (Philosophy)   -> so Step 4's delete demo succeeds cleanly
--  - one instructor teaching two courses          -> shows department isn't a key
--  - one NULL grade (Brian, still in progress)     -> shows the CHECK allows NULL
-- ============================================================

INSERT INTO instructors (name, department) VALUES
  ('Dr. Grace Mwangi', 'Computer Science'),
  ('Dr. Samuel Kiprotich', 'Mathematics'),
  ('Dr. Fatima Ali', 'Computer Science');

INSERT INTO students (name, email, age) VALUES
  ('Amina Yusuf', 'amina.yusuf@example.com', 20),
  ('Brian Otieno', 'brian.otieno@example.com', 22),
  ('Chelsea Njoroge', 'chelsea.njoroge@example.com', 19),
  ('David Kamau', 'david.kamau@example.com', 21);

INSERT INTO courses (title, credits, instructor_id) VALUES
  ('Database Systems', 4, 1),      -- Dr. Grace Mwangi
  ('Calculus I', 3, 2),             -- Dr. Samuel Kiprotich
  ('Data Structures', 4, 3),         -- Dr. Fatima Ali
  ('Intro to Philosophy', 3, 1);      -- Dr. Grace Mwangi (teaches two courses)

INSERT INTO enrollments (student_id, course_id, grade) VALUES
  (1, 1, 'A'),     -- Amina    -> Database Systems
  (1, 3, 'B'),     -- Amina    -> Data Structures
  (2, 1, NULL),    -- Brian    -> Database Systems, still in progress
  (3, 2, 'A');     -- Chelsea  -> Calculus I
  -- David (student_id 4) is intentionally not enrolled anywhere.
  -- Intro to Philosophy (course_id 4) intentionally has no enrollments.
