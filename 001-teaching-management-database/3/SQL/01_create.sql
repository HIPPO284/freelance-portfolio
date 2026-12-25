-- 在本机 SQL Server 执行；已有业务表时不会覆盖。
USE master;
GO
IF DB_ID(N'TeachingManagementReact') IS NULL CREATE DATABASE TeachingManagementReact;   --N 表示 Unicode 字符串
GO
USE TeachingManagementReact;
GO
SET XACT_ABORT ON; --遇到某些运行时错误时，让整个事务回滚
IF OBJECT_ID(N'dbo.students',N'U') IS NOT NULL
    THROW 51000, N'数据库已有学生表。为保护现有数据，停止初始化。', 1;

CREATE TABLE dbo.students (
 student_id bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_students PRIMARY KEY,
 student_no nvarchar(20) NOT NULL CONSTRAINT UQ_students_no UNIQUE,
 student_name nvarchar(50) NOT NULL,
 major nvarchar(100) NOT NULL,
 class_name nvarchar(50) NOT NULL,
 CONSTRAINT CK_students_text CHECK(LEN(TRIM(student_no))>0 AND LEN(TRIM(student_name))>0 AND LEN(TRIM(major))>0 AND LEN(TRIM(class_name))>0)
);
CREATE TABLE dbo.teachers (
 teacher_id bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_teachers PRIMARY KEY,
 teacher_no nvarchar(20) NOT NULL CONSTRAINT UQ_teachers_no UNIQUE,
 teacher_name nvarchar(50) NOT NULL,
 department nvarchar(100) NOT NULL,
 title nvarchar(50) NOT NULL,
 CONSTRAINT CK_teachers_text CHECK(LEN(TRIM(teacher_no))>0 AND LEN(TRIM(teacher_name))>0 AND LEN(TRIM(department))>0 AND LEN(TRIM(title))>0)
);
CREATE TABLE dbo.courses (
 course_id bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_courses PRIMARY KEY,
 course_code nvarchar(20) NOT NULL CONSTRAINT UQ_courses_code UNIQUE,
 course_name nvarchar(100) NOT NULL,
 credits decimal(4,1) NOT NULL CONSTRAINT CK_courses_credits CHECK(credits>0 AND credits<=30),
 class_hours int NOT NULL CONSTRAINT CK_courses_hours CHECK(class_hours>0 AND class_hours<=1000),
 CONSTRAINT CK_courses_text CHECK(LEN(TRIM(course_code))>0 AND LEN(TRIM(course_name))>0)
);
CREATE TABLE dbo.course_responsibilities (
 course_id bigint NOT NULL CONSTRAINT FK_responsibility_course REFERENCES dbo.courses(course_id),
 teacher_id bigint NOT NULL CONSTRAINT FK_responsibility_teacher REFERENCES dbo.teachers(teacher_id),
 CONSTRAINT PK_course_responsibilities PRIMARY KEY(course_id,teacher_id)
);
CREATE INDEX IX_responsibility_teacher ON dbo.course_responsibilities(teacher_id);
CREATE TABLE dbo.offerings (
 offering_id bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_offerings PRIMARY KEY,
 course_id bigint NOT NULL CONSTRAINT FK_offering_course REFERENCES dbo.courses(course_id),
 semester nvarchar(30) NOT NULL,
 offering_name nvarchar(100) NOT NULL,
 CONSTRAINT UQ_offering_section UNIQUE(course_id,semester,offering_name),
 CONSTRAINT CK_offering_text CHECK(LEN(TRIM(semester))>0 AND LEN(TRIM(offering_name))>0)
);
CREATE TABLE dbo.offering_teachers (
 offering_id bigint NOT NULL CONSTRAINT FK_ot_offering REFERENCES dbo.offerings(offering_id),
 teacher_id bigint NOT NULL CONSTRAINT FK_ot_teacher REFERENCES dbo.teachers(teacher_id),
 CONSTRAINT PK_offering_teachers PRIMARY KEY(offering_id,teacher_id)
);
CREATE INDEX IX_ot_teacher ON dbo.offering_teachers(teacher_id);
CREATE TABLE dbo.enrollments (
 enrollment_id bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_enrollments PRIMARY KEY,
 student_id bigint NOT NULL CONSTRAINT FK_enrollment_student REFERENCES dbo.students(student_id),
 offering_id bigint NOT NULL CONSTRAINT FK_enrollment_offering REFERENCES dbo.offerings(offering_id),
 score decimal(5,2) NULL CONSTRAINT CK_enrollment_grade CHECK(score>=0 AND score<=100),
 CONSTRAINT UQ_enrollment_student_offering UNIQUE(student_id,offering_id)
);
CREATE INDEX IX_enrollment_offering ON dbo.enrollments(offering_id) INCLUDE(score);
GO
CREATE OR ALTER TRIGGER dbo.tr_enrollment_rules ON dbo.enrollments
AFTER INSERT, UPDATE AS
BEGIN
 SET NOCOUNT ON;
 -- 锁定本次涉及的学生，使不同教学班上的并发选课也遵守“一人一课”。
 DECLARE @locked bigint;
 SELECT @locked=COUNT_BIG(*) FROM dbo.students s WITH(UPDLOCK,HOLDLOCK)
 JOIN (SELECT DISTINCT student_id FROM inserted) i ON i.student_id=s.student_id;
 IF EXISTS (
   SELECT e.student_id,o.course_id FROM dbo.enrollments e
   JOIN dbo.offerings o ON o.offering_id=e.offering_id
   WHERE e.student_id IN(SELECT student_id FROM inserted)
   GROUP BY e.student_id,o.course_id HAVING COUNT_BIG(*)>1
 ) THROW 51001,N'同一学生不能重复选修同一课程。',1;
 IF EXISTS(SELECT 1 FROM inserted i WHERE NOT EXISTS(
   SELECT 1 FROM dbo.offering_teachers ot WITH(HOLDLOCK) WHERE ot.offering_id=i.offering_id
 )) THROW 51002,N'教学班尚未安排授课教师，不能选课。',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.tr_offering_course_guard ON dbo.offerings
AFTER UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF UPDATE(course_id) AND EXISTS(
   SELECT 1 FROM inserted i JOIN deleted d ON i.offering_id=d.offering_id
   JOIN dbo.enrollments e ON e.offering_id=i.offering_id WHERE i.course_id<>d.course_id
 ) THROW 51003,N'教学班已有选课记录，不能变更所属课程。',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.tr_keep_assigned_teacher ON dbo.offering_teachers
AFTER DELETE, UPDATE AS
BEGIN
 SET NOCOUNT ON;
 -- 与选课校验的范围锁配合，避免并发删除最后一名教师后留下无教师选课。
 IF EXISTS(SELECT 1 FROM deleted d
   WHERE EXISTS(SELECT 1 FROM dbo.enrollments e WHERE e.offering_id=d.offering_id)
   AND NOT EXISTS(SELECT 1 FROM dbo.offering_teachers ot WITH(UPDLOCK,HOLDLOCK) WHERE ot.offering_id=d.offering_id)
 ) THROW 51004,N'该教学班已有选课记录，必须保留至少一名授课教师。',1;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_EnrollStudent
 @student_id bigint, @offering_id bigint, @score decimal(5,2)=NULL
AS
BEGIN
 SET NOCOUNT ON;
 SET XACT_ABORT ON;
 BEGIN TRY
  BEGIN TRANSACTION;
  DECLARE @student bigint;
  SELECT @student=student_id FROM dbo.students WITH(UPDLOCK,HOLDLOCK) WHERE student_id=@student_id;
  IF @student IS NULL THROW 51005,N'学生不存在。',1;
  INSERT dbo.enrollments(student_id,offering_id,score) VALUES(@student_id,@offering_id,@score);
  COMMIT TRANSACTION;
 END TRY
 BEGIN CATCH  --出错
  IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;   -- 若仍有活动事务则回滚
  THROW; -- 错误交java
 END CATCH
END;
GO
CREATE OR ALTER VIEW dbo.vw_student_transcript AS
 SELECT s.student_no,s.student_name,c.course_code,c.course_name,o.semester,o.offering_name,c.credits,e.score
 FROM dbo.enrollments e JOIN dbo.students s ON e.student_id=s.student_id
 JOIN dbo.offerings o ON e.offering_id=o.offering_id JOIN dbo.courses c ON o.course_id=c.course_id;
GO
CREATE OR ALTER VIEW dbo.vw_teacher_courses AS
 SELECT t.teacher_no,t.teacher_name,c.course_code,c.course_name,o.semester,o.offering_name
 FROM dbo.offering_teachers ot JOIN dbo.teachers t ON t.teacher_id=ot.teacher_id
 JOIN dbo.offerings o ON o.offering_id=ot.offering_id JOIN dbo.courses c ON c.course_id=o.course_id;
GO
CREATE OR ALTER VIEW dbo.vw_course_statistics AS
 SELECT c.course_code,c.course_name,COUNT(e.enrollment_id) AS enrollment_count,
 COUNT(e.score) AS graded_count,CAST(AVG(e.score) AS decimal(5,2)) AS average_grade,
 SUM(CASE WHEN e.score>=60 THEN 1 ELSE 0 END) AS passed_count
 FROM dbo.courses c LEFT JOIN dbo.offerings o ON o.course_id=c.course_id
 LEFT JOIN dbo.enrollments e ON e.offering_id=o.offering_id
 GROUP BY c.course_code,c.course_name;

GO
-- 数据库级角色模板。先由管理员为客户的 Windows 账户创建登录和数据库用户，
-- 再加入此角色；不要把日常用户授予 sysadmin 或 db_owner。
IF DATABASE_PRINCIPAL_ID(N'teaching_operator') IS NULL CREATE ROLE teaching_operator;
GRANT SELECT,INSERT,UPDATE,DELETE ON dbo.students TO teaching_operator;
GRANT SELECT,INSERT,UPDATE,DELETE ON dbo.teachers TO teaching_operator;
GRANT SELECT,INSERT,UPDATE,DELETE ON dbo.courses TO teaching_operator;
GRANT SELECT,INSERT,UPDATE,DELETE ON dbo.course_responsibilities TO teaching_operator;
GRANT SELECT,INSERT,UPDATE,DELETE ON dbo.offerings TO teaching_operator;
GRANT SELECT,INSERT,UPDATE,DELETE ON dbo.offering_teachers TO teaching_operator;
GRANT SELECT,INSERT,UPDATE,DELETE ON dbo.enrollments TO teaching_operator;
GRANT EXECUTE ON dbo.usp_EnrollStudent TO teaching_operator;
GRANT SELECT ON dbo.vw_student_transcript TO teaching_operator;
GRANT SELECT ON dbo.vw_teacher_courses TO teaching_operator;
GRANT SELECT ON dbo.vw_course_statistics TO teaching_operator;
