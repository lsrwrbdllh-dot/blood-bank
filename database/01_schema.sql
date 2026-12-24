-- University Blood Bank Management System
-- Target: MySQL 8.0+ / InnoDB / utf8mb4
-- Run this script once on a MySQL server.

CREATE DATABASE IF NOT EXISTS blood_bank
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE blood_bank;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP PROCEDURE IF EXISTS sp_issue_blood_unit;
DROP VIEW IF EXISTS vw_available_blood_stock;
DROP TABLE IF EXISTS IssueDetails;
DROP TABLE IF EXISTS BloodIssues;
DROP TABLE IF EXISTS RequestDetails;
DROP TABLE IF EXISTS BloodRequests;
DROP TABLE IF EXISTS BloodUnits;
DROP TABLE IF EXISTS StorageLocations;
DROP TABLE IF EXISTS BloodComponents;
DROP TABLE IF EXISTS TestResults;
DROP TABLE IF EXISTS TestTypes;
DROP TABLE IF EXISTS Donations;
DROP TABLE IF EXISTS Patients;
DROP TABLE IF EXISTS Hospitals;
DROP TABLE IF EXISTS Users;
DROP TABLE IF EXISTS RolePermissions;
DROP TABLE IF EXISTS Permissions;
DROP TABLE IF EXISTS Roles;
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Donors;
DROP TABLE IF EXISTS BloodTypes;

SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE BloodTypes (
  id TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(3) NOT NULL UNIQUE,
  CONSTRAINT chk_blood_type_name CHECK (name IN ('A+','A-','B+','B-','AB+','AB-','O+','O-'))
) ENGINE=InnoDB;

CREATE TABLE Donors (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(120) NOT NULL,
  phone VARCHAR(25) NOT NULL,
  birth_date DATE NOT NULL,
  gender VARCHAR(10) NOT NULL,
  blood_type_id TINYINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_donors_blood_type FOREIGN KEY (blood_type_id) REFERENCES BloodTypes(id),
  CONSTRAINT chk_donors_gender CHECK (gender IN ('male','female'))
) ENGINE=InnoDB;

CREATE TABLE Employees (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(120) NOT NULL,
  phone VARCHAR(25) NULL,
  job_title VARCHAR(80) NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE Roles (
  id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL UNIQUE,
  description VARCHAR(200) NULL
) ENGINE=InnoDB;

CREATE TABLE Permissions (
  id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL UNIQUE,
  description VARCHAR(200) NULL
) ENGINE=InnoDB;

CREATE TABLE RolePermissions (
  role_id SMALLINT UNSIGNED NOT NULL,
  permission_id SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (role_id, permission_id),
  CONSTRAINT fk_rolepermissions_role FOREIGN KEY (role_id) REFERENCES Roles(id),
  CONSTRAINT fk_rolepermissions_permission FOREIGN KEY (permission_id) REFERENCES Permissions(id)
) ENGINE=InnoDB;

CREATE TABLE Users (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  employee_id BIGINT UNSIGNED NOT NULL UNIQUE,
  role_id SMALLINT UNSIGNED NOT NULL,
  username VARCHAR(80) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_users_employee FOREIGN KEY (employee_id) REFERENCES Employees(id),
  CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES Roles(id)
) ENGINE=InnoDB;

CREATE TABLE Donations (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  donor_id BIGINT UNSIGNED NOT NULL,
  employee_id BIGINT UNSIGNED NOT NULL,
  donated_at DATETIME NOT NULL,
  volume_ml SMALLINT UNSIGNED NOT NULL,
  eligibility VARCHAR(15) NOT NULL DEFAULT 'pending',
  notes VARCHAR(500) NULL,
  CONSTRAINT fk_donations_donor FOREIGN KEY (donor_id) REFERENCES Donors(id),
  CONSTRAINT fk_donations_employee FOREIGN KEY (employee_id) REFERENCES Employees(id),
  CONSTRAINT chk_donations_volume CHECK (volume_ml > 0),
  CONSTRAINT chk_donations_eligibility CHECK (eligibility IN ('pending','eligible','ineligible')),
  INDEX idx_donations_donor_date (donor_id, donated_at)
) ENGINE=InnoDB;

CREATE TABLE TestTypes (
  id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  description VARCHAR(200) NULL
) ENGINE=InnoDB;

CREATE TABLE TestResults (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  donation_id BIGINT UNSIGNED NOT NULL,
  test_type_id SMALLINT UNSIGNED NOT NULL,
  employee_id BIGINT UNSIGNED NOT NULL,
  result VARCHAR(20) NOT NULL,
  tested_at DATETIME NOT NULL,
  notes VARCHAR(300) NULL,
  CONSTRAINT fk_testresults_donation FOREIGN KEY (donation_id) REFERENCES Donations(id),
  CONSTRAINT fk_testresults_type FOREIGN KEY (test_type_id) REFERENCES TestTypes(id),
  CONSTRAINT fk_testresults_employee FOREIGN KEY (employee_id) REFERENCES Employees(id),
  CONSTRAINT uq_testresults_donation_type UNIQUE (donation_id, test_type_id),
  CONSTRAINT chk_testresults_result CHECK (result IN ('negative','positive','inconclusive')),
  INDEX idx_testresults_result (result)
) ENGINE=InnoDB;

CREATE TABLE BloodComponents (
  id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL UNIQUE,
  description VARCHAR(200) NULL
) ENGINE=InnoDB;

CREATE TABLE StorageLocations (
  id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL UNIQUE,
  description VARCHAR(200) NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE BloodUnits (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  unit_code VARCHAR(40) NOT NULL UNIQUE,
  donation_id BIGINT UNSIGNED NOT NULL,
  component_id SMALLINT UNSIGNED NOT NULL,
  blood_type_id TINYINT UNSIGNED NOT NULL,
  location_id SMALLINT UNSIGNED NOT NULL,
  collected_at DATETIME NOT NULL,
  expires_at DATETIME NOT NULL,
  status VARCHAR(15) NOT NULL DEFAULT 'quarantine',
  approved_by BIGINT UNSIGNED NULL,
  approved_at DATETIME NULL,
  discard_reason VARCHAR(250) NULL,
  CONSTRAINT fk_units_donation FOREIGN KEY (donation_id) REFERENCES Donations(id),
  CONSTRAINT fk_units_component FOREIGN KEY (component_id) REFERENCES BloodComponents(id),
  CONSTRAINT fk_units_blood_type FOREIGN KEY (blood_type_id) REFERENCES BloodTypes(id),
  CONSTRAINT fk_units_location FOREIGN KEY (location_id) REFERENCES StorageLocations(id),
  CONSTRAINT fk_units_approver FOREIGN KEY (approved_by) REFERENCES Employees(id),
  CONSTRAINT chk_units_status CHECK (status IN ('quarantine','available','issued','discarded','expired')),
  CONSTRAINT chk_units_dates CHECK (expires_at > collected_at),
  INDEX idx_units_stock (blood_type_id, component_id, status, expires_at)
) ENGINE=InnoDB;

CREATE TABLE Hospitals (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  phone VARCHAR(25) NULL,
  address VARCHAR(200) NOT NULL,
  contact_person VARCHAR(120) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE Patients (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  hospital_id BIGINT UNSIGNED NOT NULL,
  full_name VARCHAR(120) NOT NULL,
  blood_type_id TINYINT UNSIGNED NOT NULL,
  gender VARCHAR(10) NOT NULL,
  date_of_birth DATE NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_patients_hospital FOREIGN KEY (hospital_id) REFERENCES Hospitals(id),
  CONSTRAINT fk_patients_blood_type FOREIGN KEY (blood_type_id) REFERENCES BloodTypes(id),
  CONSTRAINT chk_patients_gender CHECK (gender IN ('male','female'))
) ENGINE=InnoDB;

CREATE TABLE BloodRequests (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  patient_id BIGINT UNSIGNED NOT NULL,
  requested_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  priority VARCHAR(12) NOT NULL DEFAULT 'normal',
  status VARCHAR(15) NOT NULL DEFAULT 'pending',
  notes VARCHAR(500) NULL,
  created_by BIGINT UNSIGNED NOT NULL,
  CONSTRAINT fk_requests_patient FOREIGN KEY (patient_id) REFERENCES Patients(id),
  CONSTRAINT fk_requests_employee FOREIGN KEY (created_by) REFERENCES Employees(id),
  CONSTRAINT chk_requests_priority CHECK (priority IN ('normal','urgent','emergency')),
  CONSTRAINT chk_requests_status CHECK (status IN ('pending','approved','partial','fulfilled','rejected','cancelled')),
  INDEX idx_requests_status_date (status, requested_at)
) ENGINE=InnoDB;

CREATE TABLE RequestDetails (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  request_id BIGINT UNSIGNED NOT NULL,
  component_id SMALLINT UNSIGNED NOT NULL,
  blood_type_id TINYINT UNSIGNED NOT NULL,
  quantity_units SMALLINT UNSIGNED NOT NULL,
  notes VARCHAR(250) NULL,
  CONSTRAINT fk_requestdetails_request FOREIGN KEY (request_id) REFERENCES BloodRequests(id),
  CONSTRAINT fk_requestdetails_component FOREIGN KEY (component_id) REFERENCES BloodComponents(id),
  CONSTRAINT fk_requestdetails_blood_type FOREIGN KEY (blood_type_id) REFERENCES BloodTypes(id),
  CONSTRAINT chk_requestdetails_quantity CHECK (quantity_units > 0),
  INDEX idx_requestdetails_request (request_id)
) ENGINE=InnoDB;

CREATE TABLE BloodIssues (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  request_id BIGINT UNSIGNED NOT NULL,
  employee_id BIGINT UNSIGNED NOT NULL,
  issued_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  notes VARCHAR(250) NULL,
  CONSTRAINT fk_issues_request FOREIGN KEY (request_id) REFERENCES BloodRequests(id),
  CONSTRAINT fk_issues_employee FOREIGN KEY (employee_id) REFERENCES Employees(id),
  INDEX idx_issues_request (request_id, issued_at)
) ENGINE=InnoDB;

CREATE TABLE IssueDetails (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  issue_id BIGINT UNSIGNED NOT NULL,
  request_detail_id BIGINT UNSIGNED NOT NULL,
  unit_id BIGINT UNSIGNED NOT NULL UNIQUE,
  CONSTRAINT fk_issuedetails_issue FOREIGN KEY (issue_id) REFERENCES BloodIssues(id),
  CONSTRAINT fk_issuedetails_request_detail FOREIGN KEY (request_detail_id) REFERENCES RequestDetails(id),
  CONSTRAINT fk_issuedetails_unit FOREIGN KEY (unit_id) REFERENCES BloodUnits(id),
  INDEX idx_issuedetails_detail (request_detail_id)
) ENGINE=InnoDB;

-- Atomic issue operation: checks request/detail ownership, exact requested type/component,
-- approval/expiry/availability, and remaining requested quantity before changing stock.
DELIMITER $$
CREATE PROCEDURE sp_issue_blood_unit(
  IN p_request_detail_id BIGINT UNSIGNED,
  IN p_unit_id BIGINT UNSIGNED,
  IN p_employee_id BIGINT UNSIGNED
)
BEGIN
  DECLARE v_request_id BIGINT UNSIGNED;
  DECLARE v_request_status VARCHAR(15);
  DECLARE v_quantity SMALLINT UNSIGNED;
  DECLARE v_component_id SMALLINT UNSIGNED;
  DECLARE v_blood_type_id TINYINT UNSIGNED;
  DECLARE v_issued_count INT DEFAULT 0;
  DECLARE v_unit_component_id SMALLINT UNSIGNED;
  DECLARE v_unit_blood_type_id TINYINT UNSIGNED;
  DECLARE v_unit_status VARCHAR(15);
  DECLARE v_expires_at DATETIME;
  DECLARE v_approved_by BIGINT UNSIGNED;
  DECLARE v_issue_id BIGINT UNSIGNED;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;

  SELECT rd.request_id, br.status, rd.quantity_units, rd.component_id, rd.blood_type_id
    INTO v_request_id, v_request_status, v_quantity, v_component_id, v_blood_type_id
  FROM RequestDetails rd
  JOIN BloodRequests br ON br.id = rd.request_id
  WHERE rd.id = p_request_detail_id
  FOR UPDATE;

  IF v_request_status NOT IN ('approved','partial') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Request must be approved before issuing';
  END IF;

  SELECT COUNT(*) INTO v_issued_count
  FROM IssueDetails
  WHERE request_detail_id = p_request_detail_id;

  IF v_issued_count >= v_quantity THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Requested quantity has already been fulfilled';
  END IF;

  SELECT component_id, blood_type_id, status, expires_at, approved_by
    INTO v_unit_component_id, v_unit_blood_type_id, v_unit_status, v_expires_at, v_approved_by
  FROM BloodUnits
  WHERE id = p_unit_id
  FOR UPDATE;

  IF v_unit_status <> 'available' OR v_approved_by IS NULL OR v_expires_at <= NOW() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unit is not approved and available';
  END IF;

  IF v_unit_component_id <> v_component_id OR v_unit_blood_type_id <> v_blood_type_id THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unit does not match the requested type and component';
  END IF;

  INSERT INTO BloodIssues(request_id, employee_id)
  VALUES (v_request_id, p_employee_id);
  SET v_issue_id = LAST_INSERT_ID();

  INSERT INTO IssueDetails(issue_id, request_detail_id, unit_id)
  VALUES (v_issue_id, p_request_detail_id, p_unit_id);

  UPDATE BloodUnits SET status = 'issued' WHERE id = p_unit_id;

  SELECT COUNT(*) INTO v_issued_count
  FROM IssueDetails
  WHERE request_detail_id = p_request_detail_id;

  IF v_issued_count >= v_quantity THEN
    UPDATE BloodRequests SET status = 'fulfilled' WHERE id = v_request_id;
  ELSE
    UPDATE BloodRequests SET status = 'partial' WHERE id = v_request_id;
  END IF;

  COMMIT;
END$$
DELIMITER ;

CREATE OR REPLACE VIEW vw_available_blood_stock AS
SELECT bt.name AS blood_type,
       bc.name AS component,
       COUNT(bu.id) AS available_units,
       MIN(bu.expires_at) AS nearest_expiry
FROM BloodUnits bu
JOIN BloodTypes bt ON bt.id = bu.blood_type_id
JOIN BloodComponents bc ON bc.id = bu.component_id
WHERE bu.status = 'available'
  AND bu.expires_at > NOW()
  AND bu.approved_by IS NOT NULL
GROUP BY bt.name, bc.name;
