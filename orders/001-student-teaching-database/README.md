# 001｜学生单｜教学管理数据库
## Teaching Management Database

| 字段 / Field | 记录 / Record |
| --- | --- |
| 编号 / ID | 001 |
| 分类 / Category | 学生单 / Student |
| 开始日期 / Started | 2026-12-11 |
| 当前进度 / Status | 进行中 / In progress |
| 技术 / Technologies | SQL Server、SQL / T-SQL、Java、JDBC、Swing |
| 运行方式 / Runtime | 本机数据库与本机桌面程序 / Local database and desktop application |
| 源码公开许可 / Code permission | 待客户确认 / Pending |
| 截图与演示许可 / Screenshot and demo permission | 待客户确认 / Pending |
| 客户授权确认日期 / Permission confirmed | 尚未记录 / Not yet recorded |
| 客户验收 / Client acceptance | 尚未确认 / Not confirmed |

## 需求 / Request

围绕教学管理数据库实验，设计并实现学生、教师、课程、授课安排、选课及成绩管理。数据库使用 **Microsoft SQL Server**；Java 提供简单的 JDBC 连接和 Swing 操作界面。

工作范围以提供的实验要求为准：需求分析、概念结构与 E-R 图、逻辑结构、物理结构、数据库实施及程序连接，最后整理实验结果与实操说明。

## 简化后的项目范围 / Project scope

项目以 SQL 为主，采用两个主要目录：

```text
SQL/
  01_create.sql       创建数据库、表、约束、索引、视图及其他数据库对象
  02_data.sql         插入虚构演示数据
  03_queries.sql      基础查询和成绩统计
Java/
  Main.java           JDBC 连接、Swing 界面和基本增删改查
  JDBC driver files   数据库驱动及其附带许可文件
```

此处展示目录说明；这些源码和二进制文件目前没有上传。系统在本机运行，不包含 Azure、AWS 或其他云服务部署。演示程序无需 Maven 或单独的连接配置文件。

## 当前工作 / Work so far

- 对照实验步骤梳理数据、关系、约束和交付范围。
- 安装并配置本机 SQL Server，建立教学管理数据库。
- 实现七张业务表，以及相关视图、索引、选课规则与数据库约束。
- 准备建库建表、演示数据和查询三个 SQL 脚本。
- 将 Java 原型简化为一个 `Main.java`，连接数据库并显示、增加、修改、删除记录。
- 完成当前精简版的真实数据库操作验证。

开发过程使用了 AI 辅助实现。当前还在进行代码学习与检查；计划另写一份手工实现，用于理解和复现。原型生成不等同于客户已验收。

## 已验证 / Validation completed

- 通过 JDBC 读取数据库产品信息，确认为 **Microsoft SQL Server**。
- 读取各管理表和查询视图。
- 新增、修改并删除临时学生记录。
- 创建选课记录，并检查未录入成绩保存为 `NULL`。
- 启动单文件 Swing 程序，实际显示本机数据库中的学生记录。

这些检查证明当前本机原型可以工作，不代表另一台电脑的配置或客户验收已经完成。

## 待完成 / Remaining work

- 按实验步骤整理概念、逻辑和物理模型。
- 完成 E-R 图、实验报告及所需实操说明。
- 复核完整交付范围，并进行最终演示与客户验收。
- 确认项目介绍、源码、截图及演示各自允许公开的范围。

## 公开范围 / Publication record

| 材料 / Material | 当前状态 / Current status |
| --- | --- |
| 本页项目介绍 | 按作品集所有者要求建立；客户公开确认尚未记录 |
| Java 与 SQL 源码 | 未公开，待客户确认 |
| 脱敏源码 | 未公开，待确认可公开的文件和处理范围 |
| 截图与演示 | 未公开，待客户确认 |
| 客户身份、原始需求附件、沟通、报价、合同、真实数据 | 不在本仓库展示 |

授权确认后，只添加明确获准的材料，并更新本页的日期与限制。若仅允许介绍，则保留介绍，不附项目代码。

## 项目附件 / Project materials

[查看项目材料公开状态](project/README.md)

[返回总作品集 / Back to portfolio](../../README.md)
