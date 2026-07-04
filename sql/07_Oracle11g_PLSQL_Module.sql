-- =============================================================
-- Oracle 11g XE - PL/SQL Module
-- Scope: Object Type + Package + Explicit Cursor + Trigger + Test Blocks
-- =============================================================

SET SERVEROUTPUT ON;

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_invoice_status_log';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP PACKAGE pkg_shipment_services';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4043 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TYPE sc_pricing_obj FORCE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4043 THEN
      RAISE;
    END IF;
END;
/

CREATE OR REPLACE TYPE sc_pricing_obj AS OBJECT (
    base_amount NUMBER,
    surcharge_pct NUMBER,
    MEMBER FUNCTION estimated_total RETURN NUMBER
);
/

CREATE OR REPLACE TYPE BODY sc_pricing_obj AS
    MEMBER FUNCTION estimated_total RETURN NUMBER IS
    BEGIN
        RETURN ROUND(base_amount + (base_amount * surcharge_pct / 100), 2);
    END estimated_total;
END;
/

CREATE OR REPLACE PACKAGE pkg_shipment_services AS
    FUNCTION calculate_invoice_amount(p_shipment_id IN NUMBER) RETURN NUMBER;
    PROCEDURE generate_or_refresh_invoice(p_shipment_id IN NUMBER);
    PROCEDURE mark_shipment_status(
        p_shipment_id IN NUMBER,
        p_new_status  IN VARCHAR2,
        p_location    IN VARCHAR2
    );
    PROCEDURE print_carrier_workload;
    PROCEDURE get_active_shipments(p_result OUT SYS_REFCURSOR);
END pkg_shipment_services;
/

CREATE OR REPLACE PACKAGE BODY pkg_shipment_services AS

    FUNCTION calculate_invoice_amount(p_shipment_id IN NUMBER) RETURN NUMBER IS
        v_weight       shipment.weight%TYPE;
        v_distance     route.distance%TYPE;
        v_pricing      sc_pricing_obj;
        v_total        NUMBER;
    BEGIN
        SELECT s.weight, r.distance
        INTO v_weight, v_distance
        FROM shipment s
        JOIN route r ON r.route_id = s.route_id
        WHERE s.shipment_id = p_shipment_id;

        v_pricing := sc_pricing_obj(
            base_amount   => ROUND((v_weight * 4.50) + (v_distance * 1.75), 2),
            surcharge_pct => CASE WHEN v_distance > 900 THEN 12 ELSE 6 END
        );

        v_total := v_pricing.estimated_total();
        RETURN v_total;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            raise_application_error(-20101, 'Shipment not found for invoice calculation.');
    END calculate_invoice_amount;

    PROCEDURE generate_or_refresh_invoice(p_shipment_id IN NUMBER) IS
        v_amount NUMBER;
        v_count  NUMBER;
    BEGIN
        v_amount := calculate_invoice_amount(p_shipment_id);

        SELECT COUNT(*) INTO v_count
        FROM invoice
        WHERE shipment_id = p_shipment_id;

        IF v_count = 0 THEN
            INSERT INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status)
            VALUES (NULL, p_shipment_id, TRUNC(SYSDATE), v_amount, 'Unpaid');
        ELSE
            UPDATE invoice
            SET amount = v_amount,
                issue_date = TRUNC(SYSDATE)
            WHERE shipment_id = p_shipment_id;
        END IF;
    END generate_or_refresh_invoice;

    PROCEDURE mark_shipment_status(
        p_shipment_id IN NUMBER,
        p_new_status  IN VARCHAR2,
        p_location    IN VARCHAR2
    ) IS
    BEGIN
        UPDATE shipment
        SET status = p_new_status
        WHERE shipment_id = p_shipment_id;

        INSERT INTO tracking_update (tracking_id, shipment_id, update_time, location, status)
        VALUES (NULL, p_shipment_id, SYSDATE, p_location, p_new_status);
    END mark_shipment_status;

    PROCEDURE print_carrier_workload IS
        CURSOR cur_workload IS
            SELECT c.carrier_name, COUNT(s.shipment_id) AS shipment_count
            FROM carrier c
            LEFT JOIN vehicle v ON v.carrier_id = c.carrier_id
            LEFT JOIN shipment s ON s.vehicle_id = v.vehicle_id
            GROUP BY c.carrier_name
            ORDER BY shipment_count DESC, c.carrier_name;
    BEGIN
        DBMS_OUTPUT.PUT_LINE('Carrier workload summary:');
        FOR rec IN cur_workload LOOP
            DBMS_OUTPUT.PUT_LINE(' - ' || rec.carrier_name || ': ' || rec.shipment_count || ' shipments');
        END LOOP;
    END print_carrier_workload;

    PROCEDURE get_active_shipments(p_result OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_result FOR
            SELECT shipment_id, status, shipment_date, weight
            FROM shipment
            WHERE status IN ('Pending', 'In Transit')
            ORDER BY shipment_date DESC, shipment_id DESC;
    END get_active_shipments;

END pkg_shipment_services;
/

CREATE OR REPLACE TRIGGER trg_invoice_status_log
AFTER INSERT OR UPDATE OF payment_status ON invoice
FOR EACH ROW
BEGIN
    INSERT INTO log (log_id, shipment_id, log_date, description)
    VALUES (
        NULL,
        :NEW.shipment_id,
        TRUNC(SYSDATE),
        'Invoice status set to ' || :NEW.payment_status || ' for invoice ' || :NEW.invoice_id
    );
END;
/

PROMPT === Package Smoke Test: Refresh invoice for shipment 3 ===
BEGIN
    pkg_shipment_services.generate_or_refresh_invoice(3);
    DBMS_OUTPUT.PUT_LINE('Invoice regenerated for shipment 3.');
END;
/

PROMPT === Package Smoke Test: Add tracking entry and mark shipment 2 delivered ===
BEGIN
    pkg_shipment_services.mark_shipment_status(2, 'Delivered', 'Customer Gate - Lahore');
    DBMS_OUTPUT.PUT_LINE('Shipment 2 updated to Delivered.');
END;
/

PROMPT === Cursor Output ===
BEGIN
    pkg_shipment_services.print_carrier_workload;
END;
/
