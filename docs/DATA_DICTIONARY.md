# قاموس البيانات (Database Schema & Tables)

الرموز: PK مفتاح أساسي، FK مفتاح خارجي، UQ فريد، NN إلزامي.

| الجدول | الوظيفة | أهم الأعمدة |
|---|---|---|
| BloodTypes | مرجع فصائل الدم الثماني | id PK, name UQ |
| Donors | بيانات المتبرعين | id PK, blood_type_id FK, full_name, phone, birth_date, gender |
| Employees | بيانات الموظفين | id PK, full_name, job_title, is_active |
| Roles | الأدوار الوظيفية | id PK, name UQ |
| Permissions | الصلاحيات | id PK, name UQ |
| RolePermissions | ربط الأدوار بالصلاحيات | role_id PK/FK, permission_id PK/FK |
| Users | حسابات الدخول | id PK, employee_id FK/UQ, role_id FK, username UQ, password_hash |
| Donations | عمليات التبرع | id PK, donor_id FK, employee_id FK, donated_at, volume_ml, eligibility |
| TestTypes | أنواع الفحوصات | id PK, name UQ |
| TestResults | نتائج فحوصات التبرع | id PK, donation_id FK, test_type_id FK, employee_id FK, result |
| BloodComponents | مكونات الدم | id PK, name UQ |
| StorageLocations | مواقع التخزين | id PK, name UQ |
| BloodUnits | وحدات الدم الفعلية | id PK, unit_code UQ, donation_id FK, component_id FK, blood_type_id FK, location_id FK, approved_by FK |
| Hospitals | المستشفيات | id PK, name, phone, address |
| Patients | المرضى | id PK, hospital_id FK, blood_type_id FK, full_name, gender |
| BloodRequests | رأس طلب الدم | id PK, patient_id FK, created_by FK, requested_at, priority, status |
| RequestDetails | تفاصيل الفصيلة والمكون والكمية المطلوبة | id PK, request_id FK, component_id FK, blood_type_id FK, quantity_units |
| BloodIssues | رأس عملية الصرف | id PK, request_id FK, employee_id FK, issued_at |
| IssueDetails | الوحدات المصروفة | id PK, issue_id FK, request_detail_id FK, unit_id FK/UQ |

## ملاحظات تصميمية
- الهاتف نص VARCHAR وليس رقمًا؛ لأنه قد يبدأ بصفر أو يحتوي رمز دولة.
- كمية طلب الدم هنا عدد وحدات/أكياس، بينما حجم التبرع بالملليلتر.
- لا نخزن كلمة المرور الأصلية؛ يخزن التطبيق password_hash.
- حالة الوحدة quarantine ثم available بعد الاعتماد، أو discarded/expired، ثم issued بعد الصرف.
- لا يوجد عمود إجمالي مخزون قابل للتعديل يدويًا؛ التقرير يحسب الوحدات المتاحة من جدول BloodUnits.
