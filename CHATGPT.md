CHATGPT.md — Edu Result Supabase Reference
> Purpose: project-specific reference for ChatGPT when helping with the `edu_result` project.
> This file records Supabase details explicitly shared by the project owner. Treat it as a working reference, not as a substitute for checking the live database.
1. Project database overview
   Backend database: Supabase (PostgreSQL).
   The application currently manages results for Classes 1–10.
   Current user roles: Admin and Teacher.
   Do not invent table columns, IDs, constraints, or relationships. If a task depends on live schema details, ask for a fresh schema/query result.
2. `classes` table
   The user shared these rows:
   class_id	class_name
   1	Class 1
   2	Class 2
   3	Class 3
   4	Class 4
   5	Class 5
   6	Class 6
   7	Class 7
   8	Class 8
   9	Class 9
   10	Class 10
   Known columns from the shared query output:
   `class_id`
   `class_name`
   `created_at`
3. `subjects` table — existing subject catalogue
   The user shared the following existing rows. Reuse these IDs when assigning subjects to classes; do not create duplicate subject records unless explicitly requested.
   subject_id	subject_name
   1	কুরআন মাজিদ ও তাজভিদ
   2	হাদিস শরিফ
   3	আরবি ১ম পত্র
   4	আরবি ২য় পত্র
   5	আকাইদ ও ফিকহ
   6	বাংলা ১ম পত্র
   7	বাংলা ২য় পত্র
   8	ইংরেজি ১ম পত্র
   9	ইংরেজি ২য় পত্র
   10	গণিত
   11	বাংলাদেশ ও বিশ্বপরিচয়
   12	তথ্য ও যোগাযোগ প্রযুক্তি
   13	ইসলামের ইতিহাস
   14	কৃষিশিক্ষা
   15	গার্হস্থ্য বিজ্ঞান
   16	শারীরিক শিক্ষা ও স্বাস্থ্য
   23	বিজ্ঞান
   31	পৌরনীতি ও নাগরিকতা
   32	আদ-দুরুসুল আরাবিয়্যাহ
   33	আমার বাংলা বই
   34	প্রাথমিক গণিত
   35	বাংলা
   36	ইংরেজি
   Known columns from the shared query output:
   `subject_id`
   `subject_name`
   `created_at`
   Note: IDs 17–22 and 24–30 were not present in the result shared in this conversation. Do not assume they exist or are available.
4. `class_subjects` table
   This table links classes to subjects.
   Known from project discussion:
   `class_id` identifies a row in `classes`.
   `subject_id` identifies a row in `subjects`.
   The project has previously used mark-distribution fields:
   `mcq_max`
   `written_max`
   `practical_max`
   Previously discussed/known column names also include `class_subject_id` and `created_at`. Verify the live table before relying on exact nullability, defaults, constraints, or the complete column list.
   Class 3 assignment
   The user confirmed that `class_id = 3` is `Class 3`.
   Initially, this query returned no rows:
```sql
SELECT *
FROM class_subjects
WHERE class_id = 3;
```
The following INSERT then completed successfully. It assigned the existing subject records to Class 3:
class_id	subject_id	subject_name
3	33	আমার বাংলা বই
3	36	ইংরেজি
3	34	প্রাথমিক গণিত
3	23	বিজ্ঞান
3	11	বাংলাদেশ ও বিশ্বপরিচয়
3	1	কুরআন মাজিদ ও তাজভিদ
3	5	আকাইদ ও ফিকহ
3	32	আদ-দুরুসুল আরাবিয়্যাহ
Successful SQL used:
```sql
INSERT INTO class_subjects (class_id, subject_id)
SELECT 3, s.subject_id
FROM subjects s
WHERE s.subject_id IN (33, 36, 34, 23, 11, 1, 5, 32)
AND NOT EXISTS (
    SELECT 1
    FROM class_subjects cs
    WHERE cs.class_id = 3
      AND cs.subject_id = s.subject_id
);
```
Verification query:
```sql
SELECT
    c.class_name,
    s.subject_id,
    s.subject_name
FROM class_subjects cs
JOIN classes c ON c.class_id = cs.class_id
JOIN subjects s ON s.subject_id = cs.subject_id
WHERE cs.class_id = 3
ORDER BY s.subject_id;
```
Expected result: the eight Class 3 subject assignments listed above.
5. Useful inspection queries
   List all classes
```sql
SELECT *
FROM classes
ORDER BY class_id;
```
List all existing subjects
```sql
SELECT *
FROM subjects
ORDER BY subject_id;
```
List subjects assigned to one class
Change `3` to the required class ID:
```sql
SELECT
    c.class_name,
    s.subject_id,
    s.subject_name
FROM class_subjects cs
JOIN classes c ON c.class_id = cs.class_id
JOIN subjects s ON s.subject_id = cs.subject_id
WHERE cs.class_id = 3
ORDER BY s.subject_id;
```
Inspect the actual `class_subjects` columns
```sql
SELECT
    column_name,
    data_type,
    is_nullable,
    column_default
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'class_subjects'
ORDER BY ordinal_position;
```
6. Rules for future ChatGPT assistance
   Use the existing `subjects` catalogue and its IDs when assigning subjects.
   Do not insert a subject into `subjects` merely to assign it to a class.
   Use `class_subjects` for class-to-subject assignments.
   Make assignment SQL duplicate-safe where practical.
   Do not assume every class has the same subjects.
   Do not assume all subjects use MCQ, written/theory, and practical marks.
   Do not invent mark maxima. Verify the board's applicable curriculum and the project's configured values before writing mark-distribution SQL.
   Before changing schema or writing destructive SQL, inspect the live schema and explain the impact.
   The Class 3 assignment above is confirmed successful; do not treat other class assignments as confirmed unless the user supplies their results.
   When new database details are shared, update this file so it remains the project's reference.
---
Last updated: 2026-11-25