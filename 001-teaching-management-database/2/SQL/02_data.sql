USE TeachingManagementWeb;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @NewStudents TABLE (
 student_no nvarchar(20) NOT NULL,
 student_name nvarchar(50) NOT NULL,
 major nvarchar(100) NOT NULL,
 class_name nvarchar(50) NOT NULL
);
INSERT @NewStudents(student_no,student_name,major,class_name) VALUES
    (N'W2608001',N'许承泽',N'信息工程',N'信息26甲班'),
    (N'W2608002',N'何书宁',N'信息工程',N'信息26甲班'),
    (N'W2608003',N'孟景行',N'信息工程',N'信息26甲班'),
    (N'W2608004',N'邵雨桐',N'信息工程',N'信息26甲班'),
    (N'W2608005',N'魏思源',N'信息工程',N'信息26甲班'),
    (N'W2608006',N'赵清越',N'信息工程',N'信息26甲班'),
    (N'W2608007',N'冯亦宁',N'信息工程',N'信息26甲班'),
    (N'W2608008',N'孔嘉树',N'信息工程',N'信息26甲班'),
    (N'W2608009',N'柏云舒',N'信息工程',N'信息26甲班'),
    (N'W2608010',N'施远航',N'信息工程',N'信息26甲班'),
    (N'W2608011',N'戴若安',N'信息工程',N'信息26甲班'),
    (N'W2608012',N'熊知夏',N'信息工程',N'信息26甲班'),
    (N'W2608013',N'侯明哲',N'信息工程',N'信息26甲班'),
    (N'W2608014',N'石语澄',N'信息工程',N'信息26甲班'),
    (N'W2608015',N'金辰宇',N'信息工程',N'信息26甲班'),
    (N'W2608016',N'郝可欣',N'信息工程',N'信息26甲班'),
    (N'W2608017',N'钱景舟',N'信息工程',N'信息26甲班'),
    (N'W2608018',N'田诗涵',N'信息工程',N'信息26甲班'),
    (N'W2608019',N'龚宇恒',N'信息工程',N'信息26甲班'),
    (N'W2608020',N'邱安然',N'信息工程',N'信息26甲班'),
    (N'W2608021',N'崔墨轩',N'软件工程',N'软件26乙班'),
    (N'W2608022',N'马依琳',N'软件工程',N'软件26乙班'),
    (N'W2608023',N'姚星河',N'软件工程',N'软件26乙班'),
    (N'W2608024',N'潘楚宁',N'软件工程',N'软件26乙班'),
    (N'W2608025',N'邢浩然',N'软件工程',N'软件26乙班'),
    (N'W2608026',N'万书瑶',N'软件工程',N'软件26乙班'),
    (N'W2608027',N'秦朗宁',N'软件工程',N'软件26乙班'),
    (N'W2608028',N'谭沐辰',N'软件工程',N'软件26乙班'),
    (N'W2608029',N'余嘉禾',N'软件工程',N'软件26乙班'),
    (N'W2608030',N'夏允之',N'软件工程',N'软件26乙班'),
    (N'W2608031',N'任芷柔',N'软件工程',N'软件26乙班'),
    (N'W2608032',N'蔡奕帆',N'软件工程',N'软件26乙班'),
    (N'W2608033',N'徐念初',N'软件工程',N'软件26乙班'),
    (N'W2608034',N'谢景尧',N'软件工程',N'软件26乙班'),
    (N'W2608035',N'唐安歌',N'软件工程',N'软件26乙班'),
    (N'W2608036',N'郑予墨',N'软件工程',N'软件26乙班'),
    (N'W2608037',N'罗昕悦',N'软件工程',N'软件26乙班'),
    (N'W2608038',N'江乐言',N'软件工程',N'软件26乙班'),
    (N'W2608039',N'吴彦霖',N'软件工程',N'软件26乙班'),
    (N'W2608040',N'韩映雪',N'软件工程',N'软件26乙班');
BEGIN TRY
 BEGIN TRANSACTION;
 IF EXISTS(SELECT student_no FROM @NewStudents GROUP BY student_no HAVING COUNT(*)>1)
   THROW 52011,N'本批学号重复，未执行导入。',1;
 IF EXISTS(SELECT 1 FROM dbo.students s WITH(UPDLOCK,HOLDLOCK)
           JOIN @NewStudents n ON n.student_no=s.student_no)
   THROW 52012,N'学号已存在，整批导入取消。',1;
 INSERT dbo.students(student_no,student_name,major,class_name)
 SELECT student_no,student_name,major,class_name FROM @NewStudents;

 INSERT dbo.teachers(teacher_no,teacher_name,department,title) VALUES
    (N'MT8101',N'范维钧',N'信息工程学院',N'教授'),
    (N'MT8102',N'黎静宜',N'计算技术学院',N'副教授'),
    (N'MT8103',N'曾怀远',N'软件工程学院',N'讲师'),
    (N'MT8104',N'梅晓岚',N'数字技术学院',N'副教授'),
    (N'MT8105',N'贺知行',N'网络技术学院',N'讲师'),
    (N'MT8106',N'毛思齐',N'智能工程学院',N'副教授'),
    (N'MT8107',N'尹柏青',N'信息工程学院',N'讲师'),
    (N'MT8108',N'卓文溪',N'计算技术学院',N'助教');
 INSERT dbo.courses(course_code,course_name,credits,class_hours) VALUES
    (N'WEB701',N'信息检索技术',3,48),
    (N'WEB702',N'软件质量保障',3,48),
    (N'WEB703',N'云计算基础',3.5,56),
    (N'WEB704',N'数据可视化',2.5,40),
    (N'WEB705',N'网络服务开发',4,64),
    (N'WEB706',N'智能信息处理',3.5,56),
    (N'WEB707',N'移动应用设计',3,48),
    (N'WEB708',N'数据工程实践',4,64);
 INSERT dbo.course_responsibilities(course_id,teacher_id)
 SELECT c.course_id,t.teacher_id
 FROM dbo.courses c JOIN dbo.teachers t
 ON RIGHT(c.course_code,1)=RIGHT(t.teacher_no,1);
 INSERT dbo.offerings(course_id,term,section_no)
 SELECT course_id,N'2026-2027学年第一学期',N'WEB-A' FROM dbo.courses;
 INSERT dbo.offering_teachers(offering_id,teacher_id)
 SELECT o.offering_id,r.teacher_id FROM dbo.offerings o
 JOIN dbo.course_responsibilities r ON o.course_id=r.course_id;

 -- 确定性成绩样例，包含暂缺、不及格和及格，便于复核统计。
 INSERT dbo.enrollments(student_id,offering_id,grade)
 SELECT s.student_id,o.offering_id,
   CASE
     WHEN (s.student_id+o.offering_id)%11=0 THEN NULL
     WHEN (s.student_id*3+o.offering_id)%9=0 THEN 45+(s.student_id+o.offering_id)%15
     ELSE 60+(s.student_id*7+o.offering_id*3)%41
   END
 FROM dbo.students s CROSS JOIN dbo.offerings o;
 COMMIT TRANSACTION;
 PRINT N'第二版演示数据导入完成。';
END TRY
BEGIN CATCH
 IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;
GO
