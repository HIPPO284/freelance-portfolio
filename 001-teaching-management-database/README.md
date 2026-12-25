# 001 - Course Enrollment and Grade Management Database

## Description

Three local implementations of a teaching management system for student and teacher records, courses, teaching assignments, enrollment, and grades. Each version includes Java application code and SQL Server scripts with its own demonstration dataset.

## Implementations

- **[1 - Desktop application](1/):** A Java Swing interface using JDBC to query and maintain database records.
- **[2 - HTML web application](2/):** A Spring Boot backend with a plain HTML and JavaScript interface. Browser requests use REST endpoints, with database access handled by `NamedParameterJdbcTemplate`.
- **[3 - React web application](3/):** A React frontend built with Vite, connected to a Spring Boot backend through REST endpoints.

All three support viewing, adding, updating, and deleting business records, plus read-only transcript, teaching-assignment, and course-grade reports.

## Technologies

Java, Microsoft SQL Server, T-SQL, JDBC, Swing, Spring Boot, React, HTML, CSS, JavaScript, Maven, and Vite.

## Database

The relational model uses seven business tables with primary and foreign keys, unique constraints, indexes, views, triggers, and an enrollment stored procedure. Parameterized queries and transactions protect data changes; database constraints enforce valid relationships, grade ranges, and enrollment rules.

Each numbered folder contains `Java/` and `SQL/`. The SQL scripts create database objects, load demonstration data, and provide reporting queries. Database credentials are supplied through environment variables.
