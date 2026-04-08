# Activity 2 Mini Web App Guide

## 1) Prepare database in MySQL Workbench
1. Run [`src/main/resources/database/schema.sql`](src/main/resources/database/schema.sql).
2. Then run [`src/main/resources/database/sample_data.sql`](src/main/resources/database/sample_data.sql).
3. Optional: if you have privilege to manage MySQL users, run [`sql/activity2_security_setup.sql`](sql/activity2_security_setup.sql) for DB-level `GRANT` evidence.

## 2) Confirm DB credentials in app
Edit [`src/main/resources/db.properties`](src/main/resources/db.properties) if needed:
- `db.url`
- `db.username`
- `db.password`

## 3) Build and deploy
Run:
```bash
mvn clean package
```
Deploy generated WAR to your Jakarta EE server (Tomcat/Payara/GlassFish compatible with Jakarta namespace).

## 4) Use the app
- Open `/login`
- Login using seeded users:
  - `1 / admin123` (Admin)
  - `2 / cust123` (Custodian)
- Use one page (`/admin`) to perform:
  - Insert Student
  - Insert Booking
  - Update Booking Status
  - Delete Payment

## 5) Security evidence you can report
- Role-based page access (`ADMIN` or `CUSTODIAN` only).
- Session-based authentication.
- SQL prepared statements (mitigates SQL injection).
- Password hashing via `SHA2(...,256)` in MySQL.
- DB-level user permissions via `GRANT`.
