-- ================================================================
-- ANALYTICAL QUERIES — Ed-Tech Platform SQL Portfolio Project
-- Database: project
-- Tables: students, teachers, courses, enrollments, marks
-- ================================================================


-- ================================================================
-- SECTION 1: BASIC JOINS
-- ================================================================

-- 1.1 List all students with the courses they enrolled in
SELECT s.first_name, s.last_name, c.course_name, e.enrollment_date
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN courses c ON e.course_id = c.course_id
ORDER BY s.student_id;

-- 1.2 List each course with its teacher and department
SELECT c.course_name, t.teacher_name, t.department
FROM courses c
JOIN teachers t ON c.teacher_id = t.teacher_id;

-- 1.3 Full report: student + course + teacher + marks
SELECT s.first_name, s.last_name, c.course_name, t.teacher_name,
       m.subject, m.marks
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN courses c ON e.course_id = c.course_id
JOIN teachers t ON c.teacher_id = t.teacher_id
JOIN marks m ON e.enrollment_id = m.enrollment_id
ORDER BY s.student_id;

-- 1.4 LEFT JOIN — find students who enrolled but have no marks entered yet
SELECT s.first_name, s.last_name, c.course_name
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON e.course_id = c.course_id
LEFT JOIN marks m ON e.enrollment_id = m.enrollment_id
WHERE m.mark_id IS NULL;


-- ================================================================
-- SECTION 2: AGGREGATION (GROUP BY / HAVING)
-- ================================================================

-- 2.1 Average marks per course
SELECT c.course_name, ROUND(AVG(m.marks), 2) AS avg_marks
FROM marks m
JOIN enrollments e ON m.enrollment_id = e.enrollment_id
JOIN courses c ON e.course_id = c.course_id
GROUP BY c.course_name
ORDER BY avg_marks DESC;

-- 2.2 Average marks per teacher (across all their courses)
SELECT t.teacher_name, ROUND(AVG(m.marks), 2) AS avg_marks,
       COUNT(m.mark_id) AS total_marks_recorded
FROM teachers t
JOIN courses c ON t.teacher_id = c.teacher_id
JOIN enrollments e ON c.course_id = e.course_id
JOIN marks m ON e.enrollment_id = m.enrollment_id
GROUP BY t.teacher_name
ORDER BY avg_marks DESC;

-- 2.3 Number of enrollments per city
SELECT s.city, COUNT(*) AS total_enrollments
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
GROUP BY s.city
ORDER BY total_enrollments DESC;

-- 2.4 Courses with more than 8 enrollments (HAVING)
SELECT c.course_name, COUNT(*) AS total_enrollments
FROM courses c
JOIN enrollments e ON c.course_id = e.course_id
GROUP BY c.course_name
HAVING COUNT(*) > 8
ORDER BY total_enrollments DESC;

-- 2.5 Gender-wise average performance
SELECT s.gender, ROUND(AVG(m.marks), 2) AS avg_marks
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN marks m ON e.enrollment_id = m.enrollment_id
GROUP BY s.gender;


-- ================================================================
-- SECTION 3: SUBQUERIES
-- ================================================================

-- 3.1 Students scoring above the overall average marks
SELECT s.first_name, s.last_name, m.subject, m.marks
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN marks m ON e.enrollment_id = m.enrollment_id
WHERE m.marks > (SELECT AVG(marks) FROM marks)
ORDER BY m.marks DESC;

-- 3.2 Courses taught by teachers in the 'Computer Science' department
SELECT course_name
FROM courses
WHERE teacher_id IN (
    SELECT teacher_id FROM teachers WHERE department = 'Computer Science'
);

-- 3.3 Students who scored the maximum marks in their subject
SELECT s.first_name, s.last_name, m.subject, m.marks
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN marks m ON e.enrollment_id = m.enrollment_id
WHERE (m.subject, m.marks) IN (
    SELECT subject, MAX(marks)
    FROM marks
    GROUP BY subject
);

-- 3.4 Cities with more enrollments than the average city enrollment count
SELECT city, total FROM (
    SELECT s.city, COUNT(*) AS total
    FROM students s
    JOIN enrollments e ON s.student_id = e.student_id
    GROUP BY s.city
) city_counts
WHERE total > (
    SELECT AVG(cnt) FROM (
        SELECT COUNT(*) AS cnt
        FROM students s
        JOIN enrollments e ON s.student_id = e.student_id
        GROUP BY s.city
    ) avg_calc
);


-- ================================================================
-- SECTION 4: WINDOW FUNCTIONS
-- ================================================================

-- 4.1 Rank students within each subject by marks (highest first)
SELECT s.first_name, s.last_name, m.subject, m.marks,
       RANK() OVER (PARTITION BY m.subject ORDER BY m.marks DESC) AS subject_rank
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN marks m ON e.enrollment_id = m.enrollment_id
ORDER BY m.subject, subject_rank;

-- 4.2 Top 3 scorers per course
SELECT * FROM (
    SELECT c.course_name, s.first_name, s.last_name, m.marks,
           DENSE_RANK() OVER (PARTITION BY c.course_id ORDER BY m.marks DESC) AS rnk
    FROM courses c
    JOIN enrollments e ON c.course_id = e.course_id
    JOIN students s ON e.student_id = s.student_id
    JOIN marks m ON e.enrollment_id = m.enrollment_id
) ranked
WHERE rnk <= 3;

-- 4.3 Running total of enrollments over time
SELECT enrollment_date, COUNT(*) AS daily_enrollments,
       SUM(COUNT(*)) OVER (ORDER BY enrollment_date) AS running_total
FROM enrollments
GROUP BY enrollment_date
ORDER BY enrollment_date;

-- 4.4 Difference between each student's marks and the subject average
SELECT s.first_name, s.last_name, m.subject, m.marks,
       ROUND(m.marks - AVG(m.marks) OVER (PARTITION BY m.subject), 2) AS diff_from_avg
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN marks m ON e.enrollment_id = m.enrollment_id
ORDER BY m.subject, diff_from_avg DESC;


-- ================================================================
-- SECTION 5: CTEs (Common Table Expressions)
-- ================================================================

-- 5.1 CTE: course-wise average, then filter courses above overall average
WITH course_avg AS (
    SELECT c.course_id, c.course_name, AVG(m.marks) AS avg_marks
    FROM courses c
    JOIN enrollments e ON c.course_id = e.course_id
    JOIN marks m ON e.enrollment_id = m.enrollment_id
    GROUP BY c.course_id, c.course_name
)
SELECT course_name, ROUND(avg_marks, 2) AS avg_marks
FROM course_avg
WHERE avg_marks > (SELECT AVG(avg_marks) FROM course_avg)
ORDER BY avg_marks DESC;

-- 5.2 CTE: student total & average marks across all their subjects
WITH student_scores AS (
    SELECT s.student_id, s.first_name, s.last_name,
           COUNT(m.mark_id) AS subjects_taken,
           SUM(m.marks) AS total_marks,
           AVG(m.marks) AS avg_marks
    FROM students s
    JOIN enrollments e ON s.student_id = e.student_id
    JOIN marks m ON e.enrollment_id = m.enrollment_id
    GROUP BY s.student_id, s.first_name, s.last_name
)
SELECT first_name, last_name, subjects_taken, total_marks, ROUND(avg_marks, 2) AS avg_marks
FROM student_scores
ORDER BY avg_marks DESC
LIMIT 10;

-- 5.3 Multi-step CTE: teacher performance tier (Excellent / Good / Average)
WITH teacher_avg AS (
    SELECT t.teacher_id, t.teacher_name, AVG(m.marks) AS avg_marks
    FROM teachers t
    JOIN courses c ON t.teacher_id = c.teacher_id
    JOIN enrollments e ON c.course_id = e.course_id
    JOIN marks m ON e.enrollment_id = m.enrollment_id
    GROUP BY t.teacher_id, t.teacher_name
)
SELECT teacher_name, ROUND(avg_marks, 2) AS avg_marks,
    CASE
        WHEN avg_marks >= 85 THEN 'Excellent'
        WHEN avg_marks >= 70 THEN 'Good'
        ELSE 'Average'
    END AS performance_tier
FROM teacher_avg
ORDER BY avg_marks DESC;


-- ================================================================
-- SECTION 6: VIEWS (reusable saved queries)
-- ================================================================

-- 6.1 View: full student performance report
CREATE OR REPLACE VIEW student_performance_view AS
SELECT s.student_id, s.first_name, s.last_name, s.city,
       c.course_name, t.teacher_name, m.subject, m.marks
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN courses c ON e.course_id = c.course_id
JOIN teachers t ON c.teacher_id = t.teacher_id
JOIN marks m ON e.enrollment_id = m.enrollment_id;

-- Usage: SELECT * FROM student_performance_view WHERE city = 'Ahmedabad';

-- 6.2 View: course summary (enrollment count + avg marks)
CREATE OR REPLACE VIEW course_summary_view AS
SELECT c.course_name, t.teacher_name,
       COUNT(DISTINCT e.enrollment_id) AS total_enrollments,
       ROUND(AVG(m.marks), 2) AS avg_marks
FROM courses c
JOIN teachers t ON c.teacher_id = t.teacher_id
JOIN enrollments e ON c.course_id = e.course_id
JOIN marks m ON e.enrollment_id = m.enrollment_id
GROUP BY c.course_name, t.teacher_name;

-- Usage: SELECT * FROM course_summary_view ORDER BY avg_marks DESC;
