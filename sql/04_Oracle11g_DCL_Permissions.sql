-- =============================================================
-- Supply Chain Management System - Oracle 11g XE DCL Script
-- Run as a privileged account (SYSTEM/SYS) or adapt grants to your environment.
-- =============================================================

PROMPT Creating demonstration role and viewer user...

BEGIN
  EXECUTE IMMEDIATE 'DROP USER sc_viewer CASCADE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -1918 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP ROLE sc_readonly_role';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -1919 THEN
      RAISE;
    END IF;
END;
/

CREATE ROLE sc_readonly_role;
GRANT CREATE SESSION TO sc_readonly_role;
GRANT SELECT ON depot TO sc_readonly_role;
GRANT SELECT ON carrier TO sc_readonly_role;
GRANT SELECT ON client TO sc_readonly_role;
GRANT SELECT ON route TO sc_readonly_role;
GRANT SELECT ON vehicle TO sc_readonly_role;
GRANT SELECT ON driver TO sc_readonly_role;
GRANT SELECT ON shipment TO sc_readonly_role;
GRANT SELECT ON invoice TO sc_readonly_role;
GRANT SELECT ON tracking_update TO sc_readonly_role;
GRANT SELECT ON vw_shipment_overview TO sc_readonly_role;
GRANT SELECT ON vw_driver_assignments TO sc_readonly_role;
GRANT SELECT ON vw_unpaid_invoices TO sc_readonly_role;

CREATE USER sc_viewer IDENTIFIED BY sc_viewer123;
GRANT sc_readonly_role TO sc_viewer;
ALTER USER sc_viewer DEFAULT ROLE sc_readonly_role;

-- Temporary operational access for demo of GRANT / REVOKE
GRANT INSERT, UPDATE ON tracking_update TO sc_viewer;
GRANT SELECT, UPDATE ON invoice TO sc_viewer;
REVOKE UPDATE ON invoice FROM sc_viewer;

PROMPT DCL demo completed. Use SQL Developer screenshots for submission evidence.
