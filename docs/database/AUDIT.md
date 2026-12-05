# Database audit, phase 1 (2026-12-05)

Scope: the PostgreSQL database and how the API uses it. Structure and data checks ran read-only on the local development database with the synthetic demo company. One read-only query on the production (Neon) database checked role settings. Diagrams: [ERD.md](ERD.md).

## Verdict

The schema is sound and does not need a rebuild. Integrity is enforced in the database as well as in the API. The work worth doing is in access privileges, limits on long-running statements, report performance and backups.

## What exists

| Item | Found |
| --- | --- |
| Engine | PostgreSQL 16.16 (local and Neon) |
| Tables | 59 in 9 schemas (`accounting`, `crm`, `iam`, `inventory`, `org`, `platform`, `purchasing`, `reporting`, `workshop`), plus Prisma's migration history |
| Primary keys | Every table |
| Foreign keys | 94, all validated: 91 `ON DELETE RESTRICT`, 3 `CASCADE` |
| Check / exclusion constraints | 154 / 2 |
| Functions | 37: 36 trigger guards and `reporting.search_normalize`; none `SECURITY DEFINER` |
| Triggers | On 32 tables: balanced and immutable journals, immutable movements, payments and audit events, status guards |
| Views | 1; no materialized views |
| Money and time | No `float`, `real`, `money` or time-zone-less timestamp columns |
| Retry safety | Unique idempotency keys on journals, payments, stock movements, supplier bills, supplier payments and transfers |
| Data access | Prisma; 78 parameterised raw queries, no `$queryRawUnsafe` or `$executeRawUnsafe` |
| Concurrency | Row locks and advisory locks in the posting, billing, stock and workshop services; `REPEATABLE READ` for reports |
| Change columns | `created_at` on 31 tables, `updated_at` on 17, optimistic `version` on 25 |

## Data integrity on the demo data

No findings: unbalanced journals 0, journals without lines 0, negative stock 0, invoices where net plus tax differs from the total 0, invoices paid above their total 0, journal lines in another company 0. All 116 stock rows equal the latest movement of their part and branch, and following each movement history shows no break. This is demonstration data, not proof for every path; the constraints and the integration tests are the standing guarantee.

## Changed in this phase

Migration `20261210090000_lookup_indexes`. Measured on a throwaway database with 120,000 vehicles and 600,000 stock movements (synthetic, loaded with triggers off, this PC, warm cache, one run each):

| Query | Before | After |
| --- | --- | --- |
| A customer's vehicles | sequential scan, 12.3 ms | index scan, 0.15 ms |
| A part's latest 100 movements, all branches | parallel sequential scan, 29.0 ms | index scan, 0.33 ms |
| The same for two branches (control) | 0.22 ms | 0.29 ms (same index as before) |
| Cost: insert 20,000 movements | 1.01 s | 1.47 to 1.56 s |

Index sizes at that volume: 3 MB (vehicles) and 23 MB (movements). On today's data volumes nobody would notice either way; the point is that these lookups no longer grow with the whole table. The build blocks writes to the table while it runs (Prisma runs migrations in a transaction). Roll back with `DROP INDEX crm.vehicle_company_id_customer_id_idx, inventory.stock_movement_part_id_created_at_idx;` in a new migration.

## Findings not changed

| # | Finding | Risk | Proposal | Needs |
| --- | --- | --- | --- | --- |
| 1 | The production role queried is not a superuser but owns the tables and may create roles and bypass row security. If the API connects as it, an API compromise could disable the guard triggers. The local role is a superuser | High | A separate runtime role with no ownership; migrations keep the owner | Owner creates the credential and changes `DATABASE_URL` |
| 2 | `statement_timeout` and `lock_timeout` are 0 (production idle-in-transaction limit is 5 min) | Medium | Set both on the runtime role; long exports need their own allowance | Measurement of the slowest legitimate statements |
| 3 | No restore has been tested; Neon history is 6 hours on the current plan | High | Scheduled dumps and a rehearsed restore | Owner decision on plan and storage |
| 4 | Several report endpoints miss their latency targets on large data ([PERFORMANCE.md](../PERFORMANCE.md)) | Medium | Period summaries, reconciled to the ledger; repeatable measurement scripts first | Separate phase |
| 5 | No row-level security: company and branch isolation rests on the API and composite foreign keys | Medium | Consider after finding 1 | Design decision |
| 6 | `quote_line`, `invoice_line` and `job_addition_item` have no `company_id` (the data blueprint asks for it on scoped rows) | Low | Add with backfill if row-level security is adopted | Multi-step migration |
| 7 | Cascading deletes on `job_task` (from job card), `quote_line` (from quote) and `auth_session` (from credential) | Low | Keep: child rows of their parent; guards restrict changes to authorised work and issued quotes | None |
| 8 | Many foreign keys have no index covering all their columns. Most are served by another index or by no query | Low | Add only for a measured query, as above | Evidence |
| 9 | Trigger functions do not pin `search_path` | Low | Pin it when finding 1 is done | Migration |
| 10 | `platform.audit_event` and `outbox_event` are the largest tables locally. Delivered outbox events are deleted after a set period; audit events are kept | Low | Decide audit retention before partitioning anything | Owner decision |

## Stored procedures

None are proposed. Business rules live in the API services; the database guards invariants with constraints and triggers. Moving calculations into procedures would give each rule two owners.

## Not in the product

Departments, HR and payroll, point of sale, purchase orders and goods-receiving documents (receipts are stock movements billed by supplier bills) and a separate expenses module do not exist. No tables were invented for them; tax, payroll and payment decisions are still open ([DECISIONS.md](../DECISIONS.md)).

## Not done in this phase

Column-by-column descriptions; execution plans for every query; load or concurrency testing beyond the existing integration tests; a check of which role the production `DATABASE_URL` uses; machine rendering of the diagrams.
