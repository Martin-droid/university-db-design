# Schema Design

## Entity-relationship diagram

```mermaid
erDiagram
    INSTRUCTORS ||--o{ COURSES : teaches
    STUDENTS ||--o{ ENROLLMENTS : enrolls
    COURSES ||--o{ ENROLLMENTS : has

    INSTRUCTORS {
        int instructor_id PK
        varchar name
        varchar department
    }
    STUDENTS {
        int student_id PK
        varchar name
        varchar email UK
        int age "CHECK > 17"
    }
    COURSES {
        int course_id PK
        varchar title UK
        int credits "CHECK > 0"
        int instructor_id FK
    }
    ENROLLMENTS {
        int enrollment_id PK
        int student_id FK
        int course_id FK
        char grade "CHECK IN (A,B,C,D,F) or NULL"
    }
```

One instructor teaches many courses; one course has many enrolled students; one
student has many enrollments. `ENROLLMENTS` is the associative entity resolving the
many-to-many between `STUDENTS` and `COURSES` — the classic junction-table pattern,
and the only structurally interesting normalization decision in this schema.

## Normalization, one form at a time

**1NF — every column atomic.** No repeating groups anywhere: a student doesn't have
a comma-separated list of course IDs, a course doesn't have an array of enrolled
students. Every many-valued relationship is expressed as *rows*, in `enrollments`,
not as a multi-valued column on either side.

**2NF — no partial dependency on a composite key.** The only place this could bite
is `enrollments`, since it's the table that exists to represent a relationship
between two other tables. It uses a single-column surrogate key
(`enrollment_id`), not a composite `(student_id, course_id)` primary key — so 2NF is
satisfied trivially, every non-key column depends on the whole (single-column) key.
The uniqueness `(student_id, course_id)` is still enforced, just as a `UNIQUE`
constraint rather than the primary key itself: a student can't enroll in the same
course twice, but the row's *identity* doesn't depend on knowing both foreign keys
at once. This also makes the table easier to extend later — anything that needs to
reference "this specific enrollment" (attendance, a grade-change audit log) gets a
single foreign key instead of a two-column one.

**3NF — no transitive dependency.** This is the constraint that actually shaped the
schema, in two places:

- `courses` stores `instructor_id`, never `instructor_name`. If it stored both, the
  instructor's name would depend on `course_id` only *through* `instructor_id` — a
  transitive dependency, and a duplication bug waiting to happen (rename an
  instructor, and now every course row needs updating in lockstep, or the data
  disagrees with itself). The name lives in exactly one place — `instructors` — and
  Step 4's query 2 reaches it with a `JOIN`.
- `enrollments` stores `student_id`/`course_id`, never `student_name`/`course_title`/
  `credits`. Same reasoning: those attributes depend on the student or course, not on
  the enrollment itself, so they don't belong on this table at all.

`department` living directly on `instructors` is *not* a 3NF violation — it's a
single attribute that depends only on `instructor_id`, nothing else. It would
become one if the schema needed department-level attributes of its own (a
department budget, a head instructor, a building) — at that point `department`
should become its own table with `instructors.department_id` as the foreign key.
Out of scope here: the brief's entity list doesn't ask for department-level data
beyond the name, so introducing that table now would be normalizing further than
the actual requirements call for.

## Constraint choices, and why

| Constraint | Where | Reasoning |
|---|---|---|
| `age > 17` | `students.age` | The brief's own example; enrolling a school-age student isn't a real case this schema needs to represent |
| `email UNIQUE` | `students.email` | An institution can't tell two students with the same email apart for login/communication purposes |
| `title UNIQUE` | `courses.title` | Keeps "the course called Database Systems" unambiguous for Step 4's query 1, which looks courses up by name rather than by ID |
| `credits > 0` | `courses.credits` | A course cannot carry zero or negative credit weight |
| `UNIQUE (student_id, course_id)` | `enrollments` | A student can't enroll in the same course twice — the case a naive schema forgets to prevent |
| `grade IN ('A','B','C','D','F')` | `enrollments.grade` | Restricts grade to real letter grades; `NULL` still passes (SQL's three-valued logic — a `CHECK` only rejects rows where the condition evaluates to `FALSE`, not `UNKNOWN`), representing "enrolled, not yet graded" |
| `ON DELETE RESTRICT` | `courses.instructor_id`, `enrollments.course_id` | Protects institutionally significant records — you can't delete an instructor out from under a course they teach, or a course out from under students' transcripts, without dealing with the dependency first |
| `ON DELETE CASCADE` | `enrollments.student_id` | The opposite case: if a student record is removed entirely, their enrollment history is meaningless without them and should go with it |

Every one of these was actually tested against a real MariaDB instance to confirm
it's enforced, not just declared — see [`README.md`](../README.md) for the runs.
