# EdTech Platform SQL Analytics Project

A simulated ed-tech platform database built to practice and showcase real-world SQL skills — schema design, data population, and analytical querying using JOINs, subqueries, window functions, CTEs, and views.

## 📌 Project Overview

This project models a small online education platform where **students** enroll in **courses**, courses are taught by **teachers**, and **marks** are recorded per subject per enrollment. The goal is to simulate a realistic relational database and extract meaningful business insights from it — the kind of analysis a real ed-tech company (student performance tracking, teacher effectiveness, regional trends) would need.

## 🗂️ Schema

**5 tables, fully normalized (3NF), connected via foreign keys:**

```
teachers (teacher_id PK)
    │
    └──< courses (course_id PK, teacher_id FK)
              │
              └──< enrollments (enrollment_id PK, student_id FK, course_id FK)
                        │
                        └──< marks (mark_id PK, enrollment_id FK)

students (student_id PK) ──< enrollments
```

| Table | Description |
|---|---|
| `students` | Student personal info (name, gender, DOB, contact, city) |
| `teachers` | Teacher name and department |
| `courses` | Course catalog, duration, and assigned teacher |
| `enrollments` | Mapping of which student enrolled in which course, and when |
| `marks` | Subject-wise marks recorded per enrollment |

## 📊 Dataset Size

| Table | Rows |
|---|---|
| teachers | 25 |
| courses | 35 |
| students | 210 |
| enrollments | 260 |
| marks | 260 |

## 📁 Files in this Repository

| File | Purpose |
|---|---|
| `schema.sql` | Table creation with primary/foreign key constraints |
| `seed_data.sql` | Bulk INSERT statements populating all 5 tables |
| `analysis_queries.sql` | 20+ analytical queries: JOINs, aggregations, subqueries, window functions, CTEs, and views |
| `er_diagram.png` | Entity-relationship diagram of the schema |

## 🔍 Sample Insights (from `analysis_queries.sql`)

**1. Top-performing courses by average marks**
```sql
SELECT c.course_name, ROUND(AVG(m.marks), 2) AS avg_marks
FROM marks m
JOIN enrollments e ON m.enrollment_id = e.enrollment_id
JOIN courses c ON e.course_id = c.course_id
GROUP BY c.course_name
ORDER BY avg_marks DESC;
```
→ Identifies which courses have the strongest student outcomes.

**2. Ranking students within each subject (Window Function)**
```sql
SELECT s.first_name, s.last_name, m.subject, m.marks,
       RANK() OVER (PARTITION BY m.subject ORDER BY m.marks DESC) AS subject_rank
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN marks m ON e.enrollment_id = m.enrollment_id;
```
→ Surfaces top performers per subject without a separate query per subject.

**3. Teacher performance tiers (CTE + CASE)**
```sql
WITH teacher_avg AS (
    SELECT t.teacher_name, AVG(m.marks) AS avg_marks
    FROM teachers t
    JOIN courses c ON t.teacher_id = c.teacher_id
    JOIN enrollments e ON c.course_id = e.course_id
    JOIN marks m ON e.enrollment_id = m.enrollment_id
    GROUP BY t.teacher_name
)
SELECT teacher_name, avg_marks,
    CASE
        WHEN avg_marks >= 85 THEN 'Excellent'
        WHEN avg_marks >= 70 THEN 'Good'
        ELSE 'Average'
    END AS performance_tier
FROM teacher_avg;
```
→ Classifies teachers into performance bands for management review.

*(Full list of 20+ queries in `analysis_queries.sql`, covering JOINs, GROUP BY/HAVING, correlated & nested subqueries, window functions, CTEs, and 2 reusable views.)*

## 🛠️ Tech Stack

- **MySQL 8.0** (Workbench)
- SQL concepts: DDL, DML, JOINs, Aggregations, Subqueries, Window Functions, CTEs, Views

## 🚀 How to Run

1. Run `schema.sql` to create the database structure
2. Run `seed_data.sql` to populate all tables
3. Run `analysis_queries.sql` to execute the analytical queries and views

## 📈 Future Enhancements

- Connect this dataset to **Power BI** for an interactive dashboard (enrollment trends, teacher performance, city-wise demand)
- Add stored procedures for automated monthly performance reports
- Expand schema with attendance and fee-payment tracking

## 👤 Author

**Sachin** — Mechanical Engineering background, transitioning into Data Engineering.
Connect: [GitHub Profile] | [LinkedIn]
