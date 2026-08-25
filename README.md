# University Relational Database — Design & Query

A normalized (3NF) relational schema for a university information system — students,
instructors, courses, and enrollments — plus the SQL to build it, seed it, and query
it. See [`docs/schema-design.md`](docs/schema-design.md) for the ER diagram and the
normalization reasoning behind every table and constraint.

## Files

```
sql/01_schema.sql    # CREATE TABLE, all keys and constraints
sql/02_seed.sql        # sample data — 3 instructors, 4 students, 4 courses, 4 enrollments
sql/03_queries.sql       # the 5 required queries, plus constraint-enforcement demos
docs/schema-design.md      # ER diagram (renders on GitHub) + normalization write-up
```

## Running it

Against any MySQL-compatible server (MySQL or MariaDB):

```bash
mysql -u your_user -e "CREATE DATABASE university_db;"
mysql -u your_user university_db < sql/01_schema.sql
mysql -u your_user university_db < sql/02_seed.sql
mysql -u your_user university_db < sql/03_queries.sql
```

## Verified against a real database, not just written

Every statement below was actually run against a real local MariaDB instance in a
disposable scratch database (created and dropped for this purpose — nothing here
touched any other database on that server). The output shown is real, not
illustrative.

### The 5 required queries

**1. Students enrolled in "Database Systems"**

```
student_id  name          email                     grade
1           Amina Yusuf   amina.yusuf@example.com  A
2           Brian Otieno  brian.otieno@example.com  NULL
```

Brian's `NULL` grade is deliberate seed data (still enrolled, not yet graded) — and
proves the query doesn't accidentally filter ungraded students out.

**2. Every course with its instructor's name**

```
course_id  title                 credits  instructor_name
1          Database Systems      4        Dr. Grace Mwangi
2          Calculus I            3        Dr. Samuel Kiprotich
3          Data Structures       4        Dr. Fatima Ali
4          Intro to Philosophy   3        Dr. Grace Mwangi
```

Dr. Grace Mwangi teaching two courses is deliberate too — confirms the join doesn't
silently assume a 1:1 between instructors and courses.

**3. Students not enrolled in any course**

```
student_id  name          email
4           David Kamau   david.kamau@example.com
```

Exactly the one student seeded with zero enrollments — the `LEFT JOIN … IS NULL`
anti-join pattern correctly excludes everyone who *does* have at least one.

**4. Update a student's email**

```sql
UPDATE students SET email = 'amina.yusuf.newmail@example.com' WHERE student_id = 1;
```

```
before: 1  amina.yusuf@example.com
after:  1  amina.yusuf.newmail@example.com
```

**5. Delete a course by ID**

```sql
DELETE FROM courses WHERE course_id = 4;
```

```
before: 1 Database Systems, 2 Calculus I, 3 Data Structures, 4 Intro to Philosophy
after:  1 Database Systems, 2 Calculus I, 3 Data Structures
```

Course 4 was chosen deliberately — it's the one course seeded with no enrollments.
See below for what happens when you try this on a course that *does* have them.

### Bonus: the constraints are actually enforced

Each of these was run for real and produced a real error — the schema doesn't just
declare these rules, it holds the line on them:

```
INSERT INTO students (name, email, age) VALUES ('Too Young', 'young@example.com', 15);
→ ERROR 4025: CONSTRAINT `students.age` failed

INSERT INTO enrollments (student_id, course_id, grade) VALUES (1, 1, 'A');
→ ERROR 1062: Duplicate entry '1-1' for key 'uq_enrollment_student_course'
  (Amina is already enrolled in Database Systems)

DELETE FROM courses WHERE course_id = 1;
→ ERROR 1451: Cannot delete or update a parent row: a foreign key constraint fails
  (Database Systems still has two active enrollments — ON DELETE RESTRICT held)

INSERT INTO enrollments (student_id, course_id, grade) VALUES (3, 3, 'Z');
→ ERROR 4025: CONSTRAINT `chk_enrollment_grade` failed

INSERT INTO enrollments (student_id, course_id, grade) VALUES (3, 3, NULL);
→ succeeds — NULL passes the CHECK (SQL's three-valued logic: the condition
  evaluates to UNKNOWN, not FALSE, for a NULL grade)
```

This mattered enough to verify rather than assume: `CHECK` constraints have a real,
well-known history of being *parsed but silently ignored* on older MySQL (anything
before 8.0.16) — a schema can look fully constrained on paper while quietly
accepting bad data. MariaDB (used here) has enforced `CHECK` since 10.2.1, but that's
exactly the kind of thing worth confirming empirically per engine rather than
carrying over as an assumption from one database to another.
