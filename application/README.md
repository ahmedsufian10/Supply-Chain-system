# Oracle 11g XE React Application

## Stack
- Front end: React + Vite
- Backend: Node.js / Express + node-oracledb
- Database: Oracle 11g XE

## Run Order
1. Run `sql/03_Oracle11g_Full_SQL_Script.sql` in your Oracle project schema.
2. Optionally run `sql/04_Oracle11g_DCL_Permissions.sql` from a privileged account if you need DCL screenshots.
3. Run `sql/07_Oracle11g_PLSQL_Module.sql` to create the package, object type, and extra trigger.
4. Copy `backend/.env.example` to `backend/.env` and fill your Oracle credentials.
5. Make sure Oracle Instant Client is available and set `ORACLE_CLIENT_LIB_DIR` if needed.
6. Start backend with `npm install` then `npm start` in `application/backend`.
7. Start frontend with `npm install` then `npm run dev` in `application/frontend`.
8. Open `http://localhost:5173` in the browser.

## Oracle Notes
- Oracle 11g XE requires sequence + trigger based auto-numbering, already handled in the SQL script.
- The application expects a connect string like `127.0.0.1/XE`.
- The backend is configured for node-oracledb Thick mode because Oracle 11g XE is older than the Thin mode database support range.
