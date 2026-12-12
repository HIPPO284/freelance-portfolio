# 001 - Teaching Management Database

A local teaching-management database with a Java desktop interface for viewing and maintaining records.

## Scope

Manage students, teachers, courses, course responsibilities, teaching sections, teaching assignments, enrollments, and grades. The database is the main component; the desktop application demonstrates database access and basic CRUD operations.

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
