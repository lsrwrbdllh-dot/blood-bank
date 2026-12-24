# ERD — مخطط الكيانات والعلاقات

المخطط التالي بصيغة Mermaid ER diagram. يمكن عرضه في GitHub مباشرة أو نسخه إلى محرر Mermaid.

```mermaid
erDiagram
  BLOOD_TYPES ||--o{ DONORS : classifies
  BLOOD_TYPES ||--o{ PATIENTS : identifies
  BLOOD_TYPES ||--o{ BLOOD_UNITS : labels
  BLOOD_TYPES ||--o{ REQUEST_DETAILS : requested_as
  DONORS ||--o{ DONATIONS : makes
  EMPLOYEES ||--o{ DONATIONS : registers
  DONATIONS ||--o{ TEST_RESULTS : tested_by
  TEST_TYPES ||--o{ TEST_RESULTS : defines
  EMPLOYEES ||--o{ TEST_RESULTS : performs
  DONATIONS ||--o{ BLOOD_UNITS : produces
  BLOOD_COMPONENTS ||--o{ BLOOD_UNITS : component
  STORAGE_LOCATIONS ||--o{ BLOOD_UNITS : stores
  EMPLOYEES ||--o{ BLOOD_UNITS : approves
  HOSPITALS ||--o{ PATIENTS : registers
  PATIENTS ||--o{ BLOOD_REQUESTS : requests
  EMPLOYEES ||--o{ BLOOD_REQUESTS : creates
  BLOOD_REQUESTS ||--|{ REQUEST_DETAILS : contains
  BLOOD_REQUESTS ||--o{ BLOOD_ISSUES : fulfilled_by
  EMPLOYEES ||--o{ BLOOD_ISSUES : issues
  BLOOD_ISSUES ||--|{ ISSUE_DETAILS : contains
  REQUEST_DETAILS ||--o{ ISSUE_DETAILS : fulfilled_with
  BLOOD_UNITS ||--o| ISSUE_DETAILS : issued_once
  EMPLOYEES ||--o{ USERS : owns
  ROLES ||--o{ USERS : assigned
  ROLES ||--o{ ROLE_PERMISSIONS : has
  PERMISSIONS ||--o{ ROLE_PERMISSIONS : grants
```

## شرح العلاقات
- **1:M**: فصيلة واحدة يمكن أن ترتبط بمتبرعين ومرضى ووحدات كثيرة؛ والمتبرع له عدة تبرعات.
- **1:M**: التبرع له عدة نتائج فحوصات وقد ينتج عدة وحدات.
- **1:M**: المستشفى لديه عدة مرضى، والمريض يمكن أن يكون له عدة طلبات.
- **1:M**: الطلب يحتوي عدة تفاصيل، وقد ينفذ عبر أكثر من عملية صرف.
- **M:N**: الأدوار والصلاحيات علاقة متعدد إلى متعدد، وحُلّت بجدول الربط RolePermissions.
- **0..1**: الوحدة قد لا تصرف بعد، وإذا صرفت فلا يمكن أن ترتبط إلا بسجل صرف واحد؛ قيد UNIQUE على IssueDetails.unit_id يفرض ذلك.

## المفاتيح
كل جدول تشغيلي له PK مستقل. المفاتيح الخارجية موضحة في مخطط الجداول داخل DATA_DICTIONARY.md. أسماء المفاتيح في قاعدة البيانات تبدأ بـ fk_، والقيود الفريدة تبدأ بـ uq_ عند تسميتها.
