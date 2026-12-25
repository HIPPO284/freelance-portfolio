USE TeachingManagement;
GO

-- 表变量
DECLARE @NewStudents TABLE (
    student_no NVARCHAR(20) NOT NULL,
    student_name NVARCHAR(50) NOT NULL,
    major NVARCHAR(100) NOT NULL,
    class_name NVARCHAR(50) NOT NULL
);

INSERT INTO @NewStudents(student_no,student_name,major,class_name)
VALUES
(N'S2026001',N'刘子轩',N'计算机科学与技术',N'计科一班'),
(N'S2026002',N'陈宇泽',N'计算机科学与技术',N'计科一班'),
(N'S2026003',N'王浩辰',N'计算机科学与技术',N'计科一班'),
(N'S2026004',N'李沐阳',N'软件工程',N'软件一班'),
(N'S2026005',N'张梓豪',N'软件工程',N'软件一班'),
(N'S2026006',N'李铭江',N'软件工程',N'软件一班'),
(N'S2026007',N'吴嘉诚',N'大数据技术',N'软件一班'),
(N'S2026008',N'郑思远',N'大数据技术',N'计科一班'),
(N'S2026009',N'林浩宇',N'人工智能',N'计科一班'),
(N'S2026010',N'黄梓恒',N'网络工程',N'软件一班'),
(N'S2026011',N'江承宇',N'计算机科学与技术',N'计科一班'),
(N'S2026012',N'傅景行',N'软件工程',N'软件一班'),
(N'S2026013',N'林嘉宁',N'大数据技术',N'软件一班'),
(N'S2026014',N'司梓萌',N'人工智能',N'计科一班'),
(N'S2026015',N'宋沐辰',N'网络工程',N'计科一班'),
(N'S2026016',N'程亦扬',N'计算机科学与技术',N'软件一班'),
(N'S2026017',N'裴俊彦',N'软件工程',N'软件一班'),
(N'S2026018',N'李知瞳',N'大数据技术',N'计科一班'),
(N'S2026019',N'邱昱帆',N'人工智能',N'软件一班'),
(N'S2026020',N'温景然',N'网络工程',N'计科一班'),
(N'S2026021',N'张嘉树',N'软件工程',N'软件一班'),
(N'S2026022',N'林若曦',N'软件工程',N'计科一班'),
(N'S2026023',N'夏语萱',N'计算机科学与技术',N'计科一班'),
(N'S2026024',N'温知予',N'大数据技术',N'软件一班'),
(N'S2026025',N'方星瑶',N'人工智能',N'软件一班'),
(N'S2026026',N'姚清禾',N'网络工程',N'计科一班'),
(N'S2026027',N'唐欣冉',N'软件工程',N'计科一班'),
(N'S2026028',N'贺语茉',N'计算机科学与技术',N'软件一班'),
(N'S2026029',N'孟星辞',N'人工智能',N'软件一班'),
(N'S2026030',N'向晚晴',N'大数据技术',N'计科一班');

SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;

    -- 一次检查整批学号：本批数据内部也不能有重复。
    IF EXISTS (
        SELECT student_no
        FROM @NewStudents
        GROUP BY student_no
        HAVING COUNT(*) > 1
    )
    BEGIN
        THROW 51011, N'导入失败：本批学生数据包含重复学号。', 1;
    END;

    -- 与已有学生比较，任意一个学号已存在，就拒绝整批导入。
    -- s 是正式学生表的别名，n 是本批学生表变量的别名。
    IF EXISTS (
        SELECT 1
        FROM dbo.students AS s WITH (UPDLOCK, HOLDLOCK)
        JOIN @NewStudents AS n ON n.student_no = s.student_no
    )
    BEGIN
        THROW 51012, N'导入失败：有学号已存在，不能覆盖原学生，请核对数据。', 1;
    END;

    INSERT INTO dbo.students(student_no,student_name,major,class_name)
    SELECT student_no,student_name,major,class_name
    FROM @NewStudents;

    -- 继续导入教师、课程和关联记录；任意一步失败，全部回滚。
INSERT dbo.teachers(teacher_no,teacher_name,department,title)
VALUES
(N'T001',N'周建国',N'计算机学院',N'副教授'),
(N'T002',N'吴桂兰',N'计算机学院',N'教授'),
(N'T003',N'赵文军',N'软件工程学院',N'讲师'),
(N'T004',N'徐丽萍',N'人工智能学院',N'副教授'),
(N'T005',N'马正华',N'大数据学院',N'助教');

INSERT dbo.courses(course_code,course_name,credits,class_hours)
VALUES
(N'CS101',N'Java程序设计',3.0,48),
(N'CS201',N'数据库原理',3.5,56),
(N'CS202',N'数据结构',4.0,64),
(N'CS203',N'计算机网络',3.0,48),
(N'CS204',N'操作系统原理',4.0,64);

INSERT dbo.course_responsibilities(course_id,teacher_id)
SELECT c.course_id, t.teacher_id
FROM dbo.courses c CROSS JOIN dbo.teachers t
WHERE
    (c.course_code = N'CS101' AND t.teacher_no = N'T001')
   OR (c.course_code = N'CS201' AND t.teacher_no = N'T002')
   OR (c.course_code = N'CS202' AND t.teacher_no = N'T003')
   OR (c.course_code = N'CS203' AND t.teacher_no = N'T004')
   OR (c.course_code = N'CS204' AND t.teacher_no = N'T005');

INSERT dbo.offerings(course_id,term,section_no)
SELECT course_id, N'2026秋季', N'01'
FROM dbo.courses;

INSERT dbo.offering_teachers(offering_id,teacher_id)
SELECT o.offering_id, r.teacher_id
FROM dbo.offerings o
         JOIN dbo.course_responsibilities r ON r.course_id = o.course_id;

INSERT dbo.enrollments(student_id,offering_id,grade)
SELECT
    s.student_id,
    o.offering_id,
    CASE
        WHEN c.course_code = N'CS201' THEN 82.00
        WHEN c.course_code = N'CS202' THEN 74.00
        WHEN c.course_code = N'CS101' THEN 65.00
        WHEN c.course_code = N'CS203' THEN 53.00
        WHEN c.course_code = N'CS204' THEN NULL
        ELSE 60.00
        END
FROM dbo.students s
         CROSS JOIN dbo.offerings o
         JOIN dbo.courses c ON c.course_id = o.course_id
WHERE s.student_no BETWEEN N'S2026001' AND N'S2026030';

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
    BEGIN
        ROLLBACK TRANSACTION;
    END;
    THROW;
END CATCH;
GO
