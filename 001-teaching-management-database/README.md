# 001 - Course Enrollment and Grade Management Database

## Description

A database-design and implementation lab based on a school's course enrollment and teaching administration. The goal is to turn the requirements into a relational database, implement it in Microsoft SQL Server, and demonstrate database access through a simple application.

The system manages:

- Student and teacher records.
- Courses, course responsibilities, and teaching assignments.
- Students selecting multiple courses and courses accepting multiple students.
- A grade for each student's course enrollment.

The lab requires the full database-design workflow: requirements analysis, conceptual E-R modeling, logical table and view design, physical design, database implementation, and application connectivity. This includes keys and constraints, normalization, indexes, data and log storage, transactions, security, and a backup and recovery strategy.

The required submission also includes conceptual, logical, and physical models made with PowerDesigner or another modeling tool, plus a lab report with design explanations and SQL Server operation screenshots. The Java Swing interface demonstrates viewing, adding, updating, and deleting database records; the database remains the main focus.

The development and verification sections below describe the implemented database and application prototype, rather than claiming that every required model and report has been completed.

## Technology Application

| Technology | Application |
| --- | --- |
| Microsoft SQL Server | Stores the relational data and enforces keys, relationships, and data constraints. |
| T-SQL | Defines tables, indexes, views, triggers, and an enrollment stored procedure; provides sample data and reporting queries. |
| Java | Implements the desktop application in a single source file. |
| JDBC | Connects Java to the local database, binds query parameters, reads result sets, and manages transactions. |
| Swing | Provides tables, input forms, and buttons for viewing, adding, updating, and deleting records. |

## Development

- Structured the relational model around seven tables, separating courses from their teaching sections.
- Represented course responsibility, teaching assignments, and student enrollment through related records.
- Added primary keys, foreign keys, unique constraints, and indexes.
- Enforced grade ranges and prevented duplicate enrollment in the same course.
- Created views for student transcripts, teacher assignments, and course-grade statistics.
- Prepared three SQL scripts: database creation, sample data, and queries.
- Built a single-file Java application with parameterized SQL and transaction handling.
- Kept the application local, using the existing Windows account for database authentication.

## Project Layout

```text
SQL/
  01_create.sql
  02_data.sql
  03_queries.sql
Java/
  Main.java
  JDBC driver files
```

## Verification

Tested locally against Microsoft SQL Server:

- Read all management tables and reporting views.
- Added, updated, and deleted temporary student records.
- Created an enrollment record and verified that an unrecorded grade remains NULL.
- Opened the Swing application and displayed records from the database.

Source code is not published; client permission is pending.
