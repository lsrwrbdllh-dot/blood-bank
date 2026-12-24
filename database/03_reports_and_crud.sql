USE blood_bank;

-- 1) CREATE: add a fictional hospital (run once; unique IDs are auto-generated).
INSERT INTO Hospitals (name,phone,address,contact_person)
VALUES ('Demo Community Hospital','770123456','Taiz, Yemen','Demo Contact');

-- 2) READ: donor list with blood group.
SELECT d.id, d.full_name, d.phone, bt.name AS blood_type, d.gender
FROM Donors d
JOIN BloodTypes bt ON bt.id = d.blood_type_id
ORDER BY d.full_name;

-- 3) READ: available inventory by blood group and component.
SELECT * FROM vw_available_blood_stock ORDER BY blood_type, component;

-- 4) READ: donation and screening results.
SELECT dn.id AS donation_id, d.full_name AS donor,
       dn.donated_at, dn.volume_ml, dn.eligibility,
       tt.name AS test_name, tr.result, tr.tested_at
FROM Donations dn
JOIN Donors d ON d.id = dn.donor_id
LEFT JOIN TestResults tr ON tr.donation_id = dn.id
LEFT JOIN TestTypes tt ON tt.id = tr.test_type_id
ORDER BY dn.donated_at DESC, tt.name;

-- 5) READ: requests with hospital and patient.
SELECT br.id AS request_id, h.name AS hospital, p.full_name AS patient,
       br.requested_at, br.priority, br.status
FROM BloodRequests br
JOIN Patients p ON p.id = br.patient_id
JOIN Hospitals h ON h.id = p.hospital_id
ORDER BY br.requested_at DESC;

-- 6) READ: units nearing expiry in the next 7 days.
SELECT unit_code, expires_at, status
FROM BloodUnits
WHERE status = 'available'
  AND expires_at >= NOW()
  AND expires_at < DATE_ADD(NOW(), INTERVAL 7 DAY)
ORDER BY expires_at;

-- 7) UPDATE: example maintenance update; targets only the fictional demo hospital.
UPDATE Hospitals
SET contact_person = 'Updated Demo Contact'
WHERE name = 'Demo Community Hospital';

-- 8) DELETE: example deletion of that same demo-only hospital.
-- Execute only if no patient/request references this hospital.
DELETE FROM Hospitals
WHERE name = 'Demo Community Hospital';

-- 9) ISSUE: the procedure checks all constraints and commits atomically.
-- Demo seed has one approved unit (id=1) and one matching request detail (id=1).
-- Run once only, and only while the unit is still available:
-- CALL sp_issue_blood_unit(1, 1, 2);
