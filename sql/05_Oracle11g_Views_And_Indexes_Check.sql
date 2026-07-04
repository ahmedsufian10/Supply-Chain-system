-- =============================================================
-- Oracle 11g XE - Views and Index Verification Script
-- =============================================================

SET SERVEROUTPUT ON;

PROMPT === Views ===
SELECT view_name FROM user_views
WHERE view_name IN ('VW_SHIPMENT_OVERVIEW', 'VW_DRIVER_ASSIGNMENTS', 'VW_UNPAID_INVOICES')
ORDER BY view_name;

PROMPT === Indexes ===
SELECT index_name, table_name, uniqueness
FROM user_indexes
WHERE index_name IN (
  'IDX_CLIENT_NAME',
  'IDX_SHIPMENT_STATUS',
  'IDX_SHIPMENT_DATE',
  'IDX_TRACKING_TIME',
  'IDX_INVOICE_PAYMENT_STATUS',
  'IDX_VEHICLE_PLATE',
  'IDX_DRIVER_LICENSE'
)
ORDER BY table_name, index_name;

PROMPT === View Sample Output: Shipment Overview ===
SELECT * FROM vw_shipment_overview WHERE ROWNUM <= 10;

PROMPT === View Sample Output: Driver Assignments ===
SELECT * FROM vw_driver_assignments WHERE ROWNUM <= 10;

PROMPT === View Sample Output: Unpaid Invoices ===
SELECT * FROM vw_unpaid_invoices WHERE ROWNUM <= 10;
