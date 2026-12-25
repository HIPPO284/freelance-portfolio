-- Fictional demonstration data exported from the final local database.
-- Run after 01_create.sql on an empty database; existing records are never overwritten.
USE TeachingManagementReact;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRANSACTION;
 IF EXISTS (SELECT 1 FROM dbo.[students] WITH (UPDLOCK, HOLDLOCK))
  THROW 53020, N'数据表非空，停止导入以保护现有记录。', 1;
 IF EXISTS (SELECT 1 FROM dbo.[teachers] WITH (UPDLOCK, HOLDLOCK))
  THROW 53020, N'数据表非空，停止导入以保护现有记录。', 1;
 IF EXISTS (SELECT 1 FROM dbo.[courses] WITH (UPDLOCK, HOLDLOCK))
  THROW 53020, N'数据表非空，停止导入以保护现有记录。', 1;
 IF EXISTS (SELECT 1 FROM dbo.[course_responsibilities] WITH (UPDLOCK, HOLDLOCK))
  THROW 53020, N'数据表非空，停止导入以保护现有记录。', 1;
 IF EXISTS (SELECT 1 FROM dbo.[offerings] WITH (UPDLOCK, HOLDLOCK))
  THROW 53020, N'数据表非空，停止导入以保护现有记录。', 1;
 IF EXISTS (SELECT 1 FROM dbo.[offering_teachers] WITH (UPDLOCK, HOLDLOCK))
  THROW 53020, N'数据表非空，停止导入以保护现有记录。', 1;
 IF EXISTS (SELECT 1 FROM dbo.[enrollments] WITH (UPDLOCK, HOLDLOCK))
  THROW 53020, N'数据表非空，停止导入以保护现有记录。', 1;
 SET IDENTITY_INSERT dbo.[students] ON;
 INSERT INTO dbo.[students] ([student_id],[student_no],[student_name],[major],[class_name]) VALUES
 (1,N'STU2025001',N'江柏舟',N'数据科学',N'大数据一班'),
 (2,N'STU2025002',N'陆景屹',N'数据科学',N'大数据一班'),
 (3,N'STU2025003',N'苏砚辞',N'信息安全',N'大数据一班'),
 (4,N'STU2025004',N'傅星遥',N'信息安全',N'大数据一班'),
 (5,N'STU2025005',N'沈知珩',N'软件工程',N'大数据一班'),
 (6,N'STU2025006',N'顾叙白',N'数据科学',N'大数据一班'),
 (7,N'STU2025007',N'温景行',N'软件工程',N'大数据一班'),
 (8,N'STU2025008',N'季云峥',N'信息安全',N'大数据一班'),
 (9,N'STU2025009',N'萧亦辰',N'数据科学',N'大数据一班'),
 (10,N'STU2025010',N'宋沐帆',N'软件工程',N'大数据一班'),
 (11,N'STU2025011',N'裴嘉树',N'信息安全',N'大数据一班'),
 (12,N'STU2025012',N'程砚秋',N'数据科学',N'大数据一班'),
 (13,N'STU2025013',N'许临渊',N'软件工程',N'大数据一班'),
 (14,N'STU2025014',N'楚彦彬',N'信息安全',N'大数据一班'),
 (15,N'STU2025015',N'贺清越',N'数据科学',N'大数据一班'),
 (16,N'STU2025016',N'祁昭宁',N'软件工程',N'大数据一班'),
 (17,N'STU2025017',N'简崇安',N'信息安全',N'大数据一班'),
 (18,N'STU2025018',N'秦屿川',N'数据科学',N'大数据一班'),
 (19,N'STU2025019',N'穆思远',N'软件工程',N'大数据一班'),
 (20,N'STU2025020',N'方聿恒',N'信息安全',N'大数据一班'),
 (21,N'STU2025021',N'夏知微',N'数据科学',N'大数据一班'),
 (22,N'STU2025022',N'唐若柠',N'软件工程',N'大数据一班'),
 (23,N'STU2025023',N'苏晚晴',N'信息安全',N'大数据一班'),
 (24,N'STU2025024',N'温语茉',N'数据科学',N'大数据一班'),
 (25,N'STU2025025',N'林舒瑶',N'软件工程',N'大数据一班'),
 (26,N'STU2025026',N'阮星禾',N'信息安全',N'大数据一班'),
 (27,N'STU2025027',N'叶清禾',N'数据科学',N'大数据一班'),
 (28,N'STU2025028',N'白语桐',N'软件工程',N'大数据一班'),
 (29,N'STU2025029',N'乔芷宁',N'信息安全',N'大数据一班'),
 (30,N'STU2025030',N'安念慈',N'数据科学',N'大数据一班');
 SET IDENTITY_INSERT dbo.[students] OFF;
 SET IDENTITY_INSERT dbo.[teachers] ON;
 INSERT INTO dbo.[teachers] ([teacher_id],[teacher_no],[teacher_name],[department],[title]) VALUES
 (1,N'T006',N'周承山',N'计算机学院',N'副教授'),
 (2,N'T007',N'吴德厚',N'计算机学院',N'教授'),
 (3,N'T008',N'郑文彬',N'计算机学院',N'讲师'),
 (4,N'T009',N'黄建松',N'计算机学院',N'副教授'),
 (5,N'T010',N'罗振邦',N'计算机学院',N'讲师');
 SET IDENTITY_INSERT dbo.[teachers] OFF;
 SET IDENTITY_INSERT dbo.[courses] ON;
 INSERT INTO dbo.[courses] ([course_id],[course_code],[course_name],[credits],[class_hours]) VALUES
 (1,N'CS301',N'数据库系统原理',4.0,64),
 (2,N'CS302',N'算法设计与分析',3.0,48),
 (3,N'CS303',N'计算机网络',3.0,48),
 (4,N'CS304',N'软件工程概论',3.0,48);
 SET IDENTITY_INSERT dbo.[courses] OFF;
 INSERT INTO dbo.[course_responsibilities] ([course_id],[teacher_id]) VALUES
 (1,1),
 (2,2),
 (3,3),
 (4,4);
 SET IDENTITY_INSERT dbo.[offerings] ON;
 INSERT INTO dbo.[offerings] ([offering_id],[course_id],[semester],[offering_name]) VALUES
 (1,1,N'2026秋季',N'数据库系统原理_2026秋'),
 (2,2,N'2026秋季',N'算法设计与分析_2026秋'),
 (3,3,N'2026秋季',N'计算机网络_2026秋'),
 (4,4,N'2026秋季',N'软件工程概论_2026秋');
 SET IDENTITY_INSERT dbo.[offerings] OFF;
 INSERT INTO dbo.[offering_teachers] ([offering_id],[teacher_id]) VALUES
 (1,1),
 (2,2),
 (3,3),
 (4,4);
 SET IDENTITY_INSERT dbo.[enrollments] ON;
 INSERT INTO dbo.[enrollments] ([enrollment_id],[student_id],[offering_id],[score]) VALUES
 (1,1,1,43.00),
 (2,2,1,85.00),
 (3,3,1,47.00),
 (4,4,1,86.00),
 (5,5,1,81.00),
 (6,6,1,86.00),
 (7,7,1,58.00),
 (8,8,1,52.00),
 (9,9,1,74.00),
 (10,10,1,80.00),
 (11,11,1,75.00),
 (12,12,1,79.00),
 (13,13,1,87.00),
 (14,14,1,89.00),
 (15,15,1,58.00),
 (16,16,1,61.00),
 (17,17,1,44.00),
 (18,18,1,73.00),
 (19,19,1,54.00),
 (20,20,1,79.00),
 (21,21,1,82.00),
 (22,22,1,55.00),
 (23,23,1,69.00),
 (24,24,1,49.00),
 (25,25,1,51.00),
 (26,26,1,73.00),
 (27,27,1,82.00),
 (28,28,1,87.00),
 (29,29,1,58.00),
 (30,30,1,59.00),
 (31,1,2,53.00),
 (32,2,2,90.00),
 (33,3,2,44.00),
 (34,4,2,56.00),
 (35,5,2,49.00),
 (36,6,2,67.00),
 (37,7,2,51.00),
 (38,8,2,44.00),
 (39,9,2,47.00),
 (40,10,2,79.00),
 (41,11,2,89.00),
 (42,12,2,70.00),
 (43,13,2,51.00),
 (44,14,2,78.00),
 (45,15,2,62.00),
 (46,16,2,93.00),
 (47,17,2,52.00),
 (48,18,2,42.00),
 (49,19,2,81.00),
 (50,20,2,69.00),
 (51,21,2,53.00),
 (52,22,2,89.00),
 (53,23,2,70.00),
 (54,24,2,60.00),
 (55,25,2,78.00),
 (56,26,2,67.00),
 (57,27,2,41.00),
 (58,28,2,76.00),
 (59,29,2,82.00),
 (60,30,2,59.00),
 (61,1,3,74.00),
 (62,2,3,67.00),
 (63,3,3,79.00),
 (64,4,3,84.00),
 (65,5,3,92.00),
 (66,6,3,56.00),
 (67,7,3,72.00),
 (68,8,3,54.00),
 (69,9,3,43.00),
 (70,10,3,70.00),
 (71,11,3,42.00),
 (72,12,3,84.00),
 (73,13,3,76.00),
 (74,14,3,65.00),
 (75,15,3,95.00),
 (76,16,3,84.00),
 (77,17,3,40.00),
 (78,18,3,44.00),
 (79,19,3,70.00),
 (80,20,3,65.00),
 (81,21,3,86.00),
 (82,22,3,64.00),
 (83,23,3,50.00),
 (84,24,3,58.00),
 (85,25,3,82.00),
 (86,26,3,63.00),
 (87,27,3,86.00),
 (88,28,3,60.00),
 (89,29,3,40.00),
 (90,30,3,42.00),
 (91,1,4,57.00),
 (92,2,4,53.00),
 (93,3,4,57.00),
 (94,4,4,77.00),
 (95,5,4,89.00),
 (96,6,4,42.00),
 (97,7,4,40.00),
 (98,8,4,46.00),
 (99,9,4,61.00),
 (100,10,4,92.00),
 (101,11,4,79.00),
 (102,12,4,45.00),
 (103,13,4,70.00),
 (104,14,4,63.00),
 (105,15,4,71.00),
 (106,16,4,63.00),
 (107,17,4,71.00),
 (108,18,4,55.00),
 (109,19,4,78.00),
 (110,20,4,76.00),
 (111,21,4,56.00),
 (112,22,4,50.00),
 (113,23,4,57.00),
 (114,24,4,78.00),
 (115,25,4,67.00),
 (116,26,4,81.00),
 (117,27,4,59.00),
 (118,28,4,71.00),
 (119,29,4,82.00),
 (120,30,4,47.00);
 SET IDENTITY_INSERT dbo.[enrollments] OFF;
 COMMIT TRANSACTION;
END TRY
BEGIN CATCH
 IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
 SET IDENTITY_INSERT dbo.[teachers] OFF;
 SET IDENTITY_INSERT dbo.[offerings] OFF;
 SET IDENTITY_INSERT dbo.[courses] OFF;
 SET IDENTITY_INSERT dbo.[students] OFF;
 SET IDENTITY_INSERT dbo.[enrollments] OFF;
 THROW;
END CATCH;
GO
