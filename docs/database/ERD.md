# Entity relationship diagrams

Generated from the database catalog on 2026-12-05 (59 tables, 94 foreign keys). One diagram per schema; a table from another schema appears without columns. Diagrams list key columns only (all columns: `apps/api/prisma/schema.prisma`). Links to `org.company` and `org.branch` are left out outside `org` and `iam` to keep the diagrams readable.

## accounting

```mermaid
erDiagram
  accounting_account ||--o{ accounting_account : "company_id, parent_id"
  accounting_fiscal_period ||--o{ accounting_journal : "company_id, fiscal_period_id"
  accounting_journal ||--o{ accounting_journal : "company_id, reversal_of_id"
  accounting_account ||--o{ accounting_journal_line : "company_id, account_id"
  accounting_journal ||--o{ accounting_journal_line : "company_id, journal_id"
  accounting_account ||--o{ accounting_tax_code : "company_id, output_account_id"
  accounting_tax_code ||--o{ accounting_tax_rate : "company_id, tax_code_id"
  accounting_tax_code ||--o{ accounting_tax_settings : "company_id, default_tax_code_id"
  accounting_account {
    uuid id PK
    uuid company_id FK
    uuid parent_id FK
  }
  accounting_fiscal_period {
    uuid id PK
    uuid company_id FK
  }
  accounting_journal {
    uuid id PK
    uuid company_id FK
    uuid branch_id FK
    uuid fiscal_period_id FK
    uuid reversal_of_id FK
  }
  accounting_journal_line {
    uuid id PK
    uuid company_id FK
    uuid journal_id FK
    uuid account_id FK
  }
  accounting_posting_settings {
    uuid company_id PK
  }
  accounting_tax_code {
    uuid id PK
    uuid company_id FK
    uuid output_account_id FK
  }
  accounting_tax_rate {
    uuid id PK
    uuid company_id FK
    uuid tax_code_id FK
  }
  accounting_tax_settings {
    uuid company_id PK, FK
    uuid default_tax_code_id FK
  }
```

## crm

```mermaid
erDiagram
  crm_customer ||--o{ crm_vehicle : "company_id, customer_id"
  crm_customer {
    uuid id PK
    uuid company_id FK
  }
  crm_vehicle {
    uuid id PK
    uuid company_id FK
    uuid customer_id FK
  }
```

## iam

```mermaid
erDiagram
  iam_credential ||--o{ iam_auth_session : "subject (cascade)"
  org_company ||--o{ iam_role : "company_id"
  org_company ||--o{ iam_role_assignment : "company_id"
  org_branch ||--o{ iam_role_assignment : "company_id, branch_id"
  iam_role ||--o{ iam_role_assignment : "company_id, role_id"
  iam_user ||--o{ iam_role_assignment : "user_id"
  iam_auth_session {
    uuid id PK
    text subject FK
  }
  iam_credential {
    text subject PK
  }
  iam_role {
    uuid id PK
    uuid company_id FK
  }
  iam_role_assignment {
    uuid id PK
    uuid company_id FK
    uuid user_id FK
    uuid role_id FK
    uuid branch_id FK
  }
  iam_user {
    uuid id PK
  }
```

## inventory

```mermaid
erDiagram
  inventory_part_category ||--o{ inventory_part : "company_id, category_id"
  inventory_part ||--o{ inventory_reorder_level : "company_id, part_id"
  inventory_part ||--o{ inventory_stock : "company_id, part_id"
  inventory_part ||--o{ inventory_stock_movement : "company_id, part_id"
  purchasing_supplier ||--o{ inventory_stock_movement : "company_id, supplier_id"
  inventory_part ||--o{ inventory_stock_transfer_line : "company_id, part_id"
  inventory_stock_transfer ||--o{ inventory_stock_transfer_line : "transfer_id"
  inventory_part {
    uuid id PK
    uuid company_id FK
    uuid category_id FK
  }
  inventory_part_category {
    uuid id PK
    uuid company_id FK
  }
  inventory_reorder_level {
    uuid company_id FK
    uuid branch_id PK, FK
    uuid part_id PK, FK
  }
  inventory_stock {
    uuid company_id FK
    uuid branch_id PK, FK
    uuid part_id PK, FK
  }
  inventory_stock_movement {
    uuid id PK
    uuid company_id FK
    uuid branch_id FK
    uuid part_id FK
    uuid supplier_id FK
  }
  inventory_stock_transfer {
    uuid id PK
    uuid company_id FK
    uuid from_branch_id FK
    uuid to_branch_id FK
  }
  inventory_stock_transfer_line {
    uuid transfer_id PK, FK
    integer line_no PK
    uuid company_id FK
    uuid part_id FK
  }
```

## org

```mermaid
erDiagram
  org_company ||--o{ org_branch : "company_id"
  org_company ||--o{ org_company_logo : "company_id"
  org_branch {
    uuid id PK
    uuid company_id FK
  }
  org_company {
    uuid id PK
  }
  org_company_logo {
    uuid company_id PK, FK
  }
```

## platform

```mermaid
erDiagram
  iam_user ||--o{ platform_export_job : "requested_by"
  iam_user ||--o{ platform_notification : "user_id"
  platform_audit_event {
    uuid id PK
  }
  platform_document_sequence {
    uuid company_id PK
    text doc_type PK
    text series PK
  }
  platform_export_job {
    uuid id PK
    uuid company_id FK
    uuid requested_by FK
  }
  platform_notification {
    uuid id PK
    uuid company_id FK
    uuid user_id FK
  }
  platform_outbox_event {
    uuid id PK
  }
```

## purchasing

```mermaid
erDiagram
  purchasing_supplier ||--o{ purchasing_supplier_bill : "company_id, supplier_id"
  purchasing_supplier_bill ||--o{ purchasing_supplier_bill_line : "bill_id"
  inventory_stock_movement ||--o{ purchasing_supplier_bill_line : "company_id, movement_id"
  purchasing_supplier_bill ||--o{ purchasing_supplier_payment : "bill_id"
  purchasing_supplier {
    uuid id PK
    uuid company_id FK
  }
  purchasing_supplier_bill {
    uuid id PK
    uuid company_id FK
    uuid branch_id FK
    uuid supplier_id FK
  }
  purchasing_supplier_bill_line {
    uuid bill_id PK, FK
    integer line_no PK
    uuid company_id FK
    uuid movement_id FK
  }
  purchasing_supplier_payment {
    uuid id PK
    uuid bill_id FK
  }
```

## reporting

```mermaid
erDiagram
  reporting_alert_check {
    uuid company_id PK, FK
  }
  reporting_alert_event {
    uuid id PK
    uuid company_id FK
    uuid branch_id FK
  }
  reporting_alert_settings {
    uuid company_id PK, FK
  }
  reporting_sales_target {
    uuid id PK
    uuid company_id FK
    uuid branch_id FK
  }
```

## workshop

```mermaid
erDiagram
  crm_customer ||--o{ workshop_appointment : "company_id, customer_id"
  crm_vehicle ||--o{ workshop_appointment : "company_id, vehicle_id"
  workshop_job_card ||--o{ workshop_appointment : "job_id"
  workshop_job_card ||--o{ workshop_inspection_item : "company_id, job_id"
  workshop_job_card ||--o{ workshop_invoice : "company_id, job_id"
  workshop_invoice ||--o{ workshop_invoice : "credit_of_id"
  workshop_quote ||--o{ workshop_invoice : "quote_id"
  workshop_invoice ||--o{ workshop_invoice_line : "invoice_id"
  workshop_job_card ||--o{ workshop_job_addition : "company_id, job_id"
  workshop_job_addition ||--o{ workshop_job_addition_item : "addition_id"
  workshop_bay ||--o{ workshop_job_card : "bay_id"
  workshop_job_category ||--o{ workshop_job_card : "company_id, category_id"
  crm_customer ||--o{ workshop_job_card : "company_id, customer_id"
  crm_vehicle ||--o{ workshop_job_card : "company_id, vehicle_id"
  workshop_job_card ||--o{ workshop_job_event : "company_id, job_id"
  workshop_job_card ||--o{ workshop_job_part : "company_id, job_id"
  inventory_part ||--o{ workshop_job_part : "company_id, part_id"
  purchasing_supplier ||--o{ workshop_job_part : "company_id, supplier_id"
  workshop_job_card ||--o{ workshop_job_photo : "company_id, job_id"
  workshop_job_addition ||--o{ workshop_job_task : "addition_id"
  workshop_job_card ||--o{ workshop_job_task : "company_id, job_id (cascade)"
  workshop_invoice ||--o{ workshop_payment : "invoice_id"
  workshop_job_card ||--o{ workshop_quote : "company_id, job_id"
  workshop_job_task ||--o{ workshop_quote_line : "job_id, task_id"
  workshop_job_part ||--o{ workshop_quote_line : "job_part_id"
  workshop_quote ||--o{ workshop_quote_line : "quote_id (cascade)"
  workshop_job_card ||--o{ workshop_task_time_entry : "company_id, job_id"
  workshop_job_task ||--o{ workshop_task_time_entry : "job_id, task_id"
  workshop_appointment {
    uuid id PK
    uuid company_id FK
    uuid branch_id FK
    uuid customer_id FK
    uuid vehicle_id FK
    uuid job_id FK
  }
  workshop_bay {
    uuid id PK
    uuid company_id FK
    uuid branch_id FK
  }
  workshop_inspection_item {
    uuid company_id FK
    uuid job_id PK, FK
    text item_key PK
  }
  workshop_invoice {
    uuid id PK
    uuid company_id FK
    uuid job_id FK
    uuid quote_id FK
    uuid credit_of_id FK
  }
  workshop_invoice_line {
    uuid invoice_id PK, FK
    integer line_no PK
  }
  workshop_job_addition {
    uuid id PK
    uuid company_id FK
    uuid job_id FK
  }
  workshop_job_addition_item {
    uuid addition_id PK, FK
    integer line_no PK
  }
  workshop_job_card {
    uuid id PK
    uuid company_id FK
    uuid branch_id FK
    uuid customer_id FK
    uuid vehicle_id FK
    uuid bay_id FK
    uuid category_id FK
  }
  workshop_job_category {
    uuid id PK
    uuid company_id FK
  }
  workshop_job_event {
    uuid id PK
    uuid company_id FK
    uuid job_id FK
  }
  workshop_job_part {
    uuid id PK
    uuid company_id FK
    uuid job_id FK
    uuid part_id FK
    uuid supplier_id FK
  }
  workshop_job_photo {
    uuid id PK
    uuid company_id FK
    uuid job_id FK
  }
  workshop_job_task {
    uuid id PK
    uuid company_id FK
    uuid job_id FK
    uuid addition_id FK
  }
  workshop_labour_rate {
    uuid id PK
    uuid company_id FK
    uuid branch_id FK
  }
  workshop_payment {
    uuid id PK
    uuid invoice_id FK
  }
  workshop_pricing_settings {
    uuid company_id PK, FK
  }
  workshop_quote {
    uuid id PK
    uuid company_id FK
    uuid job_id FK
  }
  workshop_quote_line {
    uuid quote_id PK, FK
    integer line_no PK
    uuid job_id FK
    uuid task_id FK
    uuid job_part_id FK
  }
  workshop_task_time_entry {
    uuid id PK
    uuid company_id FK
    uuid job_id FK
    uuid task_id FK
  }
  workshop_workshop_hours {
    uuid company_id FK
    uuid branch_id PK, FK
    integer weekday PK
  }
  workshop_workshop_schedule {
    uuid company_id FK
    uuid branch_id PK, FK
  }
```
