-- =============================================================
-- Oracle 11g XE - CRUD Demonstration Queries
-- =============================================================

PROMPT === CREATE ===
INSERT INTO depot (location, manager)
VALUES ('Sukkur Regional Depot', 'Areeba Hassan');

INSERT INTO carrier (carrier_name, contact_info)
VALUES ('BlueLine Freight', 'blueline@example.com');

INSERT INTO client (client_name, address, contact)
VALUES ('Demo Retail Customer', 'House 14, Street 9, Hyderabad', '0300-0000001');

PROMPT === READ ===
SELECT shipment_id, shipment_date, status, weight
FROM shipment
WHERE status = 'In Transit'
ORDER BY shipment_id;

SELECT * FROM vw_shipment_overview WHERE ROWNUM <= 15;

PROMPT === UPDATE ===
UPDATE shipment
SET status = 'Delivered'
WHERE shipment_id = 1;

UPDATE invoice
SET payment_status = 'Paid'
WHERE shipment_id = 1;

PROMPT === DELETE ===
DELETE FROM tracking_update
WHERE tracking_id = 40;

DELETE FROM log
WHERE log_id = 40;

PROMPT === Integrity Check Examples ===
-- This should fail if weight is greater than the selected vehicle capacity.
-- UPDATE shipment SET weight = 999999 WHERE shipment_id = 1;

-- This should fail if a vehicle is already stored as a truck subtype.
-- INSERT INTO van (vehicle_id, cargo_volume) VALUES (1, 120.00);
