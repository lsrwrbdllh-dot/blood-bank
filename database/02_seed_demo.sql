USE blood_bank;
SET NAMES utf8mb4;

INSERT INTO BloodTypes (id,name) VALUES
(1,'A+'),(2,'A-'),(3,'B+'),(4,'B-'),
(5,'AB+'),(6,'AB-'),(7,'O+'),(8,'O-');

INSERT INTO Employees (id,full_name,phone,job_title) VALUES
(1,'Demo Lab Specialist','770000001','Laboratory Specialist'),
(2,'Demo Blood Bank Clerk','770000002','Blood Bank Clerk'),
(3,'Demo Administrator','770000003','Administrator');

INSERT INTO Roles (id,name,description) VALUES
(1,'Administrator','Demo administration role'),
(2,'Laboratory','Demo laboratory role'),
(3,'Inventory Clerk','Demo inventory role');

INSERT INTO Permissions (id,name,description) VALUES
(1,'donors.manage','Create and update donor records'),
(2,'donations.manage','Register donations'),
(3,'tests.manage','Record laboratory results'),
(4,'inventory.manage','Manage blood units'),
(5,'requests.manage','Manage hospital requests'),
(6,'issues.create','Issue approved blood units'),
(7,'reports.view','View reports');

INSERT INTO RolePermissions (role_id,permission_id) VALUES
(1,1),(1,2),(1,3),(1,4),(1,5),(1,6),(1,7),
(2,2),(2,3),(2,7),
(3,4),(3,5),(3,6),(3,7);

INSERT INTO TestTypes (id,name,description) VALUES
(1,'Hepatitis B screening','Demo test type'),
(2,'Hepatitis C screening','Demo test type'),
(3,'HIV screening','Demo test type');

INSERT INTO BloodComponents (id,name,description) VALUES
(1,'Red Blood Cells','Packed red blood cells'),
(2,'Plasma','Plasma component'),
(3,'Platelets','Platelet component');

INSERT INTO StorageLocations (id,name,description) VALUES
(1,'Refrigerator A','Demo storage location'),
(2,'Freezer B','Demo storage location');

INSERT INTO Hospitals (id,name,phone,address,contact_person) VALUES
(1,'Al-Thawra Teaching Hospital','777888111','Taiz, Yemen','Demo Contact'),
(2,'Al-Jomhouri Hospital','777777222','Taiz, Yemen','Demo Contact');

INSERT INTO Donors (id,full_name,phone,birth_date,gender,blood_type_id) VALUES
(1,'Demo Donor One','770100001','1998-04-12','male',1),
(2,'Demo Donor Two','770100002','1995-08-22','female',7),
(3,'Demo Donor Three','770100003','1990-02-10','male',8);

INSERT INTO Patients (id,hospital_id,full_name,blood_type_id,gender,date_of_birth) VALUES
(1,1,'Demo Patient One',1,'male','1985-03-02'),
(2,2,'Demo Patient Two',7,'female','1992-09-14');

INSERT INTO Donations (id,donor_id,employee_id,donated_at,volume_ml,eligibility,notes) VALUES
(1,1,1,'2026-12-01 09:00:00',450,'eligible','Fictional demonstration record'),
(2,2,1,'2026-12-02 10:00:00',450,'pending','Fictional demonstration record'),
(3,3,1,'2026-12-03 11:00:00',450,'ineligible','Fictional demonstration record');

INSERT INTO TestResults (donation_id,test_type_id,employee_id,result,tested_at) VALUES
(1,1,1,'negative','2026-12-01 12:00:00'),
(1,2,1,'negative','2026-12-01 12:10:00'),
(1,3,1,'negative','2026-12-01 12:20:00');

INSERT INTO BloodUnits
(id,unit_code,donation_id,component_id,blood_type_id,location_id,collected_at,expires_at,status,approved_by,approved_at)
VALUES
(1,'DEMO-UNIT-0001',1,1,1,1,'2026-12-01 09:00:00','2027-01-10 09:00:00','available',1,'2026-12-01 13:00:00');

INSERT INTO BloodRequests (id,patient_id,requested_at,priority,status,notes,created_by) VALUES
(1,1,'2026-12-10 08:00:00','normal','approved','Fictional demo request',2),
(2,2,'2026-12-11 09:00:00','urgent','pending','Fictional demo request',2);

INSERT INTO RequestDetails (id,request_id,component_id,blood_type_id,quantity_units,notes) VALUES
(1,1,1,1,1,'One demo red-cell unit'),
(2,2,1,7,2,'Two demo red-cell units');

-- No real people, credentials, or clinical data are included.
