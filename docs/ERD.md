# المخطط الكامل للكيانات والعلاقات (ERD)
## University Blood Bank Management System

> **مصدر المخطط:** تمت مطابقة أسماء الجداول والأعمدة والمفاتيح مع `database/01_schema.sql` في هذا المستودع.  
> **DBMS:** MySQL 8.0.16+ — InnoDB — utf8mb4.  
> **عدد الجداول:** 19 جدولًا.

## مفتاح قراءة المخطط
- `PK` = المفتاح الأساسي Primary Key.
- `FK` = المفتاح الخارجي Foreign Key.
- `UQ` = قيمة فريدة Unique.
- `1:M` = واحد إلى متعدد.
- `0..1` = صفر أو واحد (اختياري).
- الخطوط والعلاقات في Mermaid تقرأ من جهة الكيان الأول إلى الثاني؛ الرمز `||` يعني واحدًا إلزاميًا، و`o{` يعني صفرًا أو عدة سجلات.

## ERD الكامل

```mermaid
erDiagram
    BLOOD_TYPES {
        TINYINT id PK
        VARCHAR name UK
    }
    DONORS {
        BIGINT id PK
        VARCHAR full_name
        VARCHAR phone
        DATE birth_date
        VARCHAR gender
        TINYINT blood_type_id FK
        TIMESTAMP created_at
    }
    EMPLOYEES {
        BIGINT id PK
        VARCHAR full_name
        VARCHAR phone
        VARCHAR job_title
        BOOLEAN is_active
        TIMESTAMP created_at
    }
    ROLES {
        SMALLINT id PK
        VARCHAR name UK
        VARCHAR description
    }
    PERMISSIONS {
        SMALLINT id PK
        VARCHAR name UK
        VARCHAR description
    }
    ROLE_PERMISSIONS {
        SMALLINT role_id PK, FK
        SMALLINT permission_id PK, FK
    }
    USERS {
        BIGINT id PK
        BIGINT employee_id FK, UK
        SMALLINT role_id FK
        VARCHAR username UK
        VARCHAR password_hash
        BOOLEAN is_active
        TIMESTAMP created_at
    }
    DONATIONS {
        BIGINT id PK
        BIGINT donor_id FK
        BIGINT employee_id FK
        DATETIME donated_at
        SMALLINT volume_ml
        VARCHAR eligibility
        VARCHAR notes
    }
    TEST_TYPES {
        SMALLINT id PK
        VARCHAR name UK
        VARCHAR description
    }
    TEST_RESULTS {
        BIGINT id PK
        BIGINT donation_id FK
        SMALLINT test_type_id FK
        BIGINT employee_id FK
        VARCHAR result
        DATETIME tested_at
        VARCHAR notes
    }
    BLOOD_COMPONENTS {
        SMALLINT id PK
        VARCHAR name UK
        VARCHAR description
    }
    STORAGE_LOCATIONS {
        SMALLINT id PK
        VARCHAR name UK
        VARCHAR description
        BOOLEAN is_active
    }
    BLOOD_UNITS {
        BIGINT id PK
        VARCHAR unit_code UK
        BIGINT donation_id FK
        SMALLINT component_id FK
        TINYINT blood_type_id FK
        SMALLINT location_id FK
        DATETIME collected_at
        DATETIME expires_at
        VARCHAR status
        BIGINT approved_by FK
        DATETIME approved_at
        VARCHAR discard_reason
    }
    HOSPITALS {
        BIGINT id PK
        VARCHAR name
        VARCHAR phone
        VARCHAR address
        VARCHAR contact_person
        TIMESTAMP created_at
    }
    PATIENTS {
        BIGINT id PK
        BIGINT hospital_id FK
        VARCHAR full_name
        TINYINT blood_type_id FK
        VARCHAR gender
        DATE date_of_birth
        TIMESTAMP created_at
    }
    BLOOD_REQUESTS {
        BIGINT id PK
        BIGINT patient_id FK
        DATETIME requested_at
        VARCHAR priority
        VARCHAR status
        VARCHAR notes
        BIGINT created_by FK
    }
    REQUEST_DETAILS {
        BIGINT id PK
        BIGINT request_id FK
        SMALLINT component_id FK
        TINYINT blood_type_id FK
        SMALLINT quantity_units
        VARCHAR notes
    }
    BLOOD_ISSUES {
        BIGINT id PK
        BIGINT request_id FK
        BIGINT employee_id FK
        DATETIME issued_at
        VARCHAR notes
    }
    ISSUE_DETAILS {
        BIGINT id PK
        BIGINT issue_id FK
        BIGINT request_detail_id FK
        BIGINT unit_id FK, UK
    }

    BLOOD_TYPES ||--o{ DONORS : classifies
    BLOOD_TYPES ||--o{ PATIENTS : identifies
    BLOOD_TYPES ||--o{ BLOOD_UNITS : labels
    BLOOD_TYPES ||--o{ REQUEST_DETAILS : requested_type

    DONORS ||--o{ DONATIONS : makes
    EMPLOYEES ||--o{ DONATIONS : registers
    DONATIONS ||--o{ TEST_RESULTS : has_tests
    TEST_TYPES ||--o{ TEST_RESULTS : defines
    EMPLOYEES ||--o{ TEST_RESULTS : performs
    DONATIONS ||--o{ BLOOD_UNITS : produces

    BLOOD_COMPONENTS ||--o{ BLOOD_UNITS : component
    BLOOD_COMPONENTS ||--o{ REQUEST_DETAILS : requested_component
    STORAGE_LOCATIONS ||--o{ BLOOD_UNITS : stores
    EMPLOYEES o|--o{ BLOOD_UNITS : approves

    HOSPITALS ||--o{ PATIENTS : registers
    PATIENTS ||--o{ BLOOD_REQUESTS : creates
    EMPLOYEES ||--o{ BLOOD_REQUESTS : records
    BLOOD_REQUESTS ||--|{ REQUEST_DETAILS : contains
    BLOOD_REQUESTS ||--o{ BLOOD_ISSUES : fulfilled_by
    EMPLOYEES ||--o{ BLOOD_ISSUES : issues
    BLOOD_ISSUES ||--|{ ISSUE_DETAILS : contains
    REQUEST_DETAILS ||--o{ ISSUE_DETAILS : fulfilled_with
    BLOOD_UNITS ||--o| ISSUE_DETAILS : issued_once

    EMPLOYEES ||--o| USERS : has_login
    ROLES ||--o{ USERS : assigned
    ROLES ||--o{ ROLE_PERMISSIONS : includes
    PERMISSIONS ||--o{ ROLE_PERMISSIONS : granted
```

## شرح العلاقات والكاردينالية

| العلاقة | النوع | التفسير |
|---|---|---|
| BloodTypes → Donors | 1:M | الفصيلة الواحدة يمكن أن تكون لمتبرعين متعددين، وكل متبرع له فصيلة مسجلة. |
| BloodTypes → Patients | 1:M | الفصيلة الواحدة قد تخص عدة مرضى. |
| Donors → Donations | 1:M | المتبرع يمكن أن يقدم عدة تبرعات. |
| Employees → Donations | 1:M | الموظف يمكنه تسجيل عدة تبرعات. |
| Donations → TestResults | 1:M | لكل تبرع نتائج فحوصات متعددة. |
| TestTypes → TestResults | 1:M | نوع الفحص يستخدم في نتائج كثيرة. |
| Donations → BloodUnits | 1:M | التبرع يمكن أن ينتج أكثر من وحدة/مكون. |
| BloodComponents → BloodUnits | 1:M | نوع المكون يحدد لوحدات كثيرة. |
| StorageLocations → BloodUnits | 1:M | موقع التخزين يحتوي وحدات متعددة. |
| Hospitals → Patients | 1:M | المستشفى يرتبط بعدة مرضى. |
| Patients → BloodRequests | 1:M | المريض يمكن أن يكون له عدة طلبات. |
| BloodRequests → RequestDetails | 1:M | الطلب يحتوي سطرًا أو أكثر من التفاصيل. |
| BloodRequests → BloodIssues | 1:M | يمكن تنفيذ الطلب على دفعات صرف متعددة. |
| BloodIssues → IssueDetails | 1:M | عملية الصرف تحتوي وحدات مصروفة متعددة. |
| RequestDetails → IssueDetails | 1:M | يمكن تلبية سطر الطلب عبر عدة وحدات وعلى دفعات. |
| BloodUnits → IssueDetails | 1:0..1 | الوحدة قد لا تصرف، وإذا صرفت لا يمكن صرفها مرة ثانية؛ يفرض ذلك UNIQUE على unit_id. |
| Roles ↔ Permissions | M:N | الدور يمتلك صلاحيات متعددة، والصلاحية قد ترتبط بأدوار متعددة عبر RolePermissions. |
| Employees → Users | 1:0..1 | الموظف له حساب دخول واحد كحد أقصى؛ employee_id فريد في Users. |
| Roles → Users | 1:M | الدور يمكن إسناده إلى عدة حسابات. |

## ملاحظات تصميمية مهمة
1. **الكمية:** `Donations.volume_ml` تقاس بالملليلتر، أما `RequestDetails.quantity_units` فتمثل عدد وحدات/أكياس الدم.
2. **حالة الوحدة:** تبدأ عادةً `quarantine`، ثم تصبح `available` بعد الاعتماد، وقد تصبح `discarded` أو `expired` أو `issued`.
3. **الاعتماد:** `BloodUnits.approved_by` اختياري قبل الاعتماد، ويرتبط بموظف من جدول Employees.
4. **نتائج الفحص:** القيد الفريد `(donation_id, test_type_id)` يمنع تكرار النوع نفسه للتبرع نفسه في هذا التصميم.
5. **الصرف:** `IssueDetails.unit_id` فريد لمنع ربط الوحدة بأكثر من سجل صرف. الإجراء `sp_issue_blood_unit` يتحقق من الطلب المعتمد، وصلاحية الوحدة واعتمادها ومطابقة الفصيلة والمكون والكمية.
6. **التوافق الطبي:** المخطط يوثق الفصائل والمكونات المطلوبة، لكنه لا ينفذ خوارزمية توافق سريرية؛ قرار المطابقة الطبية مسؤولية المختصين والبروتوكولات المعتمدة.

## ملفات مرتبطة
- [إنشاء الجداول والقيود](../database/01_schema.sql)
- [قاموس البيانات](DATA_DICTIONARY.md)
- [تحليل النظام](ANALYSIS.md)
- [التطبيع](NORMALIZATION.md)
- [خطة الاختبار](TEST_PLAN.md)

## كيفية عرض الرسم
افتح هذا الملف من صفحة GitHub؛ GitHub يعرض كتلة Mermaid كرسم. ولتعديل الرسم، عدّل الكود داخل كتلة `mermaid` مع الحفاظ على تطابقه مع `database/01_schema.sql`.
