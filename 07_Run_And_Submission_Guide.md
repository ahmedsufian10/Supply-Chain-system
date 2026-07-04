# Run and Submission Guide

## A. Oracle 11g XE Setup
1. Open Oracle SQL Developer or SQL*Plus.
2. Connect to your project schema/user.
3. Run `sql/03_Oracle11g_Full_SQL_Script.sql`.
4. Verify tables, views, indexes, and sample data.
5. Run `sql/07_Oracle11g_PLSQL_Module.sql`.
6. If your instructor asked for DCL evidence, run `sql/04_Oracle11g_DCL_Permissions.sql` using a privileged account.
7. Run `sql/05_Oracle11g_Views_And_Indexes_Check.sql` and keep the result for verification screenshots.

## B. Backend Setup
1. Open terminal in `application/backend`.
2. Run `npm install`.
3. Copy `.env.example` to `.env`.
4. Update these variables:
   - `DB_USER`
   - `DB_PASSWORD`
   - `DB_CONNECT_STRING=127.0.0.1/XE`
   - `ORACLE_CLIENT_LIB_DIR` if Instant Client path is needed
5. Run `npm start`.

## C. Frontend Setup
1. Open terminal in `application/frontend`.
2. Run `npm install`.
3. Run `npm run dev`.
4. Open `http://localhost:5173`.

## D. Screenshots to Take Before Submission
- Successful execution of the full Oracle schema script
- Successful DCL execution (GRANT / REVOKE)
- Running React CRUD interface
- One CREATE operation
- One READ/search/filter screen
- One UPDATE operation
- One DELETE operation
- Optional: PL/SQL package or DBMS_OUTPUT result

## E. Recommended Submission Order
1. Project report PDF
2. Design document PDF
3. Full SQL script
4. PL/SQL module
5. React application ZIP / folder
6. Your original Phase 1 EERD image or drawio export

## F. Final Editing
Open the DOCX files and replace placeholder images with your own screenshots. Then export or submit the PDFs.
