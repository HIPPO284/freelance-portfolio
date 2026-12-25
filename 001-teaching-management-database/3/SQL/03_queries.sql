USE TeachingManagementReact;
GO
SELECT * FROM dbo.students ORDER BY student_no;
SELECT * FROM dbo.teachers ORDER BY teacher_no;
SELECT * FROM dbo.courses ORDER BY course_code;
SELECT *,CASE WHEN score>=90 THEN N'优秀'
 WHEN score>=75 THEN N'良好' WHEN score>=60 THEN N'及格'
 WHEN score IS NULL THEN N'待录入' ELSE N'不及格' END AS score_level
FROM dbo.vw_student_transcript ORDER BY student_no,course_code;
SELECT * FROM dbo.vw_teacher_courses ORDER BY teacher_no;
SELECT * FROM dbo.vw_course_statistics ORDER BY course_code;
