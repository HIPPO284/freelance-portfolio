USE TeachingManagementWeb;
GO

-- 查看学生、教师、课程。
SELECT * FROM dbo.students ORDER BY student_no;
SELECT * FROM dbo.teachers ORDER BY teacher_no;
SELECT * FROM dbo.courses ORDER BY course_code;

-- 学生选课和成绩。
SELECT * FROM dbo.vw_student_transcript ORDER BY student_no,course_code;

-- 教师授课情况。
SELECT * FROM dbo.vw_teacher_courses ORDER BY teacher_no,course_code;

-- 各门课程的选课人数、平均分和及格人数。
SELECT * FROM dbo.vw_course_statistics ORDER BY course_code;

-- 查看教学班对应的课程和学期。
SELECT o.offering_id,c.course_name,o.term,o.section_no
FROM dbo.offerings o
JOIN dbo.courses c ON c.course_id=o.course_id
ORDER BY c.course_code,o.term,o.section_no;
