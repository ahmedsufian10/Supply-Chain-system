-- =============================================================
-- Supply Chain Management System - Oracle 11g XE Submission Script
-- Scope: DDL + Constraints + Triggers + Sample Data + Views + Indexes
-- Target: Oracle Database 11g XE
-- Notes:
--   1) Run this script in the project schema/user from SQL Developer or SQL*Plus.
--   2) Oracle 11g does not support IDENTITY columns or ON UPDATE CASCADE.
--      Surrogate keys are generated through sequences + BEFORE INSERT triggers.
-- =============================================================

SET SERVEROUTPUT ON;


-- -------------------------------------------------------------
-- 0. CLEANUP (safe drops)
-- -------------------------------------------------------------

BEGIN
  EXECUTE IMMEDIATE 'DROP VIEW vw_unpaid_invoices';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP VIEW vw_driver_assignments';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP VIEW vw_shipment_overview';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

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
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_shipment_status_log';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_shipment_weight_capacity';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_domestic_shipment_disjoint';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_international_shipment_disjoint';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_individual_client_disjoint';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_corporate_client_disjoint';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_truck_disjoint';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_van_disjoint';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_full_time_driver_disjoint';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_contract_driver_disjoint';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_domestic_route_disjoint';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_international_route_disjoint';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_bi_depot';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_bi_carrier';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_bi_client';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_bi_route';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_bi_vehicle';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_bi_driver';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_bi_shipment';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_bi_log';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_bi_tracking_update';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER trg_bi_invoice';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP SEQUENCE seq_depot';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -2289 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP SEQUENCE seq_carrier';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -2289 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP SEQUENCE seq_client';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -2289 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP SEQUENCE seq_route';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -2289 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP SEQUENCE seq_vehicle';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -2289 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP SEQUENCE seq_driver';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -2289 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP SEQUENCE seq_shipment';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -2289 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP SEQUENCE seq_log';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -2289 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP SEQUENCE seq_tracking_update';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -2289 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP SEQUENCE seq_invoice';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -2289 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE invoice CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE tracking_update CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE log CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE driver_vehicle CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE international_route CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE domestic_route CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE contract_driver CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE full_time_driver CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE van CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE truck CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE corporate_client CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE individual_client CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE international_shipment CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE domestic_shipment CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE shipment CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE driver CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE vehicle CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE route CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE client CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE carrier CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE depot CASCADE CONSTRAINTS PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/


-- -------------------------------------------------------------
-- 1. CORE TABLES
-- -------------------------------------------------------------
CREATE TABLE depot (
    depot_id NUMBER(10) PRIMARY KEY,
    location VARCHAR2(120) NOT NULL,
    manager VARCHAR2(120) NOT NULL
);

CREATE TABLE carrier (
    carrier_id NUMBER(10) PRIMARY KEY,
    carrier_name VARCHAR2(120) NOT NULL,
    contact_info VARCHAR2(120) NOT NULL UNIQUE
);

CREATE TABLE client (
    client_id NUMBER(10) PRIMARY KEY,
    client_name VARCHAR2(120) NOT NULL,
    address VARCHAR2(255) NOT NULL,
    contact VARCHAR2(50) NOT NULL UNIQUE
);

CREATE TABLE route (
    route_id NUMBER(10) PRIMARY KEY,
    origin VARCHAR2(120) NOT NULL,
    destination VARCHAR2(120) NOT NULL,
    distance NUMBER(10,2) NOT NULL,
    CONSTRAINT chk_route_distance CHECK (distance > 0)
);

CREATE TABLE vehicle (
    vehicle_id NUMBER(10) PRIMARY KEY,
    carrier_id NUMBER(10) NOT NULL,
    plate_number VARCHAR2(20) NOT NULL UNIQUE,
    capacity NUMBER(10,2) NOT NULL,
    veh_type VARCHAR2(10) NOT NULL,
    CONSTRAINT chk_vehicle_capacity CHECK (capacity > 0),
    CONSTRAINT chk_vehicle_type CHECK (veh_type IN ('Truck', 'Van')),
    CONSTRAINT fk_vehicle_carrier FOREIGN KEY (carrier_id) REFERENCES carrier(carrier_id)
);

CREATE TABLE driver (
    driver_id NUMBER(10) PRIMARY KEY,
    carrier_id NUMBER(10) NOT NULL,
    driver_name VARCHAR2(120) NOT NULL,
    phone_number VARCHAR2(30) NOT NULL UNIQUE,
    license_number VARCHAR2(50) NOT NULL UNIQUE,
    CONSTRAINT fk_driver_carrier FOREIGN KEY (carrier_id) REFERENCES carrier(carrier_id)
);

CREATE TABLE shipment (
    shipment_id NUMBER(10) PRIMARY KEY,
    depot_id NUMBER(10) NOT NULL,
    client_id NUMBER(10) NOT NULL,
    vehicle_id NUMBER(10) NOT NULL,
    route_id NUMBER(10) NOT NULL,
    shipment_date DATE NOT NULL,
    weight NUMBER(10,2) NOT NULL,
    status VARCHAR2(20) NOT NULL,
    CONSTRAINT chk_shipment_weight CHECK (weight > 0),
    CONSTRAINT chk_shipment_status CHECK (status IN ('Pending', 'In Transit', 'Delivered', 'Cancelled')),
    CONSTRAINT fk_shipment_depot FOREIGN KEY (depot_id) REFERENCES depot(depot_id),
    CONSTRAINT fk_shipment_client FOREIGN KEY (client_id) REFERENCES client(client_id),
    CONSTRAINT fk_shipment_vehicle FOREIGN KEY (vehicle_id) REFERENCES vehicle(vehicle_id),
    CONSTRAINT fk_shipment_route FOREIGN KEY (route_id) REFERENCES route(route_id)
);

-- -------------------------------------------------------------
-- 2. SPECIALISATION / GENERALISATION TABLES
-- -------------------------------------------------------------
CREATE TABLE domestic_shipment (
    shipment_id NUMBER(10) PRIMARY KEY,
    domestic_fee NUMBER(10,2) NOT NULL,
    CONSTRAINT chk_domestic_fee CHECK (domestic_fee >= 0),
    CONSTRAINT fk_domestic_shipment FOREIGN KEY (shipment_id) REFERENCES shipment(shipment_id) ON DELETE CASCADE
);

CREATE TABLE international_shipment (
    shipment_id NUMBER(10) PRIMARY KEY,
    customs_info VARCHAR2(255) NOT NULL,
    dest_country VARCHAR2(100) NOT NULL,
    CONSTRAINT fk_international_shipment FOREIGN KEY (shipment_id) REFERENCES shipment(shipment_id) ON DELETE CASCADE
);

CREATE TABLE individual_client (
    client_id NUMBER(10) PRIMARY KEY,
    personal_id VARCHAR2(50) NOT NULL UNIQUE,
    CONSTRAINT fk_individual_client FOREIGN KEY (client_id) REFERENCES client(client_id) ON DELETE CASCADE
);

CREATE TABLE corporate_client (
    client_id NUMBER(10) PRIMARY KEY,
    company_reg VARCHAR2(50) NOT NULL UNIQUE,
    tax_id VARCHAR2(50) NOT NULL UNIQUE,
    CONSTRAINT fk_corporate_client FOREIGN KEY (client_id) REFERENCES client(client_id) ON DELETE CASCADE
);

CREATE TABLE truck (
    vehicle_id NUMBER(10) PRIMARY KEY,
    payload_cap NUMBER(10,2) NOT NULL,
    CONSTRAINT chk_truck_payload CHECK (payload_cap > 0),
    CONSTRAINT fk_truck_vehicle FOREIGN KEY (vehicle_id) REFERENCES vehicle(vehicle_id) ON DELETE CASCADE
);

CREATE TABLE van (
    vehicle_id NUMBER(10) PRIMARY KEY,
    cargo_volume NUMBER(10,2) NOT NULL,
    CONSTRAINT chk_van_volume CHECK (cargo_volume > 0),
    CONSTRAINT fk_van_vehicle FOREIGN KEY (vehicle_id) REFERENCES vehicle(vehicle_id) ON DELETE CASCADE
);

CREATE TABLE full_time_driver (
    driver_id NUMBER(10) PRIMARY KEY,
    employee_id VARCHAR2(50) NOT NULL UNIQUE,
    salary NUMBER(10,2) NOT NULL,
    CONSTRAINT chk_driver_salary CHECK (salary > 0),
    CONSTRAINT fk_full_time_driver FOREIGN KEY (driver_id) REFERENCES driver(driver_id) ON DELETE CASCADE
);

CREATE TABLE contract_driver (
    driver_id NUMBER(10) PRIMARY KEY,
    contract_id VARCHAR2(50) NOT NULL UNIQUE,
    agency_name VARCHAR2(120) NOT NULL,
    CONSTRAINT fk_contract_driver FOREIGN KEY (driver_id) REFERENCES driver(driver_id) ON DELETE CASCADE
);

CREATE TABLE domestic_route (
    route_id NUMBER(10) PRIMARY KEY,
    region VARCHAR2(100) NOT NULL,
    toll_points NUMBER(10) NOT NULL,
    CONSTRAINT chk_toll_points CHECK (toll_points >= 0),
    CONSTRAINT fk_domestic_route FOREIGN KEY (route_id) REFERENCES route(route_id) ON DELETE CASCADE
);

CREATE TABLE international_route (
    route_id NUMBER(10) PRIMARY KEY,
    border_crossing VARCHAR2(100) NOT NULL,
    transit_countries VARCHAR2(255) NOT NULL,
    CONSTRAINT fk_international_route FOREIGN KEY (route_id) REFERENCES route(route_id) ON DELETE CASCADE
);

-- -------------------------------------------------------------
-- 3. RELATIONSHIP / TRANSACTION TABLES
-- -------------------------------------------------------------
CREATE TABLE driver_vehicle (
    driver_id NUMBER(10) NOT NULL,
    vehicle_id NUMBER(10) NOT NULL,
    CONSTRAINT pk_driver_vehicle PRIMARY KEY (driver_id, vehicle_id),
    CONSTRAINT fk_driver_vehicle_driver FOREIGN KEY (driver_id) REFERENCES driver(driver_id) ON DELETE CASCADE,
    CONSTRAINT fk_driver_vehicle_vehicle FOREIGN KEY (vehicle_id) REFERENCES vehicle(vehicle_id) ON DELETE CASCADE
);

CREATE TABLE log (
    log_id NUMBER(10) PRIMARY KEY,
    shipment_id NUMBER(10) NOT NULL,
    log_date DATE NOT NULL,
    description VARCHAR2(500) NOT NULL,
    CONSTRAINT fk_log_shipment FOREIGN KEY (shipment_id) REFERENCES shipment(shipment_id) ON DELETE CASCADE
);

CREATE TABLE tracking_update (
    tracking_id NUMBER(10) PRIMARY KEY,
    shipment_id NUMBER(10) NOT NULL,
    update_time DATE NOT NULL,
    location VARCHAR2(120) NOT NULL,
    status VARCHAR2(20) NOT NULL,
    CONSTRAINT chk_tracking_status CHECK (status IN ('Pending', 'In Transit', 'Delivered', 'Cancelled')),
    CONSTRAINT fk_tracking_shipment FOREIGN KEY (shipment_id) REFERENCES shipment(shipment_id) ON DELETE CASCADE
);

CREATE TABLE invoice (
    invoice_id NUMBER(10) PRIMARY KEY,
    shipment_id NUMBER(10) NOT NULL UNIQUE,
    issue_date DATE NOT NULL,
    amount NUMBER(10,2) NOT NULL,
    payment_status VARCHAR2(20) NOT NULL,
    CONSTRAINT chk_invoice_amount CHECK (amount >= 0),
    CONSTRAINT chk_payment_status CHECK (payment_status IN ('Unpaid', 'Paid', 'Partial')),
    CONSTRAINT fk_invoice_shipment FOREIGN KEY (shipment_id) REFERENCES shipment(shipment_id) ON DELETE CASCADE
);


-- -------------------------------------------------------------
-- 4. SAMPLE DATA POPULATION
-- -------------------------------------------------------------

PROMPT Populating depot...
INSERT ALL
  INTO depot (depot_id, location, manager) VALUES (1, 'Karachi Regional Depot', 'Ali Raza')
  INTO depot (depot_id, location, manager) VALUES (2, 'Lahore Regional Depot', 'Sana Khan')
  INTO depot (depot_id, location, manager) VALUES (3, 'Islamabad Regional Depot', 'Usman Tariq')
  INTO depot (depot_id, location, manager) VALUES (4, 'Peshawar Regional Depot', 'Hira Noman')
  INTO depot (depot_id, location, manager) VALUES (5, 'Quetta Regional Depot', 'Bilal Saeed')
  INTO depot (depot_id, location, manager) VALUES (6, 'Multan Regional Depot', 'Fatima Aslam')
  INTO depot (depot_id, location, manager) VALUES (7, 'Faisalabad Regional Depot', 'Ahmed Nawaz')
  INTO depot (depot_id, location, manager) VALUES (8, 'Hyderabad Regional Depot', 'Muneeb Akhtar')
  INTO depot (depot_id, location, manager) VALUES (9, 'Sialkot Regional Depot', 'Zara Hussain')
  INTO depot (depot_id, location, manager) VALUES (10, 'Rawalpindi Regional Depot', 'Nida Javed')
  INTO depot (depot_id, location, manager) VALUES (11, 'Gujranwala Regional Depot', 'Hamza Younas')
  INTO depot (depot_id, location, manager) VALUES (12, 'Sukkur Regional Depot', 'Kashif Aziz')
SELECT 1 FROM dual;

PROMPT Populating carrier...
INSERT ALL
  INTO carrier (carrier_id, carrier_name, contact_info) VALUES (1, 'Swift Logistics', '+92-21-111-200-001')
  INTO carrier (carrier_id, carrier_name, contact_info) VALUES (2, 'TransPak Cargo', '+92-42-111-200-002')
  INTO carrier (carrier_id, carrier_name, contact_info) VALUES (3, 'National Freight Movers', '+92-51-111-200-003')
  INTO carrier (carrier_id, carrier_name, contact_info) VALUES (4, 'Prime Haul Services', '+92-91-111-200-004')
  INTO carrier (carrier_id, carrier_name, contact_info) VALUES (5, 'BlueRoute Carriers', '+92-81-111-200-005')
  INTO carrier (carrier_id, carrier_name, contact_info) VALUES (6, 'PakRoad Express', '+92-61-111-200-006')
  INTO carrier (carrier_id, carrier_name, contact_info) VALUES (7, 'Metro Fleet Lines', '+92-41-111-200-007')
  INTO carrier (carrier_id, carrier_name, contact_info) VALUES (8, 'Frontier Transit Co', '+92-52-111-200-008')
  INTO carrier (carrier_id, carrier_name, contact_info) VALUES (9, 'Apex Cargo Network', '+92-71-111-200-009')
  INTO carrier (carrier_id, carrier_name, contact_info) VALUES (10, 'Unity Logistics Hub', '+92-51-111-200-010')
SELECT 1 FROM dual;

PROMPT Populating client...
INSERT ALL
  INTO client (client_id, client_name, address, contact) VALUES (1, 'Ahmed Traders Pvt Ltd', 'Shahrah-e-Faisal, Karachi', '+92-300-5000001')
  INTO client (client_id, client_name, address, contact) VALUES (2, 'Noor Textiles Ltd', 'Ferozepur Road, Lahore', '+92-300-5000002')
  INTO client (client_id, client_name, address, contact) VALUES (3, 'Pak Agro Exports', 'Saddar, Karachi', '+92-300-5000003')
  INTO client (client_id, client_name, address, contact) VALUES (4, 'Vertex Pharma Distributors', 'I-9 Industrial Area, Islamabad', '+92-300-5000004')
  INTO client (client_id, client_name, address, contact) VALUES (5, 'SilverLine Electronics', 'Main Boulevard, Faisalabad', '+92-300-5000005')
  INTO client (client_id, client_name, address, contact) VALUES (6, 'GreenField Foods', 'Canal Road, Multan', '+92-300-5000006')
  INTO client (client_id, client_name, address, contact) VALUES (7, 'Union Machinery Works', 'Industrial Estate, Gujranwala', '+92-300-5000007')
  INTO client (client_id, client_name, address, contact) VALUES (8, 'Nova Retail Chain', 'Mall Road, Rawalpindi', '+92-300-5000008')
  INTO client (client_id, client_name, address, contact) VALUES (9, 'Falcon Steel Industries', 'SITE Area, Karachi', '+92-300-5000009')
  INTO client (client_id, client_name, address, contact) VALUES (10, 'BrightLink Telecom', 'Blue Area, Islamabad', '+92-300-5000010')
  INTO client (client_id, client_name, address, contact) VALUES (11, 'Sarah Malik', 'G-10, Islamabad', '+92-301-6000001')
  INTO client (client_id, client_name, address, contact) VALUES (12, 'Omar Farooq', 'Gulberg III, Lahore', '+92-301-6000002')
  INTO client (client_id, client_name, address, contact) VALUES (13, 'Ayesha Imran', 'Clifton Block 5, Karachi', '+92-301-6000003')
  INTO client (client_id, client_name, address, contact) VALUES (14, 'Hamid Qureshi', 'Hayatabad, Peshawar', '+92-301-6000004')
  INTO client (client_id, client_name, address, contact) VALUES (15, 'Mariam Yousaf', 'Samungli Road, Quetta', '+92-301-6000005')
  INTO client (client_id, client_name, address, contact) VALUES (16, 'Danish Ali', 'Cantt, Sialkot', '+92-301-6000006')
  INTO client (client_id, client_name, address, contact) VALUES (17, 'Nimra Saleem', 'Latifabad, Hyderabad', '+92-301-6000007')
  INTO client (client_id, client_name, address, contact) VALUES (18, 'Taha Salman', 'Satellite Town, Rawalpindi', '+92-301-6000008')
  INTO client (client_id, client_name, address, contact) VALUES (19, 'Iqra Latif', 'Jinnah Colony, Faisalabad', '+92-301-6000009')
  INTO client (client_id, client_name, address, contact) VALUES (20, 'Zeeshan Ilyas', 'Model Town, Bahawalpur', '+92-301-6000010')
SELECT 1 FROM dual;

PROMPT Populating route...
INSERT ALL
  INTO route (route_id, origin, destination, distance) VALUES (1, 'Karachi', 'Peshawar', 150.0)
  INTO route (route_id, origin, destination, distance) VALUES (2, 'Lahore', 'Quetta', 198.5)
  INTO route (route_id, origin, destination, distance) VALUES (3, 'Islamabad', 'Multan', 247.0)
  INTO route (route_id, origin, destination, distance) VALUES (4, 'Peshawar', 'Faisalabad', 295.5)
  INTO route (route_id, origin, destination, distance) VALUES (5, 'Quetta', 'Hyderabad', 344.0)
  INTO route (route_id, origin, destination, distance) VALUES (6, 'Multan', 'Sialkot', 392.5)
  INTO route (route_id, origin, destination, distance) VALUES (7, 'Faisalabad', 'Rawalpindi', 441.0)
  INTO route (route_id, origin, destination, distance) VALUES (8, 'Hyderabad', 'Gujranwala', 489.5)
  INTO route (route_id, origin, destination, distance) VALUES (9, 'Sialkot', 'Sukkur', 538.0)
  INTO route (route_id, origin, destination, distance) VALUES (10, 'Rawalpindi', 'Bahawalpur', 586.5)
  INTO route (route_id, origin, destination, distance) VALUES (11, 'Karachi', 'Kabul', 980.0)
  INTO route (route_id, origin, destination, distance) VALUES (12, 'Lahore', 'Delhi', 520.0)
  INTO route (route_id, origin, destination, distance) VALUES (13, 'Karachi', 'Dubai', 1210.0)
  INTO route (route_id, origin, destination, distance) VALUES (14, 'Islamabad', 'Kashgar', 890.0)
  INTO route (route_id, origin, destination, distance) VALUES (15, 'Lahore', 'Doha', 1460.0)
  INTO route (route_id, origin, destination, distance) VALUES (16, 'Karachi', 'Muscat', 1240.0)
  INTO route (route_id, origin, destination, distance) VALUES (17, 'Islamabad', 'Tehran', 1380.0)
  INTO route (route_id, origin, destination, distance) VALUES (18, 'Peshawar', 'Dushanbe', 1550.0)
  INTO route (route_id, origin, destination, distance) VALUES (19, 'Quetta', 'Mashhad', 910.0)
  INTO route (route_id, origin, destination, distance) VALUES (20, 'Karachi', 'Baku', 1780.0)
SELECT 1 FROM dual;

PROMPT Populating vehicle...
INSERT ALL
  INTO vehicle (vehicle_id, carrier_id, plate_number, capacity, veh_type) VALUES (1, 1, 'TRK-101', 2600.0, 'Truck')
  INTO vehicle (vehicle_id, carrier_id, plate_number, capacity, veh_type) VALUES (2, 2, 'TRK-102', 2720.0, 'Truck')
  INTO vehicle (vehicle_id, carrier_id, plate_number, capacity, veh_type) VALUES (3, 3, 'TRK-103', 2840.0, 'Truck')
  INTO vehicle (vehicle_id, carrier_id, plate_number, capacity, veh_type) VALUES (4, 4, 'TRK-104', 2960.0, 'Truck')
  INTO vehicle (vehicle_id, carrier_id, plate_number, capacity, veh_type) VALUES (5, 5, 'TRK-105', 3080.0, 'Truck')
  INTO vehicle (vehicle_id, carrier_id, plate_number, capacity, veh_type) VALUES (6, 6, 'TRK-106', 3200.0, 'Truck')
  INTO vehicle (vehicle_id, carrier_id, plate_number, capacity, veh_type) VALUES (7, 7, 'TRK-107', 3320.0, 'Truck')
  INTO vehicle (vehicle_id, carrier_id, plate_number, capacity, veh_type) VALUES (8, 8, 'TRK-108', 3440.0, 'Truck')
  INTO vehicle (vehicle_id, carrier_id, plate_number, capacity, veh_type) VALUES (9, 9, 'TRK-109', 3560.0, 'Truck')
  INTO vehicle (vehicle_id, carrier_id, plate_number, capacity, veh_type) VALUES (10, 10, 'TRK-110', 3680.0, 'Truck')
  INTO vehicle (vehicle_id, carrier_id, plate_number, capacity, veh_type) VALUES (11, 1, 'VAN-111', 900.0, 'Van')
  INTO vehicle (vehicle_id, carrier_id, plate_number, capacity, veh_type) VALUES (12, 2, 'VAN-112', 960.0, 'Van')
  INTO vehicle (vehicle_id, carrier_id, plate_number, capacity, veh_type) VALUES (13, 3, 'VAN-113', 1020.0, 'Van')
  INTO vehicle (vehicle_id, carrier_id, plate_number, capacity, veh_type) VALUES (14, 4, 'VAN-114', 1080.0, 'Van')
  INTO vehicle (vehicle_id, carrier_id, plate_number, capacity, veh_type) VALUES (15, 5, 'VAN-115', 1140.0, 'Van')
  INTO vehicle (vehicle_id, carrier_id, plate_number, capacity, veh_type) VALUES (16, 6, 'VAN-116', 1200.0, 'Van')
  INTO vehicle (vehicle_id, carrier_id, plate_number, capacity, veh_type) VALUES (17, 7, 'VAN-117', 1260.0, 'Van')
  INTO vehicle (vehicle_id, carrier_id, plate_number, capacity, veh_type) VALUES (18, 8, 'VAN-118', 1320.0, 'Van')
  INTO vehicle (vehicle_id, carrier_id, plate_number, capacity, veh_type) VALUES (19, 9, 'VAN-119', 1380.0, 'Van')
  INTO vehicle (vehicle_id, carrier_id, plate_number, capacity, veh_type) VALUES (20, 10, 'VAN-120', 1440.0, 'Van')
SELECT 1 FROM dual;

PROMPT Populating driver...
INSERT ALL
  INTO driver (driver_id, carrier_id, driver_name, phone_number, license_number) VALUES (1, 1, 'Imran Shah', '+92-322-7000001', 'LIC-2001')
  INTO driver (driver_id, carrier_id, driver_name, phone_number, license_number) VALUES (2, 2, 'Bilal Ahmed', '+92-322-7000002', 'LIC-2002')
  INTO driver (driver_id, carrier_id, driver_name, phone_number, license_number) VALUES (3, 3, 'Hassan Ali', '+92-322-7000003', 'LIC-2003')
  INTO driver (driver_id, carrier_id, driver_name, phone_number, license_number) VALUES (4, 4, 'Kamran Yousaf', '+92-322-7000004', 'LIC-2004')
  INTO driver (driver_id, carrier_id, driver_name, phone_number, license_number) VALUES (5, 5, 'Arsalan Rauf', '+92-322-7000005', 'LIC-2005')
  INTO driver (driver_id, carrier_id, driver_name, phone_number, license_number) VALUES (6, 6, 'Yasir Nadeem', '+92-322-7000006', 'LIC-2006')
  INTO driver (driver_id, carrier_id, driver_name, phone_number, license_number) VALUES (7, 7, 'Shahbaz Tariq', '+92-322-7000007', 'LIC-2007')
  INTO driver (driver_id, carrier_id, driver_name, phone_number, license_number) VALUES (8, 8, 'Faisal Noor', '+92-322-7000008', 'LIC-2008')
  INTO driver (driver_id, carrier_id, driver_name, phone_number, license_number) VALUES (9, 9, 'Adnan Waheed', '+92-322-7000009', 'LIC-2009')
  INTO driver (driver_id, carrier_id, driver_name, phone_number, license_number) VALUES (10, 10, 'Rashid Mehmood', '+92-322-7000010', 'LIC-2010')
  INTO driver (driver_id, carrier_id, driver_name, phone_number, license_number) VALUES (11, 1, 'Usama Jamil', '+92-322-7000011', 'LIC-2011')
  INTO driver (driver_id, carrier_id, driver_name, phone_number, license_number) VALUES (12, 2, 'Farhan Akbar', '+92-322-7000012', 'LIC-2012')
  INTO driver (driver_id, carrier_id, driver_name, phone_number, license_number) VALUES (13, 3, 'Noman Khalid', '+92-322-7000013', 'LIC-2013')
  INTO driver (driver_id, carrier_id, driver_name, phone_number, license_number) VALUES (14, 4, 'Adeel Raza', '+92-322-7000014', 'LIC-2014')
  INTO driver (driver_id, carrier_id, driver_name, phone_number, license_number) VALUES (15, 5, 'Sohail Arif', '+92-322-7000015', 'LIC-2015')
  INTO driver (driver_id, carrier_id, driver_name, phone_number, license_number) VALUES (16, 6, 'Junaid Saif', '+92-322-7000016', 'LIC-2016')
  INTO driver (driver_id, carrier_id, driver_name, phone_number, license_number) VALUES (17, 7, 'Waqar Malik', '+92-322-7000017', 'LIC-2017')
  INTO driver (driver_id, carrier_id, driver_name, phone_number, license_number) VALUES (18, 8, 'Sameer Siddiqui', '+92-322-7000018', 'LIC-2018')
  INTO driver (driver_id, carrier_id, driver_name, phone_number, license_number) VALUES (19, 9, 'Haroon Asif', '+92-322-7000019', 'LIC-2019')
  INTO driver (driver_id, carrier_id, driver_name, phone_number, license_number) VALUES (20, 10, 'Talha Shabbir', '+92-322-7000020', 'LIC-2020')
SELECT 1 FROM dual;

PROMPT Populating corporate_client...
INSERT ALL
  INTO corporate_client (client_id, company_reg, tax_id) VALUES (1, 'REG-CORP-1001', 'TAX-CORP-5001')
  INTO corporate_client (client_id, company_reg, tax_id) VALUES (2, 'REG-CORP-1002', 'TAX-CORP-5002')
  INTO corporate_client (client_id, company_reg, tax_id) VALUES (3, 'REG-CORP-1003', 'TAX-CORP-5003')
  INTO corporate_client (client_id, company_reg, tax_id) VALUES (4, 'REG-CORP-1004', 'TAX-CORP-5004')
  INTO corporate_client (client_id, company_reg, tax_id) VALUES (5, 'REG-CORP-1005', 'TAX-CORP-5005')
  INTO corporate_client (client_id, company_reg, tax_id) VALUES (6, 'REG-CORP-1006', 'TAX-CORP-5006')
  INTO corporate_client (client_id, company_reg, tax_id) VALUES (7, 'REG-CORP-1007', 'TAX-CORP-5007')
  INTO corporate_client (client_id, company_reg, tax_id) VALUES (8, 'REG-CORP-1008', 'TAX-CORP-5008')
  INTO corporate_client (client_id, company_reg, tax_id) VALUES (9, 'REG-CORP-1009', 'TAX-CORP-5009')
  INTO corporate_client (client_id, company_reg, tax_id) VALUES (10, 'REG-CORP-1010', 'TAX-CORP-5010')
SELECT 1 FROM dual;

PROMPT Populating individual_client...
INSERT ALL
  INTO individual_client (client_id, personal_id) VALUES (11, '35201-1234561-9')
  INTO individual_client (client_id, personal_id) VALUES (12, '35202-1234562-9')
  INTO individual_client (client_id, personal_id) VALUES (13, '35203-1234563-9')
  INTO individual_client (client_id, personal_id) VALUES (14, '35204-1234564-9')
  INTO individual_client (client_id, personal_id) VALUES (15, '35205-1234565-9')
  INTO individual_client (client_id, personal_id) VALUES (16, '35206-1234566-9')
  INTO individual_client (client_id, personal_id) VALUES (17, '35207-1234567-9')
  INTO individual_client (client_id, personal_id) VALUES (18, '35208-1234568-9')
  INTO individual_client (client_id, personal_id) VALUES (19, '35209-1234569-9')
  INTO individual_client (client_id, personal_id) VALUES (20, '352010-12345610-9')
SELECT 1 FROM dual;

PROMPT Populating truck...
INSERT ALL
  INTO truck (vehicle_id, payload_cap) VALUES (1, 2200.0)
  INTO truck (vehicle_id, payload_cap) VALUES (2, 2320.0)
  INTO truck (vehicle_id, payload_cap) VALUES (3, 2440.0)
  INTO truck (vehicle_id, payload_cap) VALUES (4, 2560.0)
  INTO truck (vehicle_id, payload_cap) VALUES (5, 2680.0)
  INTO truck (vehicle_id, payload_cap) VALUES (6, 2800.0)
  INTO truck (vehicle_id, payload_cap) VALUES (7, 2920.0)
  INTO truck (vehicle_id, payload_cap) VALUES (8, 3040.0)
  INTO truck (vehicle_id, payload_cap) VALUES (9, 3160.0)
  INTO truck (vehicle_id, payload_cap) VALUES (10, 3280.0)
SELECT 1 FROM dual;

PROMPT Populating van...
INSERT ALL
  INTO van (vehicle_id, cargo_volume) VALUES (11, 28.0)
  INTO van (vehicle_id, cargo_volume) VALUES (12, 30.5)
  INTO van (vehicle_id, cargo_volume) VALUES (13, 33.0)
  INTO van (vehicle_id, cargo_volume) VALUES (14, 35.5)
  INTO van (vehicle_id, cargo_volume) VALUES (15, 38.0)
  INTO van (vehicle_id, cargo_volume) VALUES (16, 40.5)
  INTO van (vehicle_id, cargo_volume) VALUES (17, 43.0)
  INTO van (vehicle_id, cargo_volume) VALUES (18, 45.5)
  INTO van (vehicle_id, cargo_volume) VALUES (19, 48.0)
  INTO van (vehicle_id, cargo_volume) VALUES (20, 50.5)
SELECT 1 FROM dual;

PROMPT Populating full_time_driver...
INSERT ALL
  INTO full_time_driver (driver_id, employee_id, salary) VALUES (1, 'EMP-301', 55000.0)
  INTO full_time_driver (driver_id, employee_id, salary) VALUES (2, 'EMP-302', 57500.0)
  INTO full_time_driver (driver_id, employee_id, salary) VALUES (3, 'EMP-303', 60000.0)
  INTO full_time_driver (driver_id, employee_id, salary) VALUES (4, 'EMP-304', 62500.0)
  INTO full_time_driver (driver_id, employee_id, salary) VALUES (5, 'EMP-305', 65000.0)
  INTO full_time_driver (driver_id, employee_id, salary) VALUES (6, 'EMP-306', 67500.0)
  INTO full_time_driver (driver_id, employee_id, salary) VALUES (7, 'EMP-307', 70000.0)
  INTO full_time_driver (driver_id, employee_id, salary) VALUES (8, 'EMP-308', 72500.0)
  INTO full_time_driver (driver_id, employee_id, salary) VALUES (9, 'EMP-309', 75000.0)
  INTO full_time_driver (driver_id, employee_id, salary) VALUES (10, 'EMP-310', 77500.0)
SELECT 1 FROM dual;

PROMPT Populating contract_driver...
INSERT ALL
  INTO contract_driver (driver_id, contract_id, agency_name) VALUES (11, 'CTR-511', 'Agency A')
  INTO contract_driver (driver_id, contract_id, agency_name) VALUES (12, 'CTR-512', 'Agency B')
  INTO contract_driver (driver_id, contract_id, agency_name) VALUES (13, 'CTR-513', 'Agency C')
  INTO contract_driver (driver_id, contract_id, agency_name) VALUES (14, 'CTR-514', 'Agency D')
  INTO contract_driver (driver_id, contract_id, agency_name) VALUES (15, 'CTR-515', 'Agency E')
  INTO contract_driver (driver_id, contract_id, agency_name) VALUES (16, 'CTR-516', 'Agency F')
  INTO contract_driver (driver_id, contract_id, agency_name) VALUES (17, 'CTR-517', 'Agency G')
  INTO contract_driver (driver_id, contract_id, agency_name) VALUES (18, 'CTR-518', 'Agency H')
  INTO contract_driver (driver_id, contract_id, agency_name) VALUES (19, 'CTR-519', 'Agency I')
  INTO contract_driver (driver_id, contract_id, agency_name) VALUES (20, 'CTR-520', 'Agency J')
SELECT 1 FROM dual;

PROMPT Populating domestic_route...
INSERT ALL
  INTO domestic_route (route_id, region, toll_points) VALUES (1, 'Sindh', 1)
  INTO domestic_route (route_id, region, toll_points) VALUES (2, 'Punjab', 2)
  INTO domestic_route (route_id, region, toll_points) VALUES (3, 'KPK', 3)
  INTO domestic_route (route_id, region, toll_points) VALUES (4, 'Balochistan', 4)
  INTO domestic_route (route_id, region, toll_points) VALUES (5, 'Federal', 5)
  INTO domestic_route (route_id, region, toll_points) VALUES (6, 'Sindh', 6)
  INTO domestic_route (route_id, region, toll_points) VALUES (7, 'Punjab', 1)
  INTO domestic_route (route_id, region, toll_points) VALUES (8, 'KPK', 2)
  INTO domestic_route (route_id, region, toll_points) VALUES (9, 'Balochistan', 3)
  INTO domestic_route (route_id, region, toll_points) VALUES (10, 'Federal', 4)
SELECT 1 FROM dual;

PROMPT Populating international_route...
INSERT ALL
  INTO international_route (route_id, border_crossing, transit_countries) VALUES (11, 'Torkham', 'Pakistan, Afghanistan')
  INTO international_route (route_id, border_crossing, transit_countries) VALUES (12, 'Wagah', 'Pakistan, India')
  INTO international_route (route_id, border_crossing, transit_countries) VALUES (13, 'Jinnah Air Cargo', 'Pakistan, United Arab Emirates')
  INTO international_route (route_id, border_crossing, transit_countries) VALUES (14, 'Khunjerab', 'Pakistan, China')
  INTO international_route (route_id, border_crossing, transit_countries) VALUES (15, 'Allama Iqbal Air Cargo', 'Pakistan, Qatar')
  INTO international_route (route_id, border_crossing, transit_countries) VALUES (16, 'Port Cargo Channel', 'Pakistan, Oman')
  INTO international_route (route_id, border_crossing, transit_countries) VALUES (17, 'Taftan', 'Pakistan, Iran')
  INTO international_route (route_id, border_crossing, transit_countries) VALUES (18, 'Khyber Corridor', 'Pakistan, Afghanistan, Tajikistan')
  INTO international_route (route_id, border_crossing, transit_countries) VALUES (19, 'Taftan', 'Pakistan, Iran')
  INTO international_route (route_id, border_crossing, transit_countries) VALUES (20, 'Sea-Air Link', 'Pakistan, Azerbaijan')
SELECT 1 FROM dual;

PROMPT Populating driver_vehicle...
INSERT ALL
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (1, 1)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (2, 2)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (3, 3)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (4, 4)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (5, 5)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (6, 6)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (7, 7)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (8, 8)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (9, 9)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (10, 10)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (11, 11)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (12, 12)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (13, 13)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (14, 14)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (15, 15)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (16, 16)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (17, 17)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (18, 18)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (19, 19)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (20, 20)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (1, 11)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (2, 12)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (3, 13)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (4, 14)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (5, 15)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (6, 16)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (7, 17)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (8, 18)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (9, 19)
  INTO driver_vehicle (driver_id, vehicle_id) VALUES (10, 20)
SELECT 1 FROM dual;

PROMPT Populating shipment...
INSERT ALL
  INTO shipment (shipment_id, depot_id, client_id, vehicle_id, route_id, shipment_date, weight, status) VALUES (1, 1, 1, 1, 1, DATE '2025-04-01', 700.0, 'Pending')
  INTO shipment (shipment_id, depot_id, client_id, vehicle_id, route_id, shipment_date, weight, status) VALUES (2, 2, 2, 2, 2, DATE '2025-04-02', 790.0, 'In Transit')
  INTO shipment (shipment_id, depot_id, client_id, vehicle_id, route_id, shipment_date, weight, status) VALUES (3, 3, 3, 3, 3, DATE '2025-04-03', 880.0, 'Delivered')
  INTO shipment (shipment_id, depot_id, client_id, vehicle_id, route_id, shipment_date, weight, status) VALUES (4, 4, 4, 4, 4, DATE '2025-04-04', 970.0, 'In Transit')
  INTO shipment (shipment_id, depot_id, client_id, vehicle_id, route_id, shipment_date, weight, status) VALUES (5, 5, 5, 5, 5, DATE '2025-04-05', 1060.0, 'Pending')
  INTO shipment (shipment_id, depot_id, client_id, vehicle_id, route_id, shipment_date, weight, status) VALUES (6, 6, 6, 6, 6, DATE '2025-04-06', 1150.0, 'Pending')
  INTO shipment (shipment_id, depot_id, client_id, vehicle_id, route_id, shipment_date, weight, status) VALUES (7, 7, 7, 7, 7, DATE '2025-04-07', 1240.0, 'In Transit')
  INTO shipment (shipment_id, depot_id, client_id, vehicle_id, route_id, shipment_date, weight, status) VALUES (8, 8, 8, 8, 8, DATE '2025-04-08', 1330.0, 'Delivered')
  INTO shipment (shipment_id, depot_id, client_id, vehicle_id, route_id, shipment_date, weight, status) VALUES (9, 9, 9, 9, 9, DATE '2025-04-09', 1420.0, 'In Transit')
  INTO shipment (shipment_id, depot_id, client_id, vehicle_id, route_id, shipment_date, weight, status) VALUES (10, 10, 10, 10, 10, DATE '2025-04-10', 1510.0, 'Pending')
  INTO shipment (shipment_id, depot_id, client_id, vehicle_id, route_id, shipment_date, weight, status) VALUES (11, 11, 11, 11, 11, DATE '2025-04-11', 500.0, 'Pending')
  INTO shipment (shipment_id, depot_id, client_id, vehicle_id, route_id, shipment_date, weight, status) VALUES (12, 12, 12, 12, 12, DATE '2025-04-12', 570.0, 'In Transit')
  INTO shipment (shipment_id, depot_id, client_id, vehicle_id, route_id, shipment_date, weight, status) VALUES (13, 1, 13, 13, 13, DATE '2025-04-13', 640.0, 'Delivered')
  INTO shipment (shipment_id, depot_id, client_id, vehicle_id, route_id, shipment_date, weight, status) VALUES (14, 2, 14, 14, 14, DATE '2025-04-14', 710.0, 'Pending')
  INTO shipment (shipment_id, depot_id, client_id, vehicle_id, route_id, shipment_date, weight, status) VALUES (15, 3, 15, 15, 15, DATE '2025-04-15', 780.0, 'In Transit')
  INTO shipment (shipment_id, depot_id, client_id, vehicle_id, route_id, shipment_date, weight, status) VALUES (16, 4, 16, 16, 16, DATE '2025-04-16', 850.0, 'Pending')
  INTO shipment (shipment_id, depot_id, client_id, vehicle_id, route_id, shipment_date, weight, status) VALUES (17, 5, 17, 17, 17, DATE '2025-04-17', 920.0, 'In Transit')
  INTO shipment (shipment_id, depot_id, client_id, vehicle_id, route_id, shipment_date, weight, status) VALUES (18, 6, 18, 18, 18, DATE '2025-04-18', 990.0, 'Delivered')
  INTO shipment (shipment_id, depot_id, client_id, vehicle_id, route_id, shipment_date, weight, status) VALUES (19, 7, 19, 19, 19, DATE '2025-04-19', 1060.0, 'Pending')
  INTO shipment (shipment_id, depot_id, client_id, vehicle_id, route_id, shipment_date, weight, status) VALUES (20, 8, 20, 20, 20, DATE '2025-04-20', 1130.0, 'In Transit')
SELECT 1 FROM dual;

PROMPT Populating domestic_shipment...
INSERT ALL
  INTO domestic_shipment (shipment_id, domestic_fee) VALUES (1, 4500.0)
  INTO domestic_shipment (shipment_id, domestic_fee) VALUES (2, 4850.0)
  INTO domestic_shipment (shipment_id, domestic_fee) VALUES (3, 5200.0)
  INTO domestic_shipment (shipment_id, domestic_fee) VALUES (4, 5550.0)
  INTO domestic_shipment (shipment_id, domestic_fee) VALUES (5, 5900.0)
  INTO domestic_shipment (shipment_id, domestic_fee) VALUES (6, 6250.0)
  INTO domestic_shipment (shipment_id, domestic_fee) VALUES (7, 6600.0)
  INTO domestic_shipment (shipment_id, domestic_fee) VALUES (8, 6950.0)
  INTO domestic_shipment (shipment_id, domestic_fee) VALUES (9, 7300.0)
  INTO domestic_shipment (shipment_id, domestic_fee) VALUES (10, 7650.0)
SELECT 1 FROM dual;

PROMPT Populating international_shipment...
INSERT ALL
  INTO international_shipment (shipment_id, customs_info, dest_country) VALUES (11, 'Customs packet verified for shipment 11.', 'Afghanistan')
  INTO international_shipment (shipment_id, customs_info, dest_country) VALUES (12, 'Customs packet verified for shipment 12.', 'India')
  INTO international_shipment (shipment_id, customs_info, dest_country) VALUES (13, 'Customs packet verified for shipment 13.', 'UAE')
  INTO international_shipment (shipment_id, customs_info, dest_country) VALUES (14, 'Customs packet verified for shipment 14.', 'China')
  INTO international_shipment (shipment_id, customs_info, dest_country) VALUES (15, 'Customs packet verified for shipment 15.', 'Qatar')
  INTO international_shipment (shipment_id, customs_info, dest_country) VALUES (16, 'Customs packet verified for shipment 16.', 'Oman')
  INTO international_shipment (shipment_id, customs_info, dest_country) VALUES (17, 'Customs packet verified for shipment 17.', 'Iran')
  INTO international_shipment (shipment_id, customs_info, dest_country) VALUES (18, 'Customs packet verified for shipment 18.', 'Tajikistan')
  INTO international_shipment (shipment_id, customs_info, dest_country) VALUES (19, 'Customs packet verified for shipment 19.', 'Iran')
  INTO international_shipment (shipment_id, customs_info, dest_country) VALUES (20, 'Customs packet verified for shipment 20.', 'Azerbaijan')
SELECT 1 FROM dual;

PROMPT Populating log...
INSERT ALL
  INTO log (log_id, shipment_id, log_date, description) VALUES (1, 1, DATE '2025-04-01', 'Shipment 1 created at depot 1.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (2, 2, DATE '2025-04-02', 'Shipment 2 created at depot 2.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (3, 3, DATE '2025-04-03', 'Shipment 3 created at depot 3.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (4, 4, DATE '2025-04-04', 'Shipment 4 created at depot 4.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (5, 5, DATE '2025-04-05', 'Shipment 5 created at depot 5.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (6, 6, DATE '2025-04-06', 'Shipment 6 created at depot 6.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (7, 7, DATE '2025-04-07', 'Shipment 7 created at depot 7.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (8, 8, DATE '2025-04-08', 'Shipment 8 created at depot 8.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (9, 9, DATE '2025-04-09', 'Shipment 9 created at depot 9.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (10, 10, DATE '2025-04-10', 'Shipment 10 created at depot 10.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (11, 11, DATE '2025-04-11', 'Shipment 11 created at depot 11.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (12, 12, DATE '2025-04-12', 'Shipment 12 created at depot 12.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (13, 13, DATE '2025-04-13', 'Shipment 13 created at depot 1.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (14, 14, DATE '2025-04-14', 'Shipment 14 created at depot 2.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (15, 15, DATE '2025-04-15', 'Shipment 15 created at depot 3.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (16, 16, DATE '2025-04-16', 'Shipment 16 created at depot 4.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (17, 17, DATE '2025-04-17', 'Shipment 17 created at depot 5.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (18, 18, DATE '2025-04-18', 'Shipment 18 created at depot 6.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (19, 19, DATE '2025-04-19', 'Shipment 19 created at depot 7.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (20, 20, DATE '2025-04-20', 'Shipment 20 created at depot 8.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (21, 1, DATE '2025-04-02', 'Shipment 1 checkpoint update recorded.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (22, 2, DATE '2025-04-03', 'Shipment 2 checkpoint update recorded.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (23, 3, DATE '2025-04-04', 'Shipment 3 checkpoint update recorded.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (24, 4, DATE '2025-04-05', 'Shipment 4 checkpoint update recorded.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (25, 5, DATE '2025-04-06', 'Shipment 5 checkpoint update recorded.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (26, 6, DATE '2025-04-07', 'Shipment 6 checkpoint update recorded.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (27, 7, DATE '2025-04-08', 'Shipment 7 checkpoint update recorded.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (28, 8, DATE '2025-04-09', 'Shipment 8 checkpoint update recorded.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (29, 9, DATE '2025-04-10', 'Shipment 9 checkpoint update recorded.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (30, 10, DATE '2025-04-11', 'Shipment 10 checkpoint update recorded.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (31, 11, DATE '2025-04-12', 'Shipment 11 customs/transit update recorded.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (32, 12, DATE '2025-04-13', 'Shipment 12 customs/transit update recorded.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (33, 13, DATE '2025-04-14', 'Shipment 13 customs/transit update recorded.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (34, 14, DATE '2025-04-15', 'Shipment 14 customs/transit update recorded.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (35, 15, DATE '2025-04-16', 'Shipment 15 customs/transit update recorded.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (36, 16, DATE '2025-04-17', 'Shipment 16 customs/transit update recorded.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (37, 17, DATE '2025-04-18', 'Shipment 17 customs/transit update recorded.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (38, 18, DATE '2025-04-19', 'Shipment 18 customs/transit update recorded.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (39, 19, DATE '2025-04-20', 'Shipment 19 customs/transit update recorded.')
  INTO log (log_id, shipment_id, log_date, description) VALUES (40, 20, DATE '2025-04-21', 'Shipment 20 customs/transit update recorded.')
SELECT 1 FROM dual;

PROMPT Populating tracking_update...
INSERT ALL
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (1, 1, TO_DATE('2025-04-01 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Karachi', 'Pending')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (2, 1, TO_DATE('2025-04-02 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'En route to Peshawar', 'In Transit')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (3, 2, TO_DATE('2025-04-02 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Lahore', 'Pending')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (4, 2, TO_DATE('2025-04-03 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'En route to Quetta', 'In Transit')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (5, 3, TO_DATE('2025-04-03 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Islamabad', 'Pending')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (6, 3, TO_DATE('2025-04-04 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'Multan', 'Delivered')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (7, 4, TO_DATE('2025-04-04 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Peshawar', 'Pending')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (8, 4, TO_DATE('2025-04-05 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'En route to Faisalabad', 'In Transit')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (9, 5, TO_DATE('2025-04-05 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Quetta', 'Pending')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (10, 5, TO_DATE('2025-04-06 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'En route to Hyderabad', 'In Transit')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (11, 6, TO_DATE('2025-04-06 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Multan', 'Pending')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (12, 6, TO_DATE('2025-04-07 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'En route to Sialkot', 'In Transit')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (13, 7, TO_DATE('2025-04-07 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Faisalabad', 'Pending')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (14, 7, TO_DATE('2025-04-08 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'En route to Rawalpindi', 'In Transit')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (15, 8, TO_DATE('2025-04-08 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Hyderabad', 'Pending')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (16, 8, TO_DATE('2025-04-09 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'Gujranwala', 'Delivered')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (17, 9, TO_DATE('2025-04-09 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Sialkot', 'Pending')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (18, 9, TO_DATE('2025-04-10 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'En route to Sukkur', 'In Transit')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (19, 10, TO_DATE('2025-04-10 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Rawalpindi', 'Pending')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (20, 10, TO_DATE('2025-04-11 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'En route to Bahawalpur', 'In Transit')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (21, 11, TO_DATE('2025-04-11 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Karachi', 'Pending')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (22, 11, TO_DATE('2025-04-12 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'En route to Kabul', 'In Transit')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (23, 12, TO_DATE('2025-04-12 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Lahore', 'Pending')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (24, 12, TO_DATE('2025-04-13 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'En route to Delhi', 'In Transit')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (25, 13, TO_DATE('2025-04-13 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Karachi', 'Pending')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (26, 13, TO_DATE('2025-04-14 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'Dubai', 'Delivered')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (27, 14, TO_DATE('2025-04-14 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Islamabad', 'Pending')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (28, 14, TO_DATE('2025-04-15 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'En route to Kashgar', 'In Transit')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (29, 15, TO_DATE('2025-04-15 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Lahore', 'Pending')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (30, 15, TO_DATE('2025-04-16 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'En route to Doha', 'In Transit')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (31, 16, TO_DATE('2025-04-16 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Karachi', 'Pending')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (32, 16, TO_DATE('2025-04-17 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'En route to Muscat', 'In Transit')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (33, 17, TO_DATE('2025-04-17 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Islamabad', 'Pending')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (34, 17, TO_DATE('2025-04-18 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'En route to Tehran', 'In Transit')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (35, 18, TO_DATE('2025-04-18 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Peshawar', 'Pending')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (36, 18, TO_DATE('2025-04-19 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'Dushanbe', 'Delivered')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (37, 19, TO_DATE('2025-04-19 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Quetta', 'Pending')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (38, 19, TO_DATE('2025-04-20 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'En route to Mashhad', 'In Transit')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (39, 20, TO_DATE('2025-04-20 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Karachi', 'Pending')
  INTO tracking_update (tracking_id, shipment_id, update_time, location, status) VALUES (40, 20, TO_DATE('2025-04-21 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'En route to Baku', 'In Transit')
SELECT 1 FROM dual;

PROMPT Populating invoice...
INSERT ALL
  INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status) VALUES (1, 1, DATE '2025-04-01', 11250.0, 'Unpaid')
  INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status) VALUES (2, 2, DATE '2025-04-02', 12435.0, 'Partial')
  INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status) VALUES (3, 3, DATE '2025-04-03', 13620.0, 'Paid')
  INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status) VALUES (4, 4, DATE '2025-04-04', 14805.0, 'Unpaid')
  INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status) VALUES (5, 5, DATE '2025-04-05', 15990.0, 'Partial')
  INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status) VALUES (6, 6, DATE '2025-04-06', 17175.0, 'Paid')
  INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status) VALUES (7, 7, DATE '2025-04-07', 18360.0, 'Unpaid')
  INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status) VALUES (8, 8, DATE '2025-04-08', 19545.0, 'Partial')
  INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status) VALUES (9, 9, DATE '2025-04-09', 20730.0, 'Paid')
  INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status) VALUES (10, 10, DATE '2025-04-10', 21915.0, 'Unpaid')
  INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status) VALUES (11, 11, DATE '2025-04-11', 10450.0, 'Partial')
  INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status) VALUES (12, 12, DATE '2025-04-12', 11405.0, 'Paid')
  INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status) VALUES (13, 13, DATE '2025-04-13', 12360.0, 'Unpaid')
  INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status) VALUES (14, 14, DATE '2025-04-14', 13315.0, 'Partial')
  INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status) VALUES (15, 15, DATE '2025-04-15', 14270.0, 'Paid')
  INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status) VALUES (16, 16, DATE '2025-04-16', 15225.0, 'Unpaid')
  INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status) VALUES (17, 17, DATE '2025-04-17', 16180.0, 'Partial')
  INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status) VALUES (18, 18, DATE '2025-04-18', 17135.0, 'Paid')
  INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status) VALUES (19, 19, DATE '2025-04-19', 18090.0, 'Unpaid')
  INTO invoice (invoice_id, shipment_id, issue_date, amount, payment_status) VALUES (20, 20, DATE '2025-04-20', 19045.0, 'Partial')
SELECT 1 FROM dual;


-- -------------------------------------------------------------
-- 5. SEQUENCES FOR ORACLE 11g AUTO NUMBERING
-- -------------------------------------------------------------


CREATE SEQUENCE seq_depot START WITH 13 INCREMENT BY 1 NOCACHE NOCYCLE;

CREATE SEQUENCE seq_carrier START WITH 11 INCREMENT BY 1 NOCACHE NOCYCLE;

CREATE SEQUENCE seq_client START WITH 21 INCREMENT BY 1 NOCACHE NOCYCLE;

CREATE SEQUENCE seq_route START WITH 21 INCREMENT BY 1 NOCACHE NOCYCLE;

CREATE SEQUENCE seq_vehicle START WITH 21 INCREMENT BY 1 NOCACHE NOCYCLE;

CREATE SEQUENCE seq_driver START WITH 21 INCREMENT BY 1 NOCACHE NOCYCLE;

CREATE SEQUENCE seq_shipment START WITH 21 INCREMENT BY 1 NOCACHE NOCYCLE;

CREATE SEQUENCE seq_log START WITH 41 INCREMENT BY 1 NOCACHE NOCYCLE;

CREATE SEQUENCE seq_tracking_update START WITH 41 INCREMENT BY 1 NOCACHE NOCYCLE;

CREATE SEQUENCE seq_invoice START WITH 21 INCREMENT BY 1 NOCACHE NOCYCLE;


-- -------------------------------------------------------------
-- 6. BEFORE INSERT TRIGGERS FOR GENERATED KEYS
-- -------------------------------------------------------------


CREATE OR REPLACE TRIGGER trg_bi_depot
BEFORE INSERT ON depot
FOR EACH ROW
BEGIN
    IF :NEW.depot_id IS NULL THEN
        SELECT seq_depot.NEXTVAL INTO :NEW.depot_id FROM dual;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_bi_carrier
BEFORE INSERT ON carrier
FOR EACH ROW
BEGIN
    IF :NEW.carrier_id IS NULL THEN
        SELECT seq_carrier.NEXTVAL INTO :NEW.carrier_id FROM dual;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_bi_client
BEFORE INSERT ON client
FOR EACH ROW
BEGIN
    IF :NEW.client_id IS NULL THEN
        SELECT seq_client.NEXTVAL INTO :NEW.client_id FROM dual;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_bi_route
BEFORE INSERT ON route
FOR EACH ROW
BEGIN
    IF :NEW.route_id IS NULL THEN
        SELECT seq_route.NEXTVAL INTO :NEW.route_id FROM dual;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_bi_vehicle
BEFORE INSERT ON vehicle
FOR EACH ROW
BEGIN
    IF :NEW.vehicle_id IS NULL THEN
        SELECT seq_vehicle.NEXTVAL INTO :NEW.vehicle_id FROM dual;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_bi_driver
BEFORE INSERT ON driver
FOR EACH ROW
BEGIN
    IF :NEW.driver_id IS NULL THEN
        SELECT seq_driver.NEXTVAL INTO :NEW.driver_id FROM dual;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_bi_shipment
BEFORE INSERT ON shipment
FOR EACH ROW
BEGIN
    IF :NEW.shipment_id IS NULL THEN
        SELECT seq_shipment.NEXTVAL INTO :NEW.shipment_id FROM dual;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_bi_log
BEFORE INSERT ON log
FOR EACH ROW
BEGIN
    IF :NEW.log_id IS NULL THEN
        SELECT seq_log.NEXTVAL INTO :NEW.log_id FROM dual;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_bi_tracking_update
BEFORE INSERT ON tracking_update
FOR EACH ROW
BEGIN
    IF :NEW.tracking_id IS NULL THEN
        SELECT seq_tracking_update.NEXTVAL INTO :NEW.tracking_id FROM dual;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_bi_invoice
BEFORE INSERT ON invoice
FOR EACH ROW
BEGIN
    IF :NEW.invoice_id IS NULL THEN
        SELECT seq_invoice.NEXTVAL INTO :NEW.invoice_id FROM dual;
    END IF;
END;
/



-- -------------------------------------------------------------
-- 7. INTEGRITY TRIGGERS
-- -------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_domestic_shipment_disjoint
BEFORE INSERT OR UPDATE OF shipment_id ON domestic_shipment
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM international_shipment WHERE shipment_id = :NEW.shipment_id;
    IF v_count > 0 THEN
        raise_application_error(-20001, 'Shipment already exists as an international shipment.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_international_shipment_disjoint
BEFORE INSERT OR UPDATE OF shipment_id ON international_shipment
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM domestic_shipment WHERE shipment_id = :NEW.shipment_id;
    IF v_count > 0 THEN
        raise_application_error(-20002, 'Shipment already exists as a domestic shipment.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_individual_client_disjoint
BEFORE INSERT OR UPDATE OF client_id ON individual_client
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM corporate_client WHERE client_id = :NEW.client_id;
    IF v_count > 0 THEN
        raise_application_error(-20003, 'Client already exists as a corporate client.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_corporate_client_disjoint
BEFORE INSERT OR UPDATE OF client_id ON corporate_client
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM individual_client WHERE client_id = :NEW.client_id;
    IF v_count > 0 THEN
        raise_application_error(-20004, 'Client already exists as an individual client.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_truck_disjoint
BEFORE INSERT OR UPDATE OF vehicle_id ON truck
FOR EACH ROW
DECLARE
    v_count NUMBER;
    v_type vehicle.veh_type%TYPE;
BEGIN
    SELECT COUNT(*) INTO v_count FROM van WHERE vehicle_id = :NEW.vehicle_id;
    IF v_count > 0 THEN
        raise_application_error(-20005, 'Vehicle already exists as a van.');
    END IF;
    SELECT veh_type INTO v_type FROM vehicle WHERE vehicle_id = :NEW.vehicle_id;
    IF v_type <> 'Truck' THEN
        raise_application_error(-20015, 'Parent vehicle type must be Truck.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_van_disjoint
BEFORE INSERT OR UPDATE OF vehicle_id ON van
FOR EACH ROW
DECLARE
    v_count NUMBER;
    v_type vehicle.veh_type%TYPE;
BEGIN
    SELECT COUNT(*) INTO v_count FROM truck WHERE vehicle_id = :NEW.vehicle_id;
    IF v_count > 0 THEN
        raise_application_error(-20006, 'Vehicle already exists as a truck.');
    END IF;
    SELECT veh_type INTO v_type FROM vehicle WHERE vehicle_id = :NEW.vehicle_id;
    IF v_type <> 'Van' THEN
        raise_application_error(-20016, 'Parent vehicle type must be Van.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_full_time_driver_disjoint
BEFORE INSERT OR UPDATE OF driver_id ON full_time_driver
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM contract_driver WHERE driver_id = :NEW.driver_id;
    IF v_count > 0 THEN
        raise_application_error(-20007, 'Driver already exists as a contract driver.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_contract_driver_disjoint
BEFORE INSERT OR UPDATE OF driver_id ON contract_driver
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM full_time_driver WHERE driver_id = :NEW.driver_id;
    IF v_count > 0 THEN
        raise_application_error(-20008, 'Driver already exists as a full-time driver.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_domestic_route_disjoint
BEFORE INSERT OR UPDATE OF route_id ON domestic_route
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM international_route WHERE route_id = :NEW.route_id;
    IF v_count > 0 THEN
        raise_application_error(-20009, 'Route already exists as an international route.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_international_route_disjoint
BEFORE INSERT OR UPDATE OF route_id ON international_route
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM domestic_route WHERE route_id = :NEW.route_id;
    IF v_count > 0 THEN
        raise_application_error(-20010, 'Route already exists as a domestic route.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_shipment_weight_capacity
BEFORE INSERT OR UPDATE OF vehicle_id, weight ON shipment
FOR EACH ROW
DECLARE
    v_capacity vehicle.capacity%TYPE;
BEGIN
    SELECT capacity INTO v_capacity FROM vehicle WHERE vehicle_id = :NEW.vehicle_id;
    IF :NEW.weight > v_capacity THEN
        raise_application_error(-20011, 'Shipment weight exceeds assigned vehicle capacity.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_shipment_status_log
AFTER UPDATE OF status ON shipment
FOR EACH ROW
WHEN (OLD.status <> NEW.status)
BEGIN
    INSERT INTO log (log_id, shipment_id, log_date, description)
    VALUES (
        NULL,
        :NEW.shipment_id,
        TRUNC(SYSDATE),
        'Status changed from ' || :OLD.status || ' to ' || :NEW.status
    );
END;
/



-- -------------------------------------------------------------
-- 8. INDEXES FOR PERFORMANCE
-- -------------------------------------------------------------
CREATE INDEX idx_client_name ON client (client_name);
CREATE INDEX idx_shipment_status ON shipment (status);
CREATE INDEX idx_shipment_date ON shipment (shipment_date);
CREATE INDEX idx_tracking_time ON tracking_update (update_time);
CREATE INDEX idx_invoice_payment_status ON invoice (payment_status);
CREATE INDEX idx_vehicle_plate ON vehicle (plate_number);
CREATE INDEX idx_driver_license ON driver (license_number);

-- -------------------------------------------------------------
-- 9. VIEWS FOR REPORTING / FRONT-END SUPPORT
-- -------------------------------------------------------------
CREATE OR REPLACE VIEW vw_shipment_overview AS
SELECT
    s.shipment_id,
    TO_CHAR(s.shipment_date, 'YYYY-MM-DD') AS shipment_date,
    s.status,
    s.weight,
    d.location AS depot_location,
    c.client_name,
    v.plate_number,
    v.veh_type,
    r.origin,
    r.destination,
    i.amount AS invoice_amount,
    i.payment_status
FROM shipment s
JOIN depot d ON s.depot_id = d.depot_id
JOIN client c ON s.client_id = c.client_id
JOIN vehicle v ON s.vehicle_id = v.vehicle_id
JOIN route r ON s.route_id = r.route_id
LEFT JOIN invoice i ON s.shipment_id = i.shipment_id;

CREATE OR REPLACE VIEW vw_driver_assignments AS
SELECT
    dr.driver_id,
    dr.driver_name,
    dr.license_number,
    ca.carrier_name,
    ve.vehicle_id,
    ve.plate_number,
    ve.veh_type
FROM driver dr
JOIN carrier ca ON dr.carrier_id = ca.carrier_id
JOIN driver_vehicle dv ON dr.driver_id = dv.driver_id
JOIN vehicle ve ON dv.vehicle_id = ve.vehicle_id;

CREATE OR REPLACE VIEW vw_unpaid_invoices AS
SELECT
    i.invoice_id,
    i.shipment_id,
    c.client_name,
    i.amount,
    i.payment_status,
    s.status AS shipment_status
FROM invoice i
JOIN shipment s ON i.shipment_id = s.shipment_id
JOIN client c ON s.client_id = c.client_id
WHERE i.payment_status <> 'Paid';

PROMPT Oracle 11g XE schema, sample data, triggers, indexes, and views created successfully.
