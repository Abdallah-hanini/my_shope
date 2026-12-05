# Delivery status

## Summary

| Phase | Status |
|---|---|
| 0 Foundation | **Approved by the owner on 2026-11-25.** |
| 1 Identity/org/accounting | **In progress.** API (P1-01 to P1-09) and web ERP screens with staff sign-in (P1-10, web part) are implemented and verified. Customer app has a development-only Keycloak login foundation; customer registration/OTP is not enabled. Still to do: manager app sign-in and screens, maker-checker (P1-12, needs D-11) and opening balances (P1-13, needs D-14). Gate not yet claimed. |
| AUTO360 UI/UX | **Increment 1 done:** audit, catalog (380 views), design system, app shell, executive dashboard (WEB-001). **Increment 2 done:** users, roles and permission matrix (WEB-224/225/226). **Increment 3 done:** trial balance and general ledger (WEB-122/100). **Increment 4 done:** global search (WEB-237). **Increment 5 done:** export centre (WEB-205). **Increment 6 done:** notification inbox with the outbox dispatcher (P1-11). |
| Shop server (L-01 to L-05) | **Implemented and verified on Linux Docker.** Not yet installed on the real Windows PC. |
| 3 Sales/POS/workshop | **In progress:** workshop job cards (check-in, inspection, photos, tasks, assignment, QC and rework, additional work, labour time, bays, appointments, printouts, delivery). D-05 decided (tax configured by the accountant); tax, labour-rate and letterhead settings, priced quotes, invoices, payments and paid handover done. Parts on jobs, quotes and invoices done (D-06). |
| 2 Catalog/inventory/procurement | **In progress:** parts catalogue, stock at weighted average, receipts and counted adjustments; suppliers, supplier bills matched to deliveries, supplier payments; special orders; transfers between branches. Not yet: purchase orders, returns to suppliers. |
| 4–7 | Not started. |

## 2026-12-05: Database audit, phase 1, and two lookup indexes

- Owner's database brief: audit first. Report and diagrams in `docs/database/`. Verdict: no rebuild needed; main risks are database privileges, no statement limits, untested restore and report speed.
- Migration `20261210090000_lookup_indexes` (a customer's vehicles; a part's movements). Measured on synthetic volume; costs some insert speed on stock movements.
- Not applied to production. Merging to `main` applies it there.
- Run: build, type-check, lint, unit, migration drift check, API integration 318/318.
- Newer than the entries below: demo mode is on in production (view only, synthetic company).

## 2026-12-05: Cloud API and database reachable

- Observed (read-only), after the owner added the database settings and redeployed: `/api/v1/health/ready` returns 200 with the database up; Neon database `erp` has 61 tables and a migration history; the web sign-in page returns 200.
- Not yet verified: first owner account, signing in, any page behind sign-in, backups and restore.
- Open: demo-mode settings were added to the API project after its last deployment, so they take effect at the next one; `AUTH_SETUP_TOKEN` and `CRON_SECRET` also apply to previews.

## 2026-12-05: Redesign brief, gap slice (confirmations, New menu, money owed)

- Compared parts of the owner's new redesign brief with the web ERP; most had been built earlier (docs/UI_TRANSFORMATION.md). Not a full section-by-section audit.
- Added: a confirmation dialog before removing a user's role, deleting a role, resetting a password or removing a check-in photo; a header "New" menu with the permitted shortcuts (hidden on phones); a dashboard "Money owed" panel from the receivables and payables aging reports (needs `reports.financial.read`).
- Header room: the search field now appears from 1280 px (an icon below that), the company switcher is narrower below 1536 px and a lone company name shortens itself; measured with the long demo company name at 1024, 1280, 1440 and 1920 px, no clipped breadcrumb on the dashboard or receivables report.
- No API, schema or permission changes. The server still enforces every action.
- Run: build, type-check, lint, unit tests, browser 58/58 (two new checks).
- Not done from the brief: POS, HR, payroll and purchase orders (modules do not exist), server-side paging of long lists, bulk changes, a full accessibility scan of every screen.

## 2026-12-05: Likely cause of hydration error #418 removed (not proven)

- Evidence from CI (pull request #7, accounts page, artifact `e2e-diag`): server and browser bodies show the same content; the server page had one late piece, the header search, swapped in after the page by React's delayed reveal. Next 15.5.29 bundles a React 19.2 canary that sends large `Suspense` boundaries this way; on this PC 80 of 80 company pages did.
- Change: `AppShell` no longer wraps `HeaderSearch` in `Suspense` (company pages are rendered on request). Afterwards 0 of 80 pages send a late piece.
- Not proven: the error was not reproduced here, including 135 loads timed around the swap on a slowed processor. The CI evidence step stays so a recurrence is captured.
- Run: type-check, lint, web unit tests, build, browser 56/56.

## 2026-12-05: Intermittent hydration error, still open

- CI `verify` on `main` ec22643 failed once: React #418 on the audit log page (55/56). The next run on `main` (7b48a3d) passed.
- Not reproduced here: 220 loads of the audit page (also with slowed processor and network) and 8 full browser runs, all 56/56. Cause unknown; the same error was seen earlier on other pages.
- Prepared: CI keeps the server and browser HTML as artifact `e2e-diag` when it happens again.
- Production: `auto360-api` still has no successful production deployment; `DATABASE_URL` was missing from its settings when last checked.

## 2026-12-05: Remaining library advisories and branch protection

- Branch `fix/library-advisories`: `zod` 3.25.76 → 4.6.7 (`z.guid()` keeps the accepted identifiers as before; the money message and the DTO contract test adapted), `deepmerge-ts` ^8.0.2 and `cross-spawn` ^7.1.2 overrides. Default validation messages for rules without our own text are now zod 4's wording.
- Open: `uuid` 8 inside `exceljs` (moderate; the flaw is in functions exceljs does not call) and advisories in the mobile build tools (the mobile apps are not deployed).
- Run locally: format, type-check, lint, unit tests, build, contracts, API integration 318/318 and schema drift, worker 2/2, smoke 11/11, browser 56/56.
- GitHub (repository now named `auto360-erp`, stays public by owner choice): `main` requires `verify` and `deploy-verify`, also for administrators; no force push or deletion.
- Owner decisions: the product film stays public; the owner edits the Vercel settings. The API stays undeployed until `DATABASE_URL` holds a `postgresql://` address.

## 2026-12-05: Fix for the failing checks and two library advisories

- CI cause on the latest branch: the browser suite ran with the 30-second alerts reuse on, so the dashboard did not show the new "sales behind target" alert at once. Reproduced locally (55/56); `scripts/e2e-web.mjs` now sets `ALERTS_CACHE_SECONDS=0` (56/56). Users can still wait up to 30 seconds after saving a target.
- `pnpm-workspace.yaml` overrides: `next>postcss` ^8.5.18 and `effect` ^3.22.1. Still open for web/API: `zod` 3.25.76 (fix needs the version 4 migration; our array schemas have maximum lengths) and `deepmerge-ts` (inside the Prisma CLI, major version).
- Run locally: format, type-check, lint, unit tests, build, contracts, API integration 318/318 and schema drift, worker integration, smoke 11/11, browser 56/56. The `deploy-verify` job was not run here.

## 2026-12-04: Production deployment audit (read-only; nothing deployed or changed in the cloud)

- Web `auto360-erp`: production serves `main` 659f8a6; the sign-in page answers 200 with security headers.
- API `auto360-api`: no successful production deployment (404). Last build: "Neither DIRECT_URL nor DATABASE_URL contains a postgresql:// address".
- Neon `auto360-erp`, database `erp`: no tables, no migrations. Restore history 6 hours (free plan).
- `DATABASE_URL`, `AUTH_SECRET`, `DIRECT_URL`, `AUTH_SETUP_TOKEN`, `CRON_SECRET` apply to Preview as well as Production; the last two are stored readable.
- CI: `verify` fails on `main` (smoke test) and on `feature/demo-user-switcher` f73689f (web end-to-end); `deploy-verify` passes. No CI run for `feature/interactive-campaign`. `main` is not protected.
- GitHub repository is public.
- `pnpm audit --prod`: 43 advisories (1 critical, in mobile tooling); high ones reaching web/API through `zod`, `postcss` (Next.js), `effect` and `deepmerge-ts` (Prisma CLI).
- Next: owner re-enters the database address and narrows the secrets to Production; fix CI; owner approves the merge to `main`; then first owner, smoke test.

## 2026-12-04: Interactive product film (campaign)

Requested by the owner's campaign brief; chosen scope: interactive film first, one 30-second video, no Remotion, real app screens without sound, English and Arabic. Details in `marketing/interactive-video/README.md`.

- Public page `/{locale}/experience`: introduction, a question that waits, three paths (workshop, stock and purchasing, business overview), full film, controls, captions, transcript, pins and links to real screens through sign-in. Demo sign-in returns to a film link.
- Videos: 1080×1920, 30 fps, 30 s, silent, English and Arabic, with captions and posters.
- Checks: type-check, lint, unit tests, build, 56 ERP browser checks, 33 film browser checks (desktop and 360 px phone, both languages, accessibility scan). API integration tests not re-run: the API is unchanged.
- Security: the page calls no API; its pictures are of synthetic demo data but are public in any deployment of this build. Product screens still require sign-in and permissions.
- Open: owner approval to publish, native review of the Arabic copy, a destination for visitors without accounts, rights to the name, licensed sound and footage; the 15 s, 6 s and landscape cuts.
- Assumption: no point of sale is claimed (D-08 open).

## 2026-12-04: Appointments screen (WEB-010)

- A week strip with each day's bookings, day figures (waiting to arrive, checked in, free times, bay time booked), filters by status, search and free times, a day view with clearer booking cards and bay marks, and a list view. A closed day offers the next open one; bookings on a day without hours are no longer hidden.
- API: the day response also returns the week (Sunday first) with counts by status, for the same branch and scope. No migration.
- Times on this screen use the 24-hour clock in both languages.
- Checks: type-check, lint, format, unit tests, build, 318 API integration tests (with migration drift), 56 browser checks; screenshots with an automated accessibility scan on desktop, phone, Arabic and dark theme.
- Search and status filters apply in the web app to the day's full list, which the API returns unpaged.

## 2026-12-04: Job cards screen, job categories and filters (T-73)

- Job categories (kind of work): add, rename (English and Arabic), switch off; a job takes one or none, at check-in or later. Migration `20261209090000_job_categories`.
- Decision (owner, 2026-12-04): the category alone may be set or changed on delivered and cancelled jobs. The database guard allows exactly that; every other change is still refused. Each change is audited and shown on the timeline.
- Job cards screen: open, delivered, cancelled or all; overdue and no-technician filters; search, technician, branch, category and status, each choice with its count; board grouped into four stages; clearer cards and list. The job page shows its progress and category.
- Scope: jobs, counts and filter choices are limited to the caller's branches on the server. Setting a category needs workshop.job.manage on the branch; keeping the category list needs it company-wide.
- Checks: type-check, lint, format, unit tests, build, 317 API integration tests (including migration drift), 56 browser checks twice in a row. Earlier runs had intermittent failures: the staff deactivation check twice, the billing check once, one report export API test once. Causes not established.
- Limits: at most 200 jobs per view, no server-side paging. The manager and customer apps do not show categories.

## 2026-12-04: Inventory filters and category views (T-74)

- Parts list filters by search, brand, branch, stock state and category, with counts from the API; the categories page shows stock figures per category; stock value is broken down by category. English and Arabic. No migration.
- Assumptions: "needs reorder" is the existing low-stock rule at any branch looked at; "no stock" is zero on hand in all of them.
- Scope: counts, values and the branch choice are limited to the caller's branches on the server.
- Checks: type-check, lint, format, unit tests, build, 314 API integration tests, browser suite.
- Limits: at most 500 parts per list, no server-side paging.

## 2026-12-04: Sample company for demonstrating the reports

- `pnpm demo:showcase` (after `pnpm build`, app stopped) builds a second, separate company "Gulf Auto Care (demo data)" (code `GAC-DEMO`): two branches, a year of jobs, invoices, payments, purchasing, stock, expenses, sales targets and bookings, with invented English and Arabic names. All records are created through the API, so validation, permissions, posting rules and audit apply. It runs only against a local, non-production database, once.
- History is produced with a simulated clock inside the script's own process: dates and timestamps are sample values, not real events.
- Loaded into the local development database on 2026-12-04 (about 970 jobs, 950 invoices, 4,300 journals). The existing company was not changed. A dump taken before loading is in `~/auto360-backups` on this machine.
- Synthetic assumptions, not decisions for production: QAR; a 5% "DEMO5" tax for illustration only (D-05 still means the accountant configures real tax); labour 180/hour; invented prices, rents, staff costs and targets. Posted records cannot be deleted; to remove the sample, restore the dump or reset the development database.
- Access: the listed demo accounts hold the same roles in the sample company. The accounts created only for the sample (`@showcase.invalid`) have no sign-in, and the builder's platform-administrator flag is removed at the end, also after a failure.
- Reconciled in the run: trial balance, balance sheet, cash flow, receivables, payables, stock movement and valuation; tax and sales equal the ledger.
- Known gaps seen on screen: report part names and invoice line descriptions stay in English in the Arabic view; "This month" is thin in the first days of a month; "This year" profit and loss compares with a nearly empty 2025.

## 2026-12-04: Part categories

- Optional category per part: manage at Parts → Categories, choose on add or edit, filter the list. API: `part-categories` (read `inventory.read`; change `inventory.manage` for the whole company), audited, names unique per company, deactivated never deleted.
- Migration `20261208090000_part_categories` (new table and nullable column; run `pnpm db:migrate`).
- Local development data only (2026-12-04): all 67 local parts assigned to a category through the API services (audited): six by name, one test part to "Other". No other environment was changed, and the schema migration itself assigns nothing.
- Assumptions: one level, no sub-categories; no effect on costing or accounts; existing parts start without a category; reports are not grouped by category yet.
- Security: the composite foreign key keeps a part in its own company's categories; a chosen category must be active.
- Evidence: format, lint, typecheck, unit tests, build; no migration drift; API integration tests 312/312 on a temporary database; browser suite with the category steps.

## 2026-12-04: Four themes and interaction polish

- Ivory Luxury (default), Modern Light, Midnight Luxury, Slate Professional and System, from a header switcher; see [docs/DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md) and section 10 of [docs/UI_TRANSFORMATION.md](docs/UI_TRANSFORMATION.md), which lists what is not done.
- Assumption: the theme is a per-browser preference, not saved on the user account. The default changed from "System" to Ivory.
- Security: presentation only; the preference cookie is read against a fixed list.
- Evidence: format, lint, typecheck, unit tests, build; browser suite 55/55 on a temporary database; theme check on six screens with axe. API integration tests not run (API unchanged).

## 2026-12-03: API read performance, first increment

- Measured at volume (synthetic, 172,000 journals), then fixed: the stock movement report failing with 500, and slow search, dashboard, alerts, targets, low stock, aging and statements. Before and after figures, causes and what was not measured: [docs/PERFORMANCE.md](docs/PERFORMANCE.md).
- New migration `20261207090000_search_trigram_indexes` (run `pnpm db:migrate`); `shm_size: 256mb` for PostgreSQL in both compose files (takes effect when the container is recreated).
- Evidence: API and web build, typecheck, lint and unit tests; API integration tests 309/309 on a fresh database; no schema drift; 23 endpoint responses identical before and after.
- Not run: browser end-to-end and smoke tests.
- Open: dashboard, alerts, several reports and all latency under 50 and 100 users are still above target.

## 2026-12-03: CI smoke test and sample sales seed repaired

- CI `verify` had failed at the smoke test, on `main` too: the API starts there in production mode and refused the plain-http Keycloak address copied from `.env.example`. The smoke test now sets its own; `SMOKE_WEB_PORT` is optional. The browser test step in CI uses port 3001, which the dev Keycloak registers.
- `demo:seed` broke database rules (vehicle numbers, part units, opening stock, job and quote order, dated labour rate). It now creates labour-only quotes and invoices: two delivered and paid jobs, one approved job.
- Evidence: smoke 11/11 locally; seed run twice on a fresh database with balanced journals; API typecheck, lint and unit tests.
- Open: the CI browser test step has not run in CI since the smoke test began failing.

## 2026-12-03: Vercel preview builds no longer migrate

- `apps/api/scripts/migrate-deploy.sh` runs `prisma migrate deploy` only when `VERCEL_ENV=production`; preview and development builds skip it, and a build without `VERCEL_ENV` fails.
- Open (owner): `auto360-api` has not deployed: the build finds no `postgresql://` address in `DATABASE_URL` or `DIRECT_URL`. Preview and Production share those entries; Preview needs its own database.

## 2026-12-04: Warm minimal redesign pass

- New identity across the web ERP (and, through the tokens, the mobile apps); shared data table, searchable dropdowns, saved notification, navigation progress bar, three dashboard panels. Scope, defects fixed and what is not done: [docs/UI_TRANSFORMATION.md](docs/UI_TRANSFORMATION.md) section 9. No API, database or permission change.
- Evidence: lint, type check and build; 331 unit tests; browser suite 55/55 on a temporary database (includes the accessibility scan, permissions and the business workflows); a headless sweep of 58 screens on local synthetic data at 1440, 768 and 390 px in English and Arabic. API integration tests not rerun (no API change in this pass).

## 2026-12-04: Faster and easier local use

- `pnpm start:local` (Windows: `scripts/start-local.cmd`) builds and runs the system in one step; local database only.
- Live alerts are reused per caller for `ALERTS_CACHE_SECONDS` (default 30, 0 = off). Permissions and settings are still read on every request; `asOf` shows when figures were computed. Stock or payment changes can take up to that long to show in alerts.
- Web: loading placeholder inside a company (removed later the same day: it left forms stuck on "Saving…"), dashboard shortcuts by permission, collapsible sidebar groups and favourites (kept in the browser).
- Checked: API unit tests (including the cache), analytics, serverless and notification integration tests on a throwaway database, web and localization checks, headless run of the production build. The full integration and browser suites were not rerun.

## 2026-12-04: Monthly trend chart (executive dashboard)

- Redrawn: show/hide legend, month names (Latin digits in Arabic), compact axis, tooltip with exact figures, in-progress month faded, redraws on theme change. Web only; same data, no API change. Other charts unchanged.
- Checked: web typecheck, lint and unit tests, localization tests, headless render (English light, Arabic dark, 390 px) with no page errors or horizontal overflow. Browser suites not rerun.

## 2026-12-02: Demo mode (Quick Demo Access on the sign-in page)

- Passwordless, **view-only** sign-in as existing users listed in `DEMO_USER_EMAILS`; off unless `ENABLE_DEMO_MODE=true` on both API and web. Details, variables and API: [docs/DEMO_MODE.md](docs/DEMO_MODE.md).
- Same guard, permission checks and session cookie as ordinary sign-in; short-lived demo tokens with their own secret. No migration.
- `GET /me` adds `demo`, and role names on each assignment.
- 2026-12-03: a **Switch user** dropdown in the sign-in box offers the same accounts as the cards (web only; no API change). Checked: web typecheck, lint, 46 unit tests, and a headless cashier sign-in through the dropdown in English and Arabic (desktop width). The browser suites were not rerun.
- Evidence: demo integration tests (21), all API integration tests on a separate test database, existing browser suite 55/55 with Keycloak and 55/55 with built-in sign-in (demo off), demo browser check 17/17 (seven roles, mobile English and Arabic).
- Not covered: a customer role (the ERP has no customer sign-in); departments (no such field).
- Assumption: demo sessions are view-only with no opt-out, which also blocks new exports and marking notifications read.
- Open: on Windows, `localhost` can exceed the 1.5 s health-check limit on first connection (two integration tests need `127.0.0.1`); one notification test in `additions.int.test.ts` picks a record without ordering and can fail by chance; the general rate limit counts any `Authorization` header as a signed-in caller, so public sign-in routes can avoid the per-address limit.

## 2026-12-01: Customer app local sign-in and user switching

- Added customer-app authorization-code OIDC sign-in with PKCE/S256 against the local Keycloak realm; launch now attempts silent SSO for any provisioned Keycloak user and falls back to explicit sign-in when no SSO session exists.
- Native refresh and ID tokens are stored in SecureStore; browser-preview tokens are memory-only.
- “Switch user” clears the local session and ends the Keycloak session before another user signs in.
- `pnpm auth:up` ensures a development-only public client. No customer accounts are created automatically.
- Production customer registration/OTP remains unconfigured (D-09); the owner’s postponement of the customer app is unchanged.
- Evidence: customer app tests (7), localization tests (19), typecheck, lint, Android/iOS Expo export, and local OIDC client setup.

## 2026-12-01: Cloud phase 3: built-in sign-in (replaces Keycloak on Vercel)

- **Why:** Vercel cannot run Keycloak (owner decision 2026-12-01: move to Vercel + Neon, sign-in built into the app). The shop-PC set-up keeps Keycloak (`AUTH_MODE=oidc`, the default); nothing changes there.
- **Sign-in steps** (`AUTH_MODE=builtin`, page `/<locale>/sign-in`, English/Arabic):
  - username and password;
  - at first sign-in (and after a reset) the person chooses their own password: at least 12 characters, not the username or e-mail, not one of the last 3;
  - authenticator app enrolment with a QR code or a typed key, then the 6-digit code on every sign-in.
- **Protection:**
  - passwords stored as scrypt hashes; authenticator keys encrypted (AES-256-GCM); refresh tokens stored only as hashes;
  - 5 wrong passwords or codes lock the account for 15 minutes; answers never reveal whether a username exists;
  - a code cannot be used twice;
  - sessions last at most 12 hours; access tokens 10 minutes; refresh tokens rotate, and an old one used again after 10 seconds ends every session of that person.
- **First owner:** `POST /api/v1/auth/setup` with the server's `AUTH_SETUP_TOKEN`; works only while no platform administrator exists. Remove the token afterwards.
- **Staff:** adding staff, password reset (ends their sessions) and deactivation work unchanged from the users pages.
- **Migration** `20261206090000_builtin_sign_in`: two new tables (`iam.credential`, `iam.auth_session`) with checks. Nothing existing is changed.
- **New settings:** API `AUTH_MODE`, `AUTH_SECRET` (32+ random characters), `AUTH_SETUP_TOKEN`; web `AUTH_MODE`.
- **Tests:** integration 288/288 (6 new). Browser suite with `E2E_AUTH=builtin`: 54/55 on the first full run; the one failure was the test's own check (it expected the sign-in page on another site), corrected. Re-run: **55/55 in built-in mode and 55/55 in Keycloak mode** (oidc unchanged).

## 2026-11-30: Reporting and dashboards R3b1: alert settings, history and notifications

- **Alerts page** (`/alerts`, new sidebar item):
  - what is raised now for you;
  - the history: when each alert was raised and cleared, by branch, with a link to the report behind it;
  - for the owner, the settings and a **Check now** button.
- **Settings** (new permission "Manage alert settings", added to the company administrator role; whole-company access needed):
  - the overdue-days limit for customer invoices (1–365, default 60; this replaces the fixed 60-day assumption from R3a);
  - an on/off switch per alert group;
  - changes are versioned and audited.
- **Background check:** every 15 minutes, using the same rules as the dashboard card.
  - A new alert opens one history entry: per branch for stock, company-wide for the financial alerts and the company target, and per branch for branch targets.
  - It also sends one bell notification, without amounts, to everyone whose permissions and branches cover it.
  - When the alert is gone, the entry is marked cleared.
  - One check per company at a time; the database allows one open entry per alert and branch.
- **Migration** `20261203090000_alert_history`: two new tables with checks, a partial unique index, one new notification kind and the new permission. Nothing existing is changed or dropped.
- **Settings:** `ALERT_SWEEP` (on/off) and `ALERT_SWEEP_MINUTES` (default 15), both with safe defaults; nothing to set on the shop PC.
- **E-mail:** scheduled report e-mails remain separate (R3c) and need the shop's mail settings.
- **Known intermittent test issue (open):** React hydration error #418 appeared twice in browser runs (Arabic bays page, English parts page with a search), both on incrementally rebuilt web builds. It has not appeared in 4 consecutive runs on a clean build (`.next` removed first). No visible effect was seen. `E2E_DIAG_DIR=<dir>` makes the browser test save the server HTML, the hydrated DOM and the error if it happens again, so the differing text can be found; until then the cause is not known.

## 2026-11-30: UI/UX transformation, design v3b: filters, dashboard trends, settings area

- **Filter toolbars everywhere:** parts, appointments, bays, search, customers and vehicles use the same compact toolbar as the reports.
- **Dashboard key figures:** revenue, gross profit, operating expenses and net profit show a small trend line and the change against the previous month, whenever the chosen range has two months or more (the default 12-month view). The change is calculated exactly in cents (no floating point). For operating expenses a fall shows as good. The definition is in docs/KPI_DICTIONARY.md.
- **Settings area:** company profile, tax set-up, posting accounts and labour rates now share a tab strip, filtered by the same permissions as the sidebar.
- **Tests (also in this round):** the mobile home-screen tests pay their one-time first-render cost in a labelled warm-up step. Under load the first test fell from 7–9 s (failing) to under 0.15 s.
- Evidence:
  - unit tests for exact change and subtraction, the trend line and the card;
  - full gate 48/48;
  - browser end-to-end 54/54 on a fresh database.

## 2026-11-30: UI/UX transformation, design v3: a more professional look

- **Sidebar:** dark ink in both themes. The AUTO360 mark sits at the top with the company name. Group labels are uppercase and tracked, and the active page has an accent bar and highlight. The focus ring uses the light accent so it stays visible on the dark background.
- **Header:** 64 px, aligned with the sidebar brand.
  - Search, quick jump, language and notifications are borderless icon buttons. A divider separates them from the profile button, which shows the person's name on wide screens.
  - The company switcher shows only for people in more than one company; for a one-shop install, "New company" moves into the profile menu (platform administrators).
- **Filters:** compact toolbar panels instead of full cards. Period presets are a segmented control (dashboard, ledger and trial balance, every report). Apply is a secondary button, so the page's main action stands out.
- **Components:**
  - page titles 26 px; cards 12 px radius with 24 px padding;
  - uppercase, tracked table headers, with cell edges aligned to the card padding;
  - key-figure cards with 28 px figures and a ringed icon;
  - refined button shadows.
- **Unchanged:** no behaviour, permission or business rule changed; accessible names are unchanged, so tests and screen readers see the same controls.
- Evidence:
  - token contrast tests extend to the new sidebar pairs (accent on active, text and muted on hover), all ≥ 4.5:1;
  - full gate 48/48;
  - browser end-to-end 54/54 on a fresh database, including the Arabic phone scan (no horizontal scroll) and the axe scan on key pages.

## 2026-12-02: Reporting and dashboards R3a: reorder points, low stock, sales targets, alerts

- **Reorder points** (part page, per branch): a reorder point and the usual order quantity. Setting one needs `inventory.manage` at that branch. Changes are versioned and audited.
- **Low stock** (`/reports/low-stock`): parts out of stock or at/below their point. Available = on hand − reserved for jobs. Shows the suggested order and its value at the branch's average cost.
- **Sales targets** (`/reports/targets`): monthly targets set by the owner, for the whole company or one branch. Shows target against actual sales (the sales report's figure) by month, achievement %, and this month's pace (expected by now vs actual). New permission `reports.targets.manage`, added to the company administrator role by the migration. A company target needs whole-company access. Branch-limited people see and set their own branch's targets.
- **Alerts** (dashboard card, `GET /alerts`): out/low stock, receivables over 60 days, overdue payables, receivables/payables not matching their control account, negative gross margin this month, sales behind target pace. Computed live from the same reports. Each person sees only alerts their permissions explain; each links to the report behind it.
- **Migration** `20261202120000_reorder_levels_targets`: two new tables with checks:
  - minimum ≥ 0 and order quantity > 0;
  - target > 0 and on the 1st of the month;
  - one target per company, branch and month.
  It also adds the permission to the admin role. Nothing existing is changed or dropped.
- **Assumptions (owner can change):**
  - receivables alert after **60 days** from the invoice date (customer invoices have no due date);
  - target pace assumes sales spread **evenly** over the month;
  - targets are sales **excluding tax**.
- Not yet (R3b): alert history and notifications to the bell, per-company thresholds, saved filters/favourites, personal dashboards, scheduled e-mails (needs mail settings).
- Evidence:
  - unit tests for stock position and pace rules;
  - integration (analytics.int 11 tests, 6 new), against hand-worked figures:
    - PAD out (2 on hand − 2 reserved) suggests 4 = 200.00;
    - OIL low at 17 suggests 24 = 96.00;
    - target 360 vs 180.00 actual = 50.0 %; branch target 200 = 90.0 %;
    - versions, branch scope and permissions are enforced;
    - alerts differ per person;
  - full gate 48/48; migration diff clean; integration 270/270 on a fresh database;
  - browser end-to-end 54/54, including reorder point → low-stock list → dashboard alert, and target → behind pace → alert;
  - new pages pass the Arabic phone and accessibility scans.

## 2026-12-02: Reporting and dashboards R2b2: Excel and CSV for the new reports

- **Export from the report itself**: P&L, balance sheet, receivables aging, payables aging, cash flow, tax summary, sales and stock movement now have Excel/CSV export next to Print/PDF in the header. The file uses exactly the filters on screen (period or as-of date, branch, comparison).
- **File = screen**: each file is built by the same reporting service as the page. It goes through the existing background export queue, so these still apply: permission checked on request, on generation and on download; branch scope; 3 in progress per person; expiry; audit trail. The meta block carries the reconciliation results ("matches the ledger: yes/no"), so a file never hides a mismatch.
- **Permissions**: stock movement needs `inventory.read`; the others need `reports.financial.read`, the same as their pages.
- **Migration** `20261202090000_report_exports`: widens the `export_job.kind` check to the new kinds. Only adds allowed values; existing rows unchanged, nothing dropped.
- Not exported yet: workshop operations and customers (screen only). The export centre's own form still offers the three ledger kinds; the new kinds are requested from their report pages and listed there with the rest.
- Evidence:
  - exports.int 18 tests (4 new):
    - every new kind produces a file;
    - the P&L CSV account and net profit equal the API report (250.25);
    - balance sheet Excel cash 1 250.25 / capital 1 000 / total equal the report;
    - a `from` on an as-of export is refused;
    - each kind needs its screen's permission;
  - full gate 48/48 (uncached); migration diff clean; integration 264/264 on a fresh database;
  - browser end-to-end 53/53, including Excel from the P&L page with the net profit equal to the screen.

## 2026-12-01: Reporting and dashboards R2b1: cash flow and tax summary

- **Cash flow** (`/reports/cash-flow`): cash and bank from opening to closing balance. Money in and out per journal source: customer payments, supplier payments, manual journals, reversals, other. Moves between cash and bank are counted as internal and kept out of money in/out. Checked: opening + in − out = closing. If no account is classed cash/bank, the page asks for that instead of showing zeros.
- **Tax summary** (`/reports/tax`): tax on sales (invoices less credit notes) and on purchases (supplier bills less cancellations) by tax code, with net payable or refundable. Each side is checked against its ledger tax accounts. Labelled as a working summary, not a filed return.
- Both are in the catalog (Finance). Formulas are in docs/KPI_DICTIONARY.md.
- Evidence:
  - integration (statements.int now 7), against hand-worked figures:
    - year-to-date cash 1 640 in, 320 out, closing 1 320 (manual 1 290 / 7 journals, customers 100, suppliers −70), with 1 internal cash-to-bank move;
    - October opening 1 150 → closing 1 290;
    - tax: invoice 300 without tax; bills 250 without tax and 100 + 5.00 VAT; net −5.00; input ledger 5.00 matches;
  - full gate 48/48 (uncached); integration 260/260 on a fresh database; browser end-to-end 52/52, including both pages and their accessibility scan.

## 2026-12-01: Reporting and dashboards R2a: sales, operations, customers, stock movement

- **Sales** (`/reports/sales`, `reports.financial.read`):
  - invoices less credit notes, excluding tax, by posting date;
  - labour and parts revenue taken from those documents' own postings;
  - parts share, average invoice, discounts, tax;
  - by branch and by month (chart), best-selling parts and top services;
  - "other revenue" shows anything in the revenue accounts that is not from invoices (0 = matches the ledger).
- **Workshop operations** (`/reports/operations`, `workshop.job.read`): jobs opened, cancelled and delivered; average and median hours to deliver; first-time right (no rework); open and overdue jobs now by status; by branch.
- **Customers** (`/reports/customers`, `reports.financial.read`): total, new, active (invoiced in the period) and returning customers; top customers by sales with last invoice date.
- **Stock movement** (`/reports/stock-movement`, `inventory.read`): per part, opening, received, issued and closing quantities and values; turnover; fast / slow / dead class. The closing value is reconciled to the inventory account.
- All four reports are in the catalog (new group "Sales and customers"), with KPI cards, tables, print and definitions under each. Formulas are in docs/KPI_DICTIONARY.md; the coverage matrix and tracker are updated.
- Evidence:
  - unit (analytics, 2): percentages and the fast/slow/dead rule;
  - integration (analytics.int, 5), against hand-worked figures: a job with 1.5 h labour and 3 parts (180.00, parts at cost 12.00); a second job invoiced and cancelled by credit note (sales stay 180.00); a part in stock never used (dead); turnover 0.14 and 0.35; permissions;
  - full gate 48/48 (uncached); integration 258/258 on a fresh database; browser end-to-end 52/52, including the four pages and the accessibility scan of sales and stock movement.

## 2026-12-01: Reporting and dashboards R1: statements, aging, reports catalog

### Changes

- **Plan:** docs/REPORTING_PLAN.md: architecture, a coverage matrix from the data the system actually records, the report catalog and a tracker. HR, satisfaction, budgets, targets and reorder levels are marked "not applicable yet": not recorded, so not invented.
- **Profit and loss** (`/reports/profit-and-loss`): revenue, cost of sales and operating expenses by account, gross and net profit, gross margin. Compared with the previous period of equal length (or none). Branch filter; each account drills into the general ledger; print/PDF.
- **Balance sheet** (`/reports/balance-sheet`): assets, liabilities and equity at any date. With no year-end close yet, the profit to date is shown as its own line. A balance check (assets = liabilities + equity) is shown.
- **Receivables aging** (`/reports/receivables`): open customer invoices at a cut-off, net of payments and credit notes posted by then. Aged 0–30 / 31–60 / 61–90 / over 90 days from the invoice date, by customer and by document, and reconciled to the receivable account.
- **Payables aging** (`/reports/payables`): open supplier bills at a cut-off, by days past due. Reconciled to supplier payables.
- **Reports catalog** (`/reports`, new menu item): every existing report grouped by Finance, Inventory, Purchasing and Workshop, with a one-line explanation. Only reports the person may open are listed.
- **API:** `GET /reports/profit-and-loss|balance-sheet|receivables-aging|payables-aging`. Each requires `reports.financial.read`, applies branch scope on the server (another branch → 403) and reads one repeatable-read snapshot.
- **Formulas:** comparison period, change % (null on a zero base), aging buckets and reconciliation rules in docs/KPI_DICTIONARY.md. Pure functions in `reporting/aging.ts`.
- **Browser test:** page errors now record the page they happened on.
- **Accountant note:** cost of sales appears as its own section only for expense accounts classed "COGS" in the chart of accounts (for example "Cost of parts sold"). Otherwise the cost is counted under operating expenses.

### Evidence (2026-12-01, Linux Docker)

- Unit (aging, 5): day counts across months and years, bucket boundaries, previous period, change % sign and zero base.
- Integration (statements.int, 5), against figures worked out by hand:
  - October P&L 340 / 120 / 80 → gross 220, net 140, margin 64.7 %; previous period 200 / 50; changes 70.0 %, 10.0 %, −6.7 %;
  - a DOH-only reader sees 300 / net 100; another branch → 403; no permission → 403; reversed dates → 400;
  - balance sheet 31 Oct: assets 1 290 = equity 1 000 + profit 290, balanced; 30 Sep: 1 150 / 150;
  - receivables: invoice 300 − 100 paid = 200 in 0–30, equal to the receivable account; the day before, nothing posted;
  - payables: bill dated 40 days ago, 250 − 70 = 180 in 31–60, equal to payables.
- Full gate 48/48 (uncached). Integration 253/253 on a fresh database. Browser end-to-end 52/52 twice, including the new reports check, the Arabic phone pages and the accessibility scan of the new pages.
- An intermittent React hydration warning appeared once in one run and did not recur in the next two. The test now records the page, so it can be traced if it returns.

## 2026-12-01: UI/UX transformation, slice 3a: quick jump, accessibility scan, form feedback

- **Quick jump (Ctrl/⌘ + K, or the header button):** filter the pages a person may open, in English or Arabic, then open one with Enter. A combobox and listbox for screen readers.
- **Automated accessibility scan:** axe-core 4.10 (WCAG 2.0/2.1/2.2 A and AA) on ten key pages in both languages, in the browser test. It fails on any serious or critical violation; none were found.
- **Journal form:** a server error clears once the entry is edited.
- **Back links** on the new journal, job card and appointment pages.
- **Test reliability:** the bell count is read after its request settles.
- New dev dependency: `@axe-core/playwright` 4.10.2 (tests only).
- Unit test: `normalizeSearch` (2).
- Evidence: full gate 48/48 (uncached); browser end-to-end 51/51, including the two new checks.

## 2026-12-01: UI/UX transformation, slice 2b: list and record-page rules across modules

- **Lists** (customers, parts, suppliers, roles, chart of accounts, branches, users, fiscal periods): the list first, the create form after it, and a primary "Add …" button in the header that jumps to the form.
- **Record pages** (customer, vehicle, part, supplier, supplier bill, transfer): the work in the main column; the record's details and its edit form in a side column from 1280 px (stacked below).
- Inline forms are spaced 12 px; document numbers no longer break at their hyphen on the bill page.
- No API, permission or business-rule change.
- Evidence: full gate 48/48 (uncached); browser end-to-end 49/49; supplier bill layout reviewed at 1280 px.

## 2026-12-01: UI/UX transformation, slice 2a: empty states, phone headers, job board

- Empty states with icons on 27 screens. Jumps to the add form on parts and suppliers, and "New job card" on the empty job list.
- Page titles no longer squeeze beside their actions on phones.
- The job board gives columns only to statuses with jobs; the others are a chip row.
- Evidence: typecheck and lint clean; browser end-to-end 49/49; screenshots reviewed (job board at 1280 px, Arabic trial balance at 390 px).

## 2026-12-01: UI/UX transformation, slice 1: identity, components, shell

### Changes

- **Audit and plan:** docs/UI_TRANSFORMATION.md (12 findings, identity decisions, per-screen tracker, next slices).
- **Identity v2:**
  - graphite neutrals with one petrol accent (`#0B6680`, dark `#5CC2DB`), plus an info tone, primary hover and soft tints, strong borders and raised surfaces;
  - every text/background pair ≥ 4.5:1 (token tests extended); a web test keeps `globals.css` identical to the token package.
- **Type and shape:** page titles 24 px, body 14 px, sentence-case table headers, Inter stylistic sets; controls 8 px and cards 10 px; hairline borders.
- **Components (`ui.tsx`):**
  - existing APIs kept, so every screen picks up the new design;
  - new pieces: `Tabs`, `DescriptionList`, `Grid`, `SplitLayout`, `Skeleton`, `buttonDanger`, `buttonSm`, `fieldLabel`; Notice `info`; EmptyState title, icon and action; PageHeader eyebrow and back link; Card description and anchors.
- **Shell:**
  - light sidebar with compact items and an accent active state; a 56 px translucent header; one style for the search, company, language, bell and profile controls;
  - the breadcrumb starts at the company and never truncates the current page;
  - a centred error card with retry.
- **Screens:**
  - 22 screens moved from local label styles to the shared `fieldLabel`, and all radii use the two tokens;
  - the job board has wider columns, a status colour cue and counts;
  - view switchers on jobs, notifications, supplier bills, special orders and transfers use the shared tabs;
  - the job card has an "On this page" section bar and an actions column that stays in view.
- **Not adopted:** a route-level loading skeleton. A form's redirect back to the same page stayed on "Saving…"; the browser test caught it and the skeleton was removed.
- **No behaviour change:** API contracts, permissions, business rules and calculations are untouched.

### Evidence (2026-12-01, Linux Docker)

- Token contrast tests (12 pairs per theme); token-mirror test (2).
- Full gate: format clean; build, typecheck, lint and unit tests 48/48; browser end-to-end 49/49 on the new design.

## 2026-12-01: Stock transfers between branches (T-78)

### Changes

- **Send stock** (`/transfers`, Inventory menu): a stock manager (`inventory.manage`) of the sending branch chooses the receiving branch and up to five parts with quantities, plus an optional note. Number ST-yyyy-nnnnnn.
- **Sending:**
  - each part leaves at the branch's weighted average into a stock in transit account (Dr stock in transit / Cr inventory, posted at the sending branch);
  - stock reserved for jobs cannot be sent (checked with the stock row locked);
  - the same form submitted twice records one transfer.
- **Confirm arrival:** a stock manager of the receiving branch confirms. Every part goes in at exactly the value sent (Dr inventory / Cr stock in transit, posted at the receiving branch), and waiting special orders there are reserved first (T-77).
- **Cancel transfer:** the sender cancels it with a reason while it is in transit; the stock goes back at the same value.
- **Transfer page:** parts, values and the movement numbers out, in or back. The list shows transfers in transit or all, for transfers either branch of which the person can see.
- **Posting account:** stock in transit (asset), chosen by the accountant.
- **Part page:** movement labels for issues, returns and transfers (issue and return labels were missing before), and outgoing quantities shown with a minus sign.
- **Migration `stock_transfers`:**
  - transfer and line tables, three movement kinds, and the movement's transfer;
  - checks: two different branches, status shapes, positive values, a line either arrives or goes back;
  - guards: a transfer moves forward only once, and lines change only to record their arrival or return;
  - at commit, every line matches the transfer's status;
  - the transit account.
- **Assumptions (recorded, change on request):**
  - a transfer is received in full; a shortage or damage is recorded afterwards as a counted adjustment with a reason;
  - stock in transit is posted against the sending branch when sent and the receiving branch when received, so its balance is zero only for the company as a whole, not per branch;
  - no approval step (D-11: none for now).
- **Not yet:** partial receipt, requests from one branch to another, transfer printouts.

### Evidence (2026-12-01, Linux Docker)

- Integration (transfers.int, 7):
  - nothing is sent without the transit account; refused for another branch's or a read-only person, the same branch twice, or a part listed twice; branch choices offered;
  - 10 litres of oil at an average of 8.50 plus a pad at 40.00 = 125.00 in transit; more than is free refused ("Only 30.000 litre …"); the same form twice records once; ledger: transit 125.00, DOH inventory 250.00;
  - stock reserved for a job cannot be sent;
  - only the receiving branch receives: WAK oil 10 at 85.00 and pad 1 at 40.00; the WAK job's waiting pad order is reserved; transit back to 0.00; a second receive or a cancel refused;
  - the sender cancels another transfer (another branch refused, empty reason refused): stock back to 20 at 170.00, transit 0.00;
  - each branch's stock value matches its ledger; the in-transit and all lists;
  - database refusals: a transfer moved back, a changed line, a deleted transfer; movements carry their transfer.
- Full gate: format clean; build, typecheck, lint and unit tests 48/48; migration drift none; browser end-to-end 49/49.
- Integration on a fresh database: 247 of 248 passed. The one failure is the time-of-day issue in `settings.int` described in T-76; it is unrelated to this change.
- Browser check (new): branch WAK added; transit account chosen; 2 litres of oil sent from DOH (In transit); arrival confirmed (Received); WAK shows 2.000 litre; stock value "Matches the ledger"; the transfers page in Arabic on a phone without horizontal scroll.

## 2026-12-01: Special orders (T-77)

### Owner's decisions (2026-12-01)

- No customer deposit for now; the part is paid with the job's invoice.
- Parts are ordered only after the customer authorised the work.
- When the delivery is received, it is reserved for the job automatically and the job's managers are notified.

### Changes

- **Order part** (Parts card on the job card): for a part the branch has too little of, after authorisation and before the quality check, by managers or stock managers. Optional supplier and the supplier's order reference. Refused when enough is available ("reserve it instead").
- **Arrival:** receiving stock of that part at the branch reserves waiting orders, oldest first, in the receipt's transaction. An order that does not fit in what arrived stops the round, so a large early order is not overtaken. The job's timeline shows "Ordered part arrived and reserved". The branch's job managers get a notification (not the person who received).
- **Reserve from stock** on an ordered line when stock is already there (for example released by another job).
- **Cancel order** with a reason. Cancelling the job cancels its orders ("Job cancelled").
- **Rules:**
  - the quality check waits while ordered parts have not arrived;
  - quotes price ordered parts like reserved ones;
  - the database refuses to reserve an arriving order beyond what is on hand, and order details never change.
- **Special orders list** (`/special-orders`, Inventory menu): waiting or all, oldest first, with job, plate, customer, supplier, order reference, date and days waiting. Permission `inventory.read`, branch scope.
- **Migration `special_orders`:**
  - order columns on the job part (ordered, supplier, reference, arrived, cancel reason) and statuses `ordered` and `cancelled`;
  - an order shape check;
  - the job part guard rewritten (only status, cost, movements, arrival and cancel reason may change, forward only);
  - the reservation check now also runs when an order becomes a reservation;
  - new timeline and notification kinds.
- **Not yet:** customer deposits, purchase orders sent to suppliers, special orders for parts not in the catalogue (add the part first), splitting a partly delivered order.

### Evidence (2026-12-01, Linux Docker)

- Integration (special-orders.int, 8):
  - not before authorisation; technicians refused; unknown supplier refused; supplier and reference shown;
  - the quote prices 2 × 90.00; the quality check refused ("have not arrived");
  - deliveries of 2 and 3 reserve the orders of 2 and 1 in order, while an order of 5 waits (on hand 5, reserved 3); timeline entries;
  - notifications to the branch's managers and the administrator, not the receiver;
  - ordering refused while enough is available; a later delivery reserves the 5; reserve from stock by hand after a release (technician refused; twice refused);
  - cancel with a reason (empty refused; twice refused); cancelling the job cancels its order, and a later delivery leaves it cancelled;
  - the list: open, all, another branch 404;
  - database refusals: changed order details, arrival without stock, cancel without reason, ordered → issued.
- Full gate: format clean; build, typecheck, lint and unit tests 48/48; migration drift none; browser end-to-end 48/48.
- Integration on a fresh database: 240 of 241 passed. The one failure is the time-of-day issue in `settings.int` described in T-76 (between 21:00 and 24:00 UTC); it is unrelated to this change.
- Browser check (new):
  - JC-2026-000002 inspected and authorised; 100 litres of oil ordered from Gulf Parts (ref PO-1), shown as Ordered and on the special orders list;
  - after a delivery of 100 litres, the line is Reserved with "arrived", the timeline says so, and the list is empty;
  - the special orders page in Arabic on a phone without horizontal scroll.

## 2026-12-01: Suppliers, supplier bills and supplier payments (T-76)

### Changes

- **Suppliers** (`/suppliers`): name (and Arabic), phone, email, tax number, payment terms in days, active. Added and edited by company-wide purchasing managers (`purchasing.manage`). The list shows what is owed to each supplier and how much is overdue.
- **Receipts name their supplier.** The "Receive stock" form has a supplier choice ("none" for opening stock). Older receipts have no supplier and can still be billed by any supplier, unticked by default.
- **Supplier bills** (entered on the supplier page):
  - tick the deliveries the supplier's invoice charges for and type the amount billed for each, before tax;
  - the supplier's invoice number and date (not in the future), and a tax code from the accountant's tax set-up (rate on the invoice date; tax 2 decimals half up on the billed amount);
  - a difference from the stock value needs a reason and posts to a purchase price difference account;
  - posting: Dr goods received not invoiced (stock value), Dr/Cr price difference, Dr recoverable input tax, Cr supplier payables; number PB-yyyy-nnnnnn; due date = invoice date + the supplier's terms.
- **Once only:** each delivery is on one live bill, and each supplier invoice number is entered once per supplier (database, also under concurrency); the same form submitted twice records one bill.
- **Supplier payments** (bill page): cash or bank transfer (reference required), never more than owed (database, bill row locked), Dr payables / Cr cash or bank, number PV-yyyy-nnnnnn. The person who entered a bill does not pay it; the owner (`workshop.pricing.manage`) may. Permission `purchasing.pay`.
- **Cancel** an unpaid bill with a reason: its journal is reversed and its deliveries can be billed again. Paid bills cannot be cancelled.
- **Supplier bills list** (`/supplier-bills`): open or all, by due date, overdue flagged. Two ledger checks with their time: open bills = payables account balance, and deliveries not yet billed = goods received account balance.
- **Posting accounts:** supplier payables, input tax (recoverable), purchase price differences.
- **Permissions:** `purchasing.read`, `purchasing.manage`, `purchasing.pay` (added to the company administrator role). Menu group "Purchasing" (Suppliers, Supplier bills). English and Arabic.
- **Migration `supplier_bills`:**
  - schema `purchasing`: supplier, supplier_bill, supplier_bill_line, supplier_payment; the receipt's supplier; three posting accounts;
  - checks (amounts add up, variance needs a reason, tax shape, cancel shape, terms 0–365, only receipts name a supplier), unique live receipt and invoice number;
  - triggers: posted bills change only to record a cancellation (unpaid only); lines are written with their bill, for receipts of the same branch and supplier at their stock value, and only "live → not live" on cancellation; at commit the lines add up to the bill; payments never exceed the balance; payments and suppliers are never deleted.
- **Assumptions (recorded, change on request):**
  - a price difference goes to an expense account, not into stock value (simple and auditable under weighted average; the accountant may prefer otherwise);
  - tax on a bill is computed from the rate, not typed from the paper invoice; a rounding difference on the supplier's paper cannot be entered yet;
  - one bill covers whole deliveries (no part of a delivery);
  - separation of duties: whoever entered a bill does not pay it, except the owner.
- **Not yet:** purchase orders, purchase returns, supplier credit notes, bills for services or expenses (not stock), partial deliveries on a bill, supplier statements, foreign currency.

### Evidence (2026-12-01, Linux Docker)

- Unit tests (purchasing-math, 5): totals and tax half up (143.35 × 5 % = 7.17), journals for higher and lower bills balance, missing accounts refused, payment lines, due dates.
- Integration (purchasing.int, 11):
  - suppliers: branch-limited managers refused, invalid email and terms refused, duplicate names refused, never deleted;
  - receipts record the supplier; unknown supplier refused;
  - unbilled deliveries per branch include older ones without a supplier; other branches 404;
  - no posting without payables; a difference needs a reason and an account; input tax needs its account;
  - checks: wrong permission, other branch, another supplier's delivery, a delivery twice, none, a future date;
  - bill 150.52: ledger 2200 Dr 141.00, 5100 Dr 2.35, 1450 Dr 7.17, 2100 Cr 150.52; due in 30 days; repeated form records once; the same delivery or invoice number refused; two bills for one delivery at once: one posts;
  - payments: the bill's author refused, no permission refused, transfer without reference refused, more than owed refused ("150.52 still owed"), repeated form records once, Dr 2100 / Cr 1100; paid bills cannot be cancelled; the owner pays a bill they entered;
  - cancel by reversal (2200 Cr 40.00 / 2100 Dr 40.00); the delivery billed again;
  - reconciliation: open bills 40.00 = payables 40.00; unbilled deliveries = goods received balance;
  - database refusals: changed bill, changed line, deleted payment, overpayment, a line for a billed delivery, a supplier on a non-receipt movement.
- Full gate: format clean; build, typecheck, lint and unit tests 48/48; migration drift none; smoke 11/11; browser end-to-end 47/47.
- Integration on a fresh database: 233 of 234 passed across 20 suites. The one failure is `settings.int` "rates in effect never change". It happens only between 21:00 and 24:00 UTC: the database's dated-rate rule (T-68) uses the UTC date, while the shop's date in Qatar is already the next day. It is unrelated to this change; the application's own check still refuses (409). Suggested as a separate fix. `additions.int` failed once on a reused database (a notification read without ordering) and passed on a fresh one.
- Browser check (new): payables and price difference accounts; supplier Gulf Parts with 30 days; a delivery of 5 litres at 10.00 from Gulf Parts (older deliveries without supplier shown unticked); bill GP-100 at 52.00 refused without a reason, then posted with "Price rise"; paid in cash; the bills list shows Paid and "Matches the ledger"; the supplier pages in Arabic on a phone without horizontal scroll.

## 2026-11-30: Parts on jobs, quotes and invoices (D-06 steps 2–3, T-75)

### Changes

- **Selling price per part,** set by the owner (`workshop.pricing.manage`) on the part page. The part page also shows the quantity reserved per branch.
- **Parts card on the job card:**
  - Reserve part: only parts available at the branch (on hand minus reservations, checked by the database with the stock row locked), before the quality check.
  - Issue to job: only after the customer authorised the work. Stock goes out at weighted average and posts Dr cost of parts sold / Cr inventory.
  - Return to stock: back in at exactly the issue cost (reverse posting).
  - Release a reservation.
  - Each step is on the timeline and in the audit trail; repeated forms record once.
- **Rules:** the quality check waits while parts are only reserved; a job with issued parts cannot be cancelled until they are returned; cancelling releases reservations.
- **Quotes:** reserved and issued parts are priced at quantity × selling price, next to labour; a missing price is named ("Set the selling price of …").
- **Invoices:** revenue is split between labour and parts revenue in proportion to the line amounts, so a discount is shared (T-75, KPI_DICTIONARY).
- **Posting accounts:** cost of parts sold, parts revenue.
- **Clean-up:** the stock movement core is shared by receipts, adjustments, issues and returns (`inventory/movement.ts`); quote and invoice lines carry a kind (labour or part) and quantities with 3 decimals.
- **Text update:** the job board and authorisation help no longer say that prices wait for the tax decision.
- **Migration `job_parts`:**
  - the job part table; the selling price; quote and invoice line kinds; issue and return movement kinds; the two posting accounts;
  - checks (line shape, statuses, issue and return shape), a reservation trigger (availability), a job part guard (immutable, forward-only status), and the new timeline kinds.
- **Not yet:** special orders for parts not in stock, transfers between branches, supplier bills (clearing "goods received, not yet invoiced"), refunds.

### Evidence (2026-11-30, Linux Docker)

- Unit tests: invoice revenue split 1 new (labour 300 + parts 100, 10 % discount, 5 % tax: 270 / 90 / 18; parts-only; missing account refused).
- Integration (job-parts.int, 6):
  - reserve within availability ("Only 6.000 litre of OIL available"); technicians refused; the stock manager reserves; release; reserved shown on the part;
  - quote refused until priced; the owner sets the price (manager refused); a quote line of 4 × 12.50 = 50.00 for a total of 150.00;
  - issue refused before authorisation; technicians refused; the stock manager issues: cost 32.00, ledger 5000 = 32.00 and 1400 = 48.00;
  - issue and return of another litre leaves the ledger unchanged; a second return refused; QC refused while reserved; cancel refused while issued;
  - invoice 150.00 posting receivable 150 / labour 100 / parts 50; stock value 48.00 = ledger; timeline entries;
  - cancelling releases reservations; database refusals for a changed job part and over-reservation.
- Full gate: format clean; build, typecheck, lint and unit tests 48/48; migration drift none; smoke 11/11; integration 223/223 across 19 suites on a fresh database; browser end-to-end 46/46.
- The browser parts check now also covers:
  - the owner's price of 12.50 per litre and the two new posting accounts;
  - reserving 4 litres on JC-2026-000002 (shown as Reserved);
  - the quote's part line at 50.00.

## 2026-11-30: Parts catalogue and stock at weighted average (D-06 step 1 of 3, T-74)

### Changes

- **Inventory** (new menu group):
  - **Parts:** a catalogue with search; on hand, average cost and value in your branches; add a part (SKU, name, Arabic name, brand, unit).
  - **Part page:** stock per branch, "Receive stock" (quantity, unit cost, delivery note number), "Adjust after a count" (less or more than recorded, with a reason; found stock needs a unit cost), and the movement history with journal numbers.
  - **Stock value:** value by part, the total, and the inventory account balance in the ledger, with "Matches the ledger" or "Does not match".
- **Accounting:** every receipt and adjustment is a numbered movement (SM-yyyy-nnnnnn) posted in the same transaction:
  - receipt: Dr inventory / Cr goods received, not yet invoiced;
  - counted less: Dr stock adjustments / Cr inventory;
  - counted more: Dr inventory / Cr stock adjustments.
  - The accountant chooses the three new posting accounts; nothing moves until the inventory account is set.
- **Weighted average (D-06):** see T-74 and KPI_DICTIONARY "Stock value".
- **Safety:**
  - stock never goes negative (API check with the stock row locked, and database checks);
  - balances change only together with a movement written in the same transaction (database trigger);
  - stock rows start empty; movements never change; SKU and unit never change;
  - a repeated form records once (idempotency key).
- **Permissions:** `inventory.read`, `inventory.manage`, `inventory.adjust` (company administrators receive them).
- **Migration `parts_stock`:** the `inventory` schema (part, stock and movement tables), the journal source "stock", and the three posting accounts.
- **Not yet:** parts on quotes, reserving and issuing parts to jobs with the cost posted (step 2); parts on invoices (step 3); transfers, supplier bills, low-stock alerts, bins.

### Evidence (2026-11-30, Linux Docker)

- Unit tests: stock arithmetic 3 (receipts move the average; out at average half up, last units take the rest, never negative; litres); validation 91.
- Integration (inventory.int, 7):
  - catalogue by company-wide managers; unique SKU; immutable SKU (database);
  - nothing moves before the inventory account is set;
  - permissions and branch scope; delivery note required; a repeated form records once;
  - 20 @ 8.20 + 10 @ 9.10 = 30 @ 8.5000 = 255.00, posted 1400 Dr 91.00 / 2200 Cr 91.00;
  - adjustments need a reason; found stock needs a cost; 31 out refused ("Only 30.000 on hand"); 1.5 out = 12.75 posted 5900 Dr / 1400 Cr; 0.5 in;
  - two people taking the last unit at once: one succeeds, stock stays at 0;
  - valuation 246.50 = ledger 246.50, reconciled; branch scope;
  - database refusals: balance change without a movement, movement change, stock delete, non-empty new stock row.
- Full gate: format clean; build, typecheck, lint and unit tests 48/48; migration drift none; smoke 11/11; integration 217/217 across 18 suites on a fresh database; browser end-to-end 46/46.
- The new end-to-end check:
  - the accountant's stock accounts; part OIL-5W30 (litre);
  - receipts of 20 @ 8.20 and 10 @ 9.10 giving an average of 8.5000 and 255.00;
  - 1.5 litres out "Spilled during top-up", leaving 28.500; 100 out refused;
  - the stock value page shows 242.25 and "Matches the ledger"; the parts and stock pages on an Arabic phone.

## 2026-11-29: Owner decisions D-06, D-09, D-11 and the owner's own quality check (T-73)

### Decisions (owner, 2026-11-29)

- **D-06 costing:** weighted average. This unlocks parts and stock, the next increment; please confirm with your accountant.
- **One-person QC:** only the owner may check their own work, with a reason (T-73).
- **D-09 messaging:** not yet.
- **D-11 approvals:** none for now; reasons and the audit trail stay.

### Changes

- **QC rule:** an owner (`workshop.pricing.manage`) who worked on a job is offered the quality check, with the help text "You worked on this job… give the reason". Without a reason the server refuses. The check is marked "own work" in the timeline and audited as `qc_pass_own_work` or `qc_fail_own_work` with the reason. Everyone else who worked on the job is still refused.
- **API:** job timeline events now include `selfCheck`.
- **Test change:** the browser test's QC assertion now expects the owner to be offered the check with the own-work help, instead of not being offered it.

### Evidence (2026-11-29, Linux Docker)

- Lifecycle unit tests 7.
- Integration (qc-own-work.int, 2): a foreman who did the work gets 403; the owner without a reason gets 422; with a reason the job becomes ready, the timeline shows `selfCheck`, and the audit records the reason.
- Full gate: format clean; build, typecheck, lint and unit tests 48/48; migration drift none; smoke 11/11; integration 210/210 across 17 suites on a fresh database; browser end-to-end 45/45.
- During the gate, one web unit test run failed once and passed in the next four runs, probably a stale compile cache after a type change. Not seen again.

## 2026-11-29: Invoices, payments and handover (T-72; D-05 step 3 of 3)

### Decisions (owner, 2026-11-29)

- **Payment methods:** cash, card, bank transfer, and on account (pay later).
- **Handover:** a car leaves only when its invoice is paid, unless the owner allows it with a reason.
- **Invoicing:** invoices are made from the approved quote.
- **Corrections:** by credit note.

### Changes

- **Posting accounts** (Organization → Posting accounts, for the accountant): labour revenue, customer receivable, cash, card clearing and bank. Account types are checked, and nothing posts until they are set.
- **Invoice** ("Invoice and payment" on the job card, for a cashier with the new `billing.invoice.manage`):
  - made from the latest approved quote once the job passed the quality check (one live invoice per job);
  - numbered INV-yyyy-nnnnnn and posted in the same transaction (Dr receivable = total; Cr revenue = total − tax; Cr the tax code's payable account = tax), in an open fiscal period;
  - recorded in the timeline and audit trail.
- **Payments:**
  - cash, card (slip reference) or bank transfer (reference), numbered RC-yyyy-nnnnnn and posted (Dr cash, card clearing or bank; Cr receivable);
  - never more than owed (API, and a database trigger with the invoice locked);
  - a repeated submit of the same form records once (idempotency key);
  - "on account" leaves the balance open.
- **Credit note:** CN-yyyy-nnnnnn cancels an unpaid invoice in full by reversing its journal; the quote can then be invoiced again. Paid invoices cannot be credited yet (refunds are not supported).
- **Handover:** "Deliver" is refused while money is owed ("INV-… still has 403.75 QAR to pay"), unless the owner released the car with a reason. A database trigger enforces the same rule.
- **Printed invoice or credit note** with the letterhead and tax number, lines, discount, tax, total, payments and balance.
- **Migration `invoices_payments`:**
  - invoice, invoice line, payment and posting settings tables; journal sources "invoice" and "payment"; the unpaid-release fields on the job;
  - checks for amounts, the credit-note shape, payment references and one live invoice per job;
  - triggers making invoices immutable (except being credited), lines and payments immutable, credit notes valid, payments within the balance, and delivery only when paid or released;
  - the new permission for company administrators.
- **Test changes:**
  - The browser test now closes December (not November) in its period check, so documents dated today post into an open period.
  - The workshop integration test now has the owner release the car before delivery, since that job has no invoice.

### Evidence (2026-11-29, Linux Docker)

- Unit tests: billing journals 3 (invoice with and without tax, balanced; refused tax without an account; payment; credit-note reversal; balance); validation 89.
- Integration (billing.int, 8):
  - posting accounts: required, typed, accountant only;
  - an invoice of 315.00 posting 1200 Dr 315.00, 4000 Cr 300.00, 2100 Cr 15.00, with only one live invoice;
  - delivery refused while owed (API and database);
  - card without a reference refused; overpayment refused; a repeated form records once; 100 cash + 215 bank = paid; receivable credited 315; delivery then allowed;
  - paid invoice cannot be credited; two simultaneous full payments: one recorded;
  - credit note CN-…-000001 as a reversal journal, then re-invoicing;
  - owner-only release with a reason, after which the car leaves with 315.00 on account;
  - immutability (API and database); branch scope.
- Browser end-to-end 45/45. The new check:
  - Sara (not on the job) passes the quality check;
  - the accountant adds accounts and sets the posting accounts;
  - INV-2026-000001 for 403.75 QAR from Q-2026-000001; delivery is refused with the amount owed;
  - a card payment without a reference is refused, then 100.00 by card and 303.75 cash: "Paid — the car may leave";
  - the printed invoice shows balance 0.00 (PDF checked by eye); the car is delivered; the handover sheet shows "Passed · Sara Cashier".
- Full gate: format clean; build, typecheck, lint and unit tests 48/48; migration drift none; smoke 11/11; integration 208/208 across 16 suites on a fresh database; browser end-to-end 45/45.

### Open

- Refunds and partial credit notes, customer statements and receivable ageing, the cash drawer and day closing, and card terminal integration.

## 2026-11-29: Priced quotes on job cards (WMS-005, WEB-017/018; D-05 step 2 of 3)

### Changes

- **Quote card on the job card (T-71):**
  - "Create quote" makes a draft from the job's tasks. Each line is hours × the branch labour rate. Managers can set a price per line or a discount %, each with a reason.
  - Tax comes from the accountant's default tax at its rate on the quote date, added or included according to the price basis.
  - Totals are calculated in the API with decimal arithmetic and checked by the database.
- **Discounts above the managers' limit** need the owner's approval (`workshop.pricing.manage`), never by the person who set the discount (API and database). The quote cannot be issued until then.
- **Issue:**
  - re-prices with today's settings, numbers the quote (Q-2026-000001) and freezes it, so totals, rates and tax can no longer change (database);
  - an older undecided quote becomes "Replaced";
  - the timeline records "Quote issued" with the number and total.
- **Customer decision:** approved (who and how) or declined (reason), recorded by a manager and added to the timeline. New revisions start from the previous price changes and discount; the discount needs approval again if it is above the limit.
- **Printed quotation** (A4, the page's language): letterhead, customer and vehicle, lines, discount, tax and total, the approval if given, and signature lines. No legal wording.
- **Shared letterhead component** for job sheets and quotes, which now also prints the tax registration number when set.
- **Migration `quotes`:** quote and quote line tables. Checks cover consistent totals, line amounts, reasons, a complete issued or approved quote, and no self-approved discount. There is one draft and one open quote per job; issued quotes cannot change except for the decision, and nothing issued is deleted.
- **Not included:** parts lines (D-06), and linking a quote to job authorisation. Invoices in step 3 will use the latest approved quote.

### Evidence (2026-11-29, Linux Docker)

- Unit tests: quote arithmetic 3 (overrides, discount then tax half up, tax added or included, no tax); validation 88.
- Integration (quotes.int, 6):
  - no labour rate refused; technicians cannot quote; a draft at 300.00 + 5 % = 315.00 with the test tax; one draft per job;
  - reasons required; 275.00 − 13.75 + 13.06 = 274.31; stale versions refused;
  - a 15 % discount blocked until approved; the advisor cannot approve; the owner cannot approve their own 20 %; the owner approves the advisor's 15 %; database refusal of self-approval;
  - issue numbers Q-yyyy-000001 and freezes the quote (database refuses changes and deletes); the timeline entry;
  - revision 2 replaces revision 1; the customer's approval; no second decision;
  - discard; branch scope; no quotes on a cancelled job.
- Full gate: format clean; build, typecheck, lint and unit tests 48/48; migration drift none; smoke 11/11; integration 200/200 across 15 suites on a fresh database; browser end-to-end 44/44.
- The new end-to-end check runs on job JC-2026-000001:
  - 3 h × 150 = 450.00;
  - the owner's own 15 % discount needs approval, and they are not offered to approve it, so issuing is refused;
  - 5 % with road test set to 50.00 = 403.75;
  - issue Q-2026-000001, print it (PDF checked by eye), and record the customer's approval in the timeline.

## 2026-11-28: D-05 decided; tax, pricing and letterhead settings (step 1 of 3)

### Decision (owner, 2026-11-28)

- **Tax (D-05 → T-68):** taxes are configurable by the accountant for the country. Nothing is built in, and until the accountant chooses a default tax, documents carry no tax.
- **Labour (T-69):** task hours × the branch's hourly rate, with an advisor override per task (with a reason) in the quotes step.
- **Discounts (T-69):** managers may give discounts up to a limit; above it the owner approves; nobody approves their own.
- **Letterhead (T-70):** CR number, address, phone and logo are optional; empty fields are not printed.
- **Plan:** (1) settings, this change; (2) priced quotes on job cards with customer approval and a printed quote; (3) invoices and payments, posted with accounts the accountant chooses.

### Changes

- **Tax set-up** (Organization → Tax set-up, for the accountant with `accounting.tax.manage`, company-wide):
  - tax codes, with their tax payable account (must be an active liability posting account);
  - rates by effective date: a new rate starts today or later, rates in effect are never changed (database), and only future rates can be removed;
  - the default tax on sales, or none;
  - whether typed prices include tax;
  - the tax registration number.
- **Labour rates and discounts** (Organization → Labour rates and discounts, for the owner with `workshop.pricing.manage`): an hourly labour rate per branch with dated history and the same history rules; the managers' discount limit, company-wide (default 0 %).
- **Company profile** (Organization → Company profile, `org.company.manage`): CR number, address in English and Arabic, phone, and the logo. Logos are re-encoded to PNG at most 600 × 300 with metadata removed; SVG and other formats are refused.
- **Printed job sheets:** they now show the letterhead (logo, address, phone, CR number).
- **New permissions** for company administrators (also existing ones, by migration): `org.company.manage`, `accounting.tax.manage`, `workshop.pricing.manage`.
- **Migration `tax_pricing_settings`:** tax codes, rates and settings, labour rates, pricing settings, the company logo, and the letterhead columns on the company. Checks cover the rate ranges, the tax account type, an immutable code, the dated-rate history, and a default tax that stays active.

### Evidence (2026-11-28, Linux Docker)

- Unit tests: dated-rate selection 1; validation 87 (percent, money, tax code, letterhead).
- Integration (settings.int, 5):
  - empty set-up; only a company-wide accountant manages it; liability account required; duplicate code refused;
  - past rates refused; 0 % today and 5 % from 2099, with the future rate removable but the current one not (API and database); updates refused;
  - default tax with a version check; the default cannot be deactivated (API and database);
  - labour rates per branch with branch scope; discount limit company-wide with validation;
  - letterhead save with a version check; logo re-encoded to 600 × 150 PNG without EXIF; SVG refused; logo removed.
- Full gate: format clean; build, typecheck, lint and unit tests 48/48; migration drift none; smoke 11/11; integration 194/194 across 14 suites on a fresh database; browser end-to-end 43/43.
- The new end-to-end check covers:
  - the letterhead with a logo;
  - tax code VAT-STD with 0 % from today made the default (the accountant's choice in the test, not a real rate);
  - DOH labour rate 150.00 QAR per hour and a 10 % discount limit;
  - the job sheet showing the logo, address and CR number;
  - the three pages on an Arabic phone.

### Open

- Step 2: quotes. Step 3: invoices, which need the accountant to choose the revenue and receivable accounts (D-04 posting matrix).

## 2026-11-28: Bay allocation (WEB-022)

### Changes

- **Bays (T-67):** a manager names the bays of each branch (code such as B1 or L1, plus a name). They can rename bays and take them out of use or back into use. There are no default bays; bays are never deleted.
- **Bay board** (Workshop → Bays):
  - each bay shows its car: job, plate, vehicle, technicians and status, with "Release bay";
  - open jobs waiting for a bay each have a "Put on bay" choice of free bays;
  - managers have the bay set-up section.
- **On the job card:** the current bay is shown, and the Bay panel lets you put the car on a bay, move it or release it. Each move is in the timeline ("Bay changed") and the audit trail.
- **Rules:**
  - One car per bay and one bay per car. The database enforces this, so two cars sent to the same bay at once produce one placement.
  - Only active bays of the job's own branch.
  - Managers and the job's technicians move cars.
  - A bay with a car on it cannot be taken out of use.
  - Delivering or cancelling a job frees its bay in the same transaction, and the database refuses a closed job that still holds a bay.
- **Appointment capacity** (the number of bays in the workshop hours) stays a separate setting, so an owner can keep bays free for walk-ins.
- **Migration `bays`:** the bay table, `job_card.bay_id`, a one-car-per-bay index, a closed-job check, guards for branch and active bays and for deactivation and deletion, and the new timeline kind.

### Evidence (2026-11-28, Linux Docker)

- Unit tests: lifecycle 6 (bay action by status and role); validation 83 (bay codes).
- Integration (bays.int, 7):
  - set-up by managers only, codes unique per branch, other branches 404;
  - placement by a manager and by the job's technician, refused for other technicians;
  - "taken by …" message, refusal of another branch's bay, two simultaneous placements giving one;
  - deactivation refused while occupied, inactive bays hidden from staff and refused for placement;
  - cancellation frees the bay;
  - database guarantees (unique bay, branch and active guard, closed job without bay, no delete, occupied bay cannot be deactivated).
- Full gate: format clean; build, typecheck, lint and unit tests 48/48; migration drift none; smoke 11/11; integration 189/189 across 13 suites on a fresh database (the existing workshop test now expects the new "placeBay" action); browser end-to-end 42/42.
- The new end-to-end check:
  - adds B1 and L1 from the empty board, puts JC-2026-000002 on B1, and gets the server's refusal to take B1 out of use;
  - opens the job from the board and moves it to L1, recorded in the timeline;
  - also runs the Arabic phone layout for the board.

## 2026-11-28: Job card printouts (check-in and handover sheets)

### Changes

- **Check-in sheet** ("Print check-in sheet" on every job card), for the customer to sign at the counter. It contains:
  - company and branch, job number and date;
  - customer and vehicle, with odometer and fuel;
  - the complaint, the full inspection checklist with notes, and photo thumbnails;
  - the customer's authorisation and promised time;
  - the agreed tasks with hours, with additional work marked;
  - signature lines for the customer and the workshop.
- **Handover sheet** ("Print handover sheet", once the job is ready or delivered). It shows the work done, the latest passed quality check and the inspector, recommended work the customer declined, and who received the car and when.
- **Printing:** the browser's print dialog (print or Save as PDF). A4 with 12 mm margins, light colours, no app menu or buttons. The sheet is in the page's language; Arabic is right-to-left. The new page margins also improve the trial balance printout.
- **Deliberately not on the sheets (T-66):** terms and conditions or other legal wording (the owner's text is needed) and prices (D-05). The statements above the signatures are factual only.
- No API or database change: the sheets are built from the job card the API already returns, so they show the same permissions and data.

### Evidence (2026-11-28, Linux Docker)

- Web unit tests 35, including the handover facts: when the sheet is available, the latest passed check, and declined but not withdrawn recommendations.
- Full gate: format clean; build, typecheck, lint and unit tests 48/48; migration drift none; smoke 11/11; integration 182/182 on a fresh database; browser end-to-end 41/41.
- The new end-to-end check covers:
  - the sheet's content (inspection note, photo loaded, the task from additional work, signatures);
  - the handover sheet not offered before the quality check;
  - print media hides the app;
  - A4 PDFs in English and Arabic, which I checked by eye;
  - no horizontal scroll on an Arabic phone.

### Open

- The owner's terms and conditions for the check-in sheet, if wanted.
- Prices on the sheets after D-05.

## 2026-11-28: Additional work approval (WMS-009, WEB-025)

### Changes

- **Propose (T-65):** after the customer authorises the job and before the quality check, a manager or a technician on the job proposes additional work: what was found, plus the tasks and hours. One open proposal per job at a time.
- **Decide:** a manager records the customer's decision.
  - Approval records who authorised it and how (in person, by phone or in writing). The tasks join the job unassigned and are numbered after the existing ones; an "assigned" job goes back to "approved" until they have technicians.
  - A refusal needs a reason and adds nothing.
  - The proposer or a manager can withdraw an open proposal with a reason. Cancelling the job withdraws it automatically.
- **Quality check waits** while a proposal is open; the job card explains this and does not offer "Send to quality check".
- **Records:**
  - Decided proposals and their tasks never change (database triggers).
  - The database now refuses any task added after authorisation unless it comes from approved additional work of the same job, which closes the T-53 gap.
  - Each step is recorded in the timeline, audit trail and outbox.
- **Notifications:** the branch's managers hear of a new proposal (with the finding); the proposer hears the customer's decision. English and Arabic.
- **No prices** until the tax decision (D-05); the estimate in hours includes approved additional work.
- **Migration `additional_work`:** proposal and item tables, checks, the one-open-proposal index, the guards above, and the new timeline and notification kinds.
- **Contract fix:** the job timeline's event kinds in the OpenAPI document now also list the check-in kinds (inspection, photos), which were missing.

### Evidence (2026-11-28, Linux Docker)

- Validation 82 (proposal and decision rules).
- Integration (additions.int, 7):
  - who can propose and when (not in draft, not a technician off the job, not read-only staff);
  - one open proposal at a time;
  - the quality check refused while a proposal is open, and not offered;
  - approval by managers only, with a version check: tasks numbered 2 and 3, unassigned, estimate 3.00, the job stays in progress;
  - an assigned job goes back to approved;
  - refusal with a reason; withdrawal by the proposer or a manager only; cancelling withdraws;
  - database guards (task after authorisation, task from a declined proposal, a decided proposal changed, items changed);
  - notifications for managers and the proposer.
- Browser end-to-end 40/40. Job JC-2026-000001 now proposes "Rear brake pads worn to 2 mm", shows "Waiting for the customer" and the QC note, records the approval, and adds task 3 "(from additional work 1)" with an estimate of 3.00. Its three tasks then go to the quality check.

### Notes

- The long-lived local development database `erp` has an older copy of a function from the first migration (`accounting.check_journal_balanced`), so two notification tests fail there. Fresh databases and the deployed database have the current copy, so the gate is unaffected. A fresh local database fixes it.

## 2026-11-28: Technician time tracking (WMS-007, WEB-023)

### Changes

- **Clocking (T-62):**
  - The technician assigned to a task clocks on and off from the job card while the job is in progress, one task at a time.
  - The database refuses overlapping entries and a second open one, so this also holds under concurrency.
  - Finishing a task, reassigning it, or cancelling the job clocks its timers off.
- **Job card:**
  - The tasks table shows actual hours next to the estimate, who is clocked on and since when, and the Clock on and Clock off buttons.
  - A new "Labour time" card lists every entry: clocked or entered, voided entries kept with the reason.
  - The jobs board shows "You are clocked on to …" with Clock off.
- **Corrections (T-63), by a manager and never for their own time:**
  - clock off a forgotten timer;
  - enter missed time with a reason (at most 16 hours, not in the future, not before the job was opened);
  - void a wrong entry with a reason.
  - Entries are never edited or deleted (a database trigger enforces this). The missed-time form does not offer the manager's own name.
- **Report (T-64, KPI_DICTIONARY "Labour time"):** Workshop → Labour time, for managers. Per technician it shows clocked hours, jobs, tasks done, tasks done without time, estimated against actual, and efficiency %, plus totals, who is clocked on now and when it was computed. It respects branch scope; ranges up to a year.
- **Not included:** labour **cost**. It needs pay rates from payroll, a later phase.
- **Migration `labour_time`:** `workshop.task_time_entry` with checks, the overlap exclusion, a one-open-entry index, a branch-consistency trigger and an immutability trigger.
- **Test fix:** the e2e wait for the notification bell is now about 20 seconds (it was about 10), because under load the bell had updated just as the shorter wait ran out.

### Evidence (2026-11-28, Linux Docker)

- Unit tests: labour arithmetic 3 (seconds rounding, efficiency half-up and null, per-technician summary including time by others and tasks without time). Validation 80.
- Integration (labour.int, 7), including:
  - clocking rules by status, task and role; one task at a time; two simultaneous clock-ons produce exactly one;
  - manager clock-off; timers stopped by finishing, reassigning and cancelling;
  - missed-time rules including self-entry refused and overlap refused; voids (own refused, open refused, voided time not counted);
  - database immutability, overlap and branch checks;
  - report figures (1.75 h clocked, 2.00 estimated against 1.75 actual = 114.3 %, task done without time, clocked on now) and branch scope.
- Browser end-to-end 40/40. The new steps: clock on task 1, the board banner, clock off there, the entry listed, the manager not offered their own name, and the report row.
- Full gate: format clean; build, typecheck, lint and unit tests 48/48; migration drift none; smoke 11/11; integration 175/175 across 11 suites on a fresh database; browser end-to-end 40/40.

### Not done / open

- Labour cost (pay rates: payroll; D-06 for costing work in progress).
- An approval step for corrections, if D-11 asks for one.

## 2026-11-27: Appointment booking (WMS-002, WEB-010/011)

### Changes

- **Workshop hours (T-59):** per branch, a manager sets the bays (1–50), slot length (15, 30 or 60 minutes) and opening hours per weekday, in the company time zone. There are no default hours: booking is refused with a clear message until they are set. Changes are versioned and audited.
- **Appointments:** branch, vehicle (its owner becomes the customer), start, length, requested service and notes. Statuses: booked → checked in, cancelled (reason) or no-show (only after the start time). Booked appointments can be rescheduled.
- **Rules on the server (T-60):**
  - inside opening hours, on the slot grid, in whole slots, and not in the past;
  - never more cars at once than bays (peak count, so back-to-back bookings do not add up);
  - bookings of a branch are serialised (three simultaneous requests for the last bay produce one booking);
  - no overlapping bookings of the same vehicle.
- **Check-in (T-61):** "Check in" opens a new job card prefilled with the vehicle, branch and service. The job and appointment are linked in the same transaction, and a database check enforces the link.
- **Migration `appointments`:** schedule, hours and appointment tables with checks.
- **Web:**
  - Workshop → Appointments: day view per branch with "x of y free" per slot, the appointments, and "+ Book" on free future slots; previous, today and next day.
  - Workshop hours settings; booking form; appointment page with check-in, reschedule, cancel and no-show.
  - English and Arabic, phone layout.

### Evidence (2026-11-27, Linux Docker)

- Unit tests: scheduling 4 (time-zone conversion, opening-hours, grid and length messages, peak counting with the back-to-back case, day slots).
- Integration (appointments.int, 9), including:
  - refusal until hours are set; only managers set them; version conflict;
  - opening hours, grid, length and past-time refusals;
  - the bay limit by peak; no double booking; three concurrent requests for the last bay → exactly one 201;
  - day view counts; technicians view only;
  - reschedule rules and a stale version; cancel with a reason freeing the bay; closed appointments unchangeable; no-show only after the start;
  - check-in linking, refused twice and for another vehicle, with the database check;
  - branch isolation.
- Browser end-to-end: 39/39. The new check sets the hours from the "not set" notice, books 09:00 tomorrow from the calendar ("1 of 2 free" afterwards), gets the server's refusal for an overlapping booking of the same car, and checks in to job card JC-2026-000002 with the service prefilled; the appointment then shows "Checked in" with the job link.

- Full gate: format clean; build, typecheck, lint and unit tests 48/48; migration drift none; smoke 11/11; integration 168/168 across 10 suites on a fresh database; browser end-to-end 39/39.

### Not done / open

- Reminders to customers (SMS/WhatsApp) need D-09.
- Individual bay allocation (WEB-022) and a week view.

## 2026-11-27: Check-in inspection and photos (WMS-003, WEB-015)

### Changes

- **Checklist (T-56):** 14 points in four groups (exterior, interior, under the bonnet, equipment and belongings), each OK, needs attention (note required) or not checked.
  - Recorded by managers while the job is a draft; authorisation is refused until it exists.
  - Fixed afterwards: the API refuses changes and a database trigger blocks them. Shown in the timeline.
- **Photos (T-57, T-58):** upload up to 5 at a time with an area (front, rear, left, right, interior, odometer, damage, other) and a caption.
  - Managers can add photos while the job is open; technicians only on jobs they work on (damage found during work).
  - Every file is decoded and re-encoded: non-images are refused, orientation is applied, all metadata including GPS location is removed, images are scaled to at most 2048 px, and a thumbnail is made.
  - Stored with a SHA-256; the audit records hashes, never image bytes.
  - Removable only while the job is a draft, and never editable (database triggers). Limit of 40 per job.
  - Served only to people who can see the job, through a web route that keeps the token on the server.
- **Migration `checkin_inspection_photos`:** inspection items and photos tables, checks, triggers, and new timeline kinds. It stops with a clear message if any existing job is past draft (none were).
- **Web:** the job details page has a "Check-in inspection" form (read-only after authorisation) and a "Photos" gallery with upload, full-size view and remove.

### Evidence (2026-11-27, Linux Docker)

- Unit tests:
  - photo processing 4: re-encode and scale; GPS and EXIF removed; orientation applied; non-images, GIF and truncated files refused;
  - lifecycle 6, validation 76.
- Integration (checkin.int, 7):
  - checklist rules and lock (API and database);
  - metadata really removed from the stored file, with the expected headers;
  - non-image, too many files, oversized file (413) and unknown area refused with nothing stored;
  - who may add and remove photos, and evidence locked after authorisation (API and database);
  - branch isolation, audit without bytes, the 40-photo limit.

  The workshop suite was updated for "inspection before authorisation".
- Browser end-to-end: the check-in flow now records the inspection (one item needing attention) and uploads a photo whose thumbnail loads at 320 px. After authorisation the inspection is read-only and photos cannot be removed.
- Full gate: format clean; build, typecheck, lint and unit tests 48/48; migration drift none; smoke 11/11; integration 159/159 across 9 suites on a fresh database; browser end-to-end 38/38.

## 2026-11-26: Workshop job cards, first slice (Phase 3: WMS-001/006/010/011)

### Changes

- **Data (migration `workshop_job_cards`):**
  - schemas `crm` (customer, vehicle) and `workshop` (job_card, job_task, job_event);
  - database checks for statuses, fuel level, odometer, authorisation required after draft, delivery and cancellation details, and task completion;
  - the timeline is append-only (trigger); delivered and cancelled jobs cannot be changed (trigger);
  - company administrators receive the six new permissions.
- **Permissions:** `crm.customer.read/manage`, `workshop.job.read/manage/work/qc`. Jobs are branch-scoped.
- **Lifecycle (T-51…T-53):**
  - draft → approved (customer authorisation recorded) → assigned (every task has a technician of the branch) → in progress → quality check → ready → delivered;
  - a failed check moves to rework and reopens the chosen tasks; cancel with a reason;
  - each step is checked for status, permission, ownership (technicians complete their own tasks) and version, and writes a timeline event, audit and outbox event in one transaction;
  - the inspector cannot be a technician on the job.
- **Notifications:** technician assigned to a task; rework for its technicians; job ready for the person who opened it.
- **Search:** job cards (number, plate), vehicles (plate also without spaces, VIN, make and model) and customers (name, phone).
- **Web:**
  - Workshop menu: Job cards (board by status and list), New job card (check-in with task rows), job details (tasks with assignment and "Mark done", one panel per allowed step, timeline);
  - Vehicles (registry, profile with service history, owner transfer, "Check in");
  - Customers (list, detail with vehicles).
  - English and Arabic, phone layout.

### Evidence (2026-11-26, Linux Docker)

- Unit tests: lifecycle rules 5, validation (plates, VIN, job and QC schemas) 73, web helpers (time zone) 35.
- Integration (workshop.int, 16), including:
  - customers and vehicles: normalised unique plates, VIN check, audited owner transfer, version conflicts;
  - the full lifecycle with an advisor, two technicians, an inspector and a technician from another branch, including refusals (403/409/422), and two simultaneous "start" requests producing one change;
  - the inspector-not-on-job rule; QC failure reopening a task; delivery odometer check; closed-job immutability (database trigger); authorisation required after draft and an append-only timeline (database);
  - branch isolation, service history, notifications, plate search without spaces;
  - new administrators receiving the permissions.
- Browser end-to-end (new checks):
  - register a customer and vehicle (plate normalised), check in with two tasks, record authorisation, assign both tasks, start, mark done, send to quality check;
  - the person who did the work sees "Waiting for the quality check by an inspector", not the inspection form;
  - timeline order; board column "Quality check"; plate search; Arabic phone layout of the workshop pages.
- Full gate: format clean; build, typecheck, lint and unit tests 48/48; migration drift none; smoke 11/11; integration 152/152 across 8 suites on a fresh database; browser end-to-end 38/38.

### Not done / open

- Prices, quotations and approval of a quoted amount (WMS-005), parts reservation and issue (WMS-008), invoices and payment: need **D-05 (tax)** and **D-06 (costing)**.
- Photos and inspection checklist at check-in (WEB-015), appointments (WEB-010/011), labour time clocking (WEB-023), extra work requests (WEB-025), bays (WEB-022).

## 2026-11-26: AUTO360 UI/UX increment 6 (notification inbox, outbox dispatcher P1-11)

### Changes

- **Outbox dispatcher (T-47):** delivers each committed business event in one transaction with the notifications it creates, then marks it published.
  - Several instances can share the work safely.
  - Failures are retried with backoff (2 s up to 1 h) and dead-lettered after 10 attempts.
  - Dead letters are logged as errors and counted in the health report and on the home status panel (information only; the API stays "up").
  - Housekeeping removes delivered events after 30 days and read notifications after 90 (T-50).
- **Events record who acted:** `enqueueOutbox` now stores the actor (new column). Exports emit `export.completed` when they finish, fail or are interrupted.
- **Migration `notifications`:**
  - table `platform.notification` (unique per event and person; closed list of kinds; links limited to paths inside the company);
  - outbox columns `actor_user_id` and `dead_lettered_at`;
  - events from before the dispatcher are marked delivered without notifying anyone (T-49).
- **Rules (T-48):**
  - journal reversed → original poster;
  - role given or removed → that person;
  - role changed → its holders;
  - period closed → people who post journals (link only if they can open periods);
  - export ready or failed → requester.

  Nobody is told about their own action or about records they cannot see. No amounts in messages.
- **API:** inbox list (keyset pages, unread only), unread count, mark read, mark all read. Own messages only; non-members get 404.
- **Web:**
  - Header bell with the unread count, fetched in the browser (refreshes on navigation, every 30 s and after inbox changes).
  - Inbox page (All / Unread, Open → record, Mark all as read, Older) in English and Arabic.
  - Breadcrumb entries for pages reached from the header.

### Evidence (2026-11-26, Linux Docker)

- Unit tests: API 66, web 31 (message text in both languages), localization 19, validation 67.
- Integration on a fresh database: 136/136 across 7 suites. The 14 new notification tests cover each rule, self-actions and invisible records excluded, no duplicates on replay, unknown events, retry and dead-letter with health report, housekeeping, link check, inbox API, isolation, and real background delivery.
- Format, build, typecheck, lint and unit tests 48/48; migration drift none; smoke 11/11.
- Browser end-to-end: 36/36. New checks:
  - the owner's two finished exports reach the bell ("Notifications: 2 unread") and the inbox;
  - "Open" goes to the export centre and the badge drops to 1; "Mark all as read" clears it;
  - the staff member's inbox says "E2E Owner gave you the role “Company administrator” (All branches)." and "… removed your role …";
  - Arabic phone layout of the inbox.

### Not done / open

- Notification settings, email or phone push (WEB-229, ADM-008) need the mail-server decision; the manager app has no notifications yet.
- No notification yet for approvals (maker-checker, P1-12, needs D-11).

## 2026-11-26: AUTO360 UI/UX increment 5 (export centre)

### Changes

- **API:** `POST /companies/{id}/exports` (202) and `GET` list, detail and download.
  - Kinds: trial balance, general ledger and journal lines, as CSV or Excel, with English or Arabic labels.
  - Each kind needs the permission of its screen. The requester's current scope is applied when the file is produced.
  - Downloads are for the requester only, with the permission and branch coverage checked again. Every request and download is audited. Limit: 3 in progress per person.
- **Processing (T-41):** BullMQ queue `exports` in the API process.
  - PostgreSQL is authoritative: a conditional claim makes a replayed message a no-op.
  - A sweep each minute re-queues lost jobs, fails interrupted ones and deletes expired files.
- **Migration `export_centre`:** table `platform.export_job` with checks: closed vocabularies; a file exists exactly while the job is "succeeded"; a failure always has a reason.
- **Files (T-42, T-43):**
  - CSV: UTF-8 with BOM, formula-injection-safe.
  - Excel (ExcelJS): numeric money, frozen header, filter, right-to-left in Arabic, and an "About" sheet describing how the file was produced.
  - Kept 7 days. PDF via the browser's Print → Save as PDF, with new print styles.
- **Web:** Finance → Export centre (request form, own exports with live status, download through a route handler that keeps the token on the server), and "Export" on the trial balance and general ledger pages.
- **Fixes:**
  - Table scroll containers are now `position: relative` (T-46): a screen-reader label widened the page on phones.
  - The drift check failed on its second run (T-45).

### Evidence (2026-11-26, Linux Docker)

- Unit tests: validation 67, API 66 (writers: CSV quoting and formula safety, Excel read-back), web 28.
- Integration on a fresh database: 122/122. The 14 export tests cover:
  - the file equals the screen for all three kinds (trial balance row by row and totals; general ledger across pages; journal lines with a branch filter);
  - Arabic Excel, branch-limited staff scope, isolation between people, permission recheck (403), failure when the permission is removed before processing;
  - validation, the 429 limit, expiry 410 and sweep, the database checks, audit events, and a real BullMQ run.
- Browser end-to-end: 35/35. New checks:
  - the trial balance exported to Excel from its page, downloaded and opened: totals 200.20 on both sides, About sheet;
  - an Arabic CSV of journal lines with a BOM and Arabic headers, with the download in the audit trail;
  - the staff member is offered only General ledger and Journal lines and sees no one else's files;
  - print mode hides the menu, filters and export controls and keeps the company name; Arabic phone layout of the export centre.
- Dependency audit: ExcelJS adds one moderate advisory (`uuid`), which is not exploitable here (T-44).

### Not done / open

- No server-generated PDF, and no scheduled or emailed reports (they need a mail-server decision).

## 2026-11-26: AUTO360 UI/UX increment 4 (global search)

### Changes

- **API:** `GET /companies/{id}/search?q=&limit=` covers journals (number, description), accounts (code, name, Arabic name), branches, fiscal periods and people.
  - Each record type requires its list permission and applies the same branch scope. Types the caller cannot read are omitted. Outsiders get 404.
  - Matching is "contains", case-insensitive and Arabic-variant tolerant (ة/ه, أ/إ/آ/ا, ى/ي, tatweel and diacritics), with LIKE wildcards escaped. Code and number prefixes rank first.
- **Migration `global_search`:** function `reporting.search_normalize` (immutable) and trigram indexes on journal number and description. EXPLAIN confirms both indexes serve the search query.
- **Web:**
  - Header search box with the `/` and Ctrl/⌘+K shortcuts; an icon on smaller screens.
  - Results page grouped by type, with highlighted matches and links to each record (an account opens its general ledger).
  - English and Arabic, phone layout.
- **Fix:** pages outside the menu (such as search) showed "Executive dashboard" in the breadcrumb, because the company home prefix-matched every path. The home now matches only itself.

### Evidence (2026-11-26, Linux Docker)

- Unit tests: validation 66, API 64, web 28 (new navigation tests).
- Integration on a fresh database: 108/108, including 8 search tests: per-type permission, branch scope for journals, branches and people; Arabic variants; literal % and _; ranking; limit and "more"; validation; 404 for outsiders.
- Browser end-to-end: 33/33. New checks: "/" focuses the header box; results grouped by type with correct links and breadcrumb; journal-number search opens the journal; "ورشه" finds "ورشة الدوحة"; no-results message; the journal-only staff member cannot find branches or people; Arabic phone layout of the results page.

### Not done / open

- No type-ahead dropdown yet (T-39). Search does not cover journal line amounts.

## 2026-11-26: AUTO360 UI/UX increment 3 (trial balance, general ledger)

### Changes

- **API:**
  - `GET /companies/{id}/reports/trial-balance` (`reports.financial.read`): opening, period debit and credit, and closing per account in chart order. Header accounts show their descendants' sum. Debit and credit totals, a `balanced` flag, and the period result using the dashboard's net-profit formula.
  - `GET /companies/{id}/reports/general-ledger` (`accounting.journal.read`): one posting account with opening, running and closing balance, in date order with keyset pages (200 lines). Header accounts are refused with 422.
  - Both read one REPEATABLE READ snapshot of `reporting.ledger_line`, with the same branch scoping as the dashboard (shared helper `report-scope.ts`). Arithmetic is in exact decimals, in `reporting/ledger.ts`.
  - Migration `ledger_line_detail` appends line id, line number and description to the reporting view. Existing columns are unchanged.
- **Web:**
  - Finance → **Trial balance** and **General ledger**, with date range and branch filters in the URL, presets (this month, last month, this year), and Dr/Cr display.
  - Drill-down: trial balance → general ledger → journal. The chart of accounts also links each posting account to its ledger.
  - English and Arabic, phone layout.
- **Fix (T-38):** the breadcrumb and the language-switch link went stale after in-app navigation, because layouts stay mounted. Both now follow the URL in the browser. The language link also keeps the filters.

### Evidence (2026-11-26, Linux Docker)

- Unit tests: validation 65, API 63 (6 new ledger tests), web 26 (3 new), localization 19.
- Integration on a fresh database: 100/100. The 8 new tests compare against a hand-calculated fixture: Q1 totals 58,600 Dr = Cr; closing 53,000 Dr = Cr; period result −2,000, equal to the dashboard net profit; carry-forward; header roll-up; zero-activity accounts; branch trial balance; running balance; page continuity; refusals; branch-limited ledger reader.
- Browser end-to-end: 31/31. New checks: trial balance; drill-down to ledger and journal, with correct breadcrumb and language link; ledger account picker; Arabic phone layout; and the staff member sees General ledger but not Trial balance.
- Migration drift: none. Production test stack upgraded in place: migration applied, deployment checks 15/15.

### Not done / open

- Year-end closing is not set up, so revenue and expense balances accumulate from the first journal (T-37). Needs the accountant's fiscal-year and retained-earnings decisions.
- No comparison column or export yet (planned with the export centre, WEB-205, which audits exports).

## 2026-11-26: AUTO360 UI/UX increment 2 (users, roles, permission matrix)

### Changes

- **API:**
  - Staff onboarding `POST /companies/{id}/users`: creates the Keycloak sign-in account (password change at first sign-in; authenticator required by default) and the ERP user with one role assignment, in one audited step. Returns a temporary password once (`no-store`).
  - `GET /companies/{id}/users[/{userId}]`, `POST …/users/{userId}/reset-password` (also ends all sessions), `POST …/users/{userId}/status` (deactivate/reactivate with a reason).
  - `PATCH` and `DELETE /companies/{id}/roles/{roleId}` (optimistic version; system roles fixed; roles in use cannot be deleted). Role list includes member counts.
  - New permission `iam.user.manage`; migration `iam_user_manage_permission` gives it to existing company-admin roles.
  - Safety rules: no privilege escalation (only roles the caller could grant), no changing your own account or removing your own role, platform administrators and people in other companies only by a platform administrator, branch administrators limited to their branches, foreign companies 404.
  - Any member can read the company header (T-35). This was a bug: a role without `org.company.read` could not open the company.
  - Keycloak service client `erp-api-admin` with user-management roles only (T-32). Created idempotently on install, upgrade and `pnpm auth:up`. Without it the endpoints answer 503; they never fake success.
- **Web:**
  - Administration → Users (list, add staff with a one-time password panel and copy button), user profile (give or remove a role, reset password, deactivate or reactivate with a reason; your own account shows a note instead).
  - Roles (list, create with grouped permission checkboxes, edit, delete unused; system roles read-only).
  - Permission matrix (roles × grouped permissions).
  - English and Arabic labels for every permission.
- **Deployment:** new secret `ERP_API_ADMIN_CLIENT_SECRET` (generated by `install.ps1`, added by `upgrade.ps1`), passed to Keycloak and the API; the ensure script runs after Keycloak starts.

### Evidence (2026-11-26, Linux Docker)

- Unit tests: validation 64, API 57, localization 19; Windows scripts (Pester in PowerShell 7) 12/12.
- Integration tests on a fresh database: 92/92, including 22 staff tests (onboarding, compensation, duplicate username, escalation, scope, reset, deactivation, role edit and delete, self lock-out, company header for members).
- Browser end-to-end: 28/28. New checks: create a custom role and see it in the matrix; system roles read-only; add a staff member and see the temporary password once (not again after reload); duplicate username refused; the new staff member signs in (password change and authenticator) and sees only Journals and Chart of accounts, with Users refused; give and remove a role; deactivate, after which the open session is refused and Keycloak refuses the correct password because the account is disabled; the reason appears in the audit trail.
- Migration drift check: no difference.
- Production stack (Linux Docker) upgraded in place with the new secret; the migration applied and the service client was created by the ensure script. Deployment checks 15/15. The new check 15 confirms, from inside the API container, that the service account can manage users and is refused for clients and authentication flows.
- Note: the shared local development database `erp` carries a pre-commit draft of the phase 1 migration (checksum differs) and fails journal posting. Fresh databases built from the committed migrations pass. This does not affect deployments.

### Not done / open

- Password recovery by email (WEB-219) waits for an SMTP decision; administrators reset passwords instead.
- Editing a person's name or email from the ERP is not offered yet.
- The manager mobile app has no sign-in yet.
- Security test still to run: confirm the `erp-api-admin` service account cannot give itself Keycloak admin roles. The automated probe was blocked in this environment, so it needs owner approval. The ERP never calls role-mapping endpoints.

## 2026-11-25: AUTO360 UI/UX increment 1 (design system, shell, executive dashboard)

**Input:** docs/spec/AUTO360_UI_UX_MASTER_DESIGN.md (380 proposed views). Followed its start command: audit, catalog and contracts, design system, executive dashboard.

### Changes

- **Audit and traceability:**
  - `docs/SCREEN_CATALOG.md` lists all 380 views with requirement IDs, phase, status, route and evidence: 7 implemented, 6 partial, 2 shell only, 6 next, 289 planned, 70 postponed (the customer app, per owner decision).
  - `docs/SCREEN_CONTRACTS.md` has the implemented and partial screens.
  - Also added: `DESIGN_SYSTEM.md`, `KPI_DICTIONARY.md`, `NAVIGATION_MAP.md`, `COMPONENT_LIBRARY.md`, `USER_JOURNEYS.md`, `UI_ACCEPTANCE_CRITERIA.md`. Requirement traceability stays in `docs/TRACEABILITY.md`.
  - Conflicts with earlier decisions are recorded in `docs/DECISIONS.md`: customer app postponed, demo mode isolated and deferred, no dead search or notification buttons, password recovery needs an SMTP decision.
- **API:**
  - Migration `reporting_foundation` adds `accounting.account.reporting_class` (cash, bank, receivable, payable, inventory, cogs), with a DB check against the account type.
  - Adds the view `reporting.ledger_line`.
  - Gives existing company-admin roles the new `reports.financial.read` permission.
  - New `GET /companies/{id}/reports/financial-summary`: revenue, COGS, gross profit and margin, operating expenses, net profit, cash and bank, monthly trend, branch comparison and exceptions. All figures come from one REPEATABLE READ snapshot and use the central formulas (`kpi.ts`). Branch-limited users are restricted to their branches.
- **Design system:**
  - AUTO360 tokens for light and dark; semantic text is darkened to pass AA, and new contrast tests cover the sidebar and links.
  - Inter and IBM Plex Sans Arabic, self-hosted.
  - shadcn-style components (Radix, Lucide, cva, tailwind-merge).
  - Light, dark or system theme, kept in a cookie and applied before paint.
  - `groupDigits` adds exact thousands separators.
- **Shell:**
  - Sidebar 248/72 px, collapsible (remembered), turning into a drawer below 1024 px.
  - 64 px header with breadcrumbs, company switcher, language switch, and profile menu (theme, sign out).
- **WEB-001 Executive dashboard:**
  - Filters for month range, presets and branch, kept in the URL.
  - Six KPIs, an ECharts monthly trend, and a branch comparison; every chart has a data table.
  - "Needs attention" panel with links to the related records, and a freshness line.
- **Existing screens:**
  - Chart of accounts: reporting-class field and badge.
  - Amounts grouped everywhere.
  - Journal numbers and dates no longer wrap.

### Bugs found while verifying

- Chart Y axis showed "1, 1, 1, 0" for all-zero data. Fixed with whole-number ticks.
- **Arabic charts:** legend text overlapped its keys and axis labels went under the bars, because the SVG text inherited RTL. Fixed with `dir="ltr"` on the chart, a left-to-right time axis (T-28), and the legend at the reading edge.
- The cash card showed a stray "Reporting class" label when no cash accounts existed. It now says "Not set up — see 'Needs attention'".

### Commands run and results

| Command | Result |
|---|---|
| `pnpm install --frozen-lockfile`, `pnpm format:check` | ✅ |
| `pnpm turbo run build typecheck lint test --force` | ✅ 48/48 tasks; 170 unit tests (validation 55, api 50, web 23, localization 18, api-client 7, tokens 5, worker 5, web-ui 1, mobile 3+3) |
| Fresh DB: `db:migrate`, `db:migrate:check` | ✅ 3 migrations, "No difference detected" |
| API integration | ✅ 70/70, including 13 reporting tests against a hand-calculated fixture |
| Worker integration / smoke | ✅ 2/2, 11/11 |
| `pnpm test:e2e-web` | ✅ 21/21, including the dashboard check |
| Production image rebuilt and redeployed (migration ran automatically); `verify-deployment.mjs` | ✅ 14/14 |
| Screen capture on the production stack | ✅ 25 screens: desktop 1440, tablet 768, phone 390, Arabic, dark theme, collapsed sidebar |

### Not done or not verified

- No automated accessibility scan (axe) yet. The 380-view catalog is mostly planned work.
- The demo mode from the spec is not started (it needs phase 2–3 modules).
- The mobile apps have not been restyled with the AUTO360 tokens.
- Known minor issue: Jest warns that the Phase 0 health integration suite leaves a ~2 s Redis connect timer open. The run still exits 0.

## 2026-11-25: Web ERP sign-in and Phase 1 screens

**Requirement IDs:** P1-10 (web part), ACC-001, ACC-002, ACC-008, ADM-001 (partial), ADM-007, ADM-006, SEC-04 (web side).

### Changes

- **Web sign-in** (`apps/web-erp/src/lib/session*.ts`, `oidc.ts`, `app/session/*`):
  - Uses `openid-client` 6.9 with the `erp-web` Keycloak client: authorization code + PKCE S256 + state + nonce, and ID token validation.
  - Tokens are kept server-side, in a cookie that is encrypted (AES-256-GCM with an HKDF-derived key), httpOnly, SameSite=Lax, split into chunks, and Secure on HTTPS.
  - Access tokens refresh through `/session/refresh` for pages and in place for server actions.
  - Sign-out is POST-only, checks the Origin header, and also ends the Keycloak session (RP-initiated logout).
  - `returnTo` accepts same-site paths only (no open redirect).
- **Screens, in English and Arabic (RTL), responsive and keyboard/screen-reader friendly:**
  - Home: sign-in, company picker, system status.
  - New company (platform administrators).
  - Company overview, branches, and the chart of accounts (tree, header vs posting accounts).
  - Fiscal periods (create; close with a reason and optimistic version check).
  - Journals: list with cursor pagination, detail, and reversal with a reason. The new-journal form shows exact running totals in integer minor units and a balance indicator. An idempotency key per form means a double submit can never post twice.
  - Audit trail.
  - Every screen has empty and error states and shows the server's RFC 9457 detail. Actions are hidden without the permission, and the server still enforces it.
- **Shared code:**
  - `@erp/validation`: `toMinorUnits` / `formatMinorUnits` for exact money arithmetic, and `webEnvSchema`.
  - `@erp/api-client`: `unwrap` / `expectOk` helpers.
  - `@erp/contracts`: type aliases. 95 Arabic/English message keys added.
- **API contract fix:** company routes now declare the `companyId` path parameter in OpenAPI. It used to be missing because the permission guard resolves it, so typed clients could not supply it.
- **Shop server:**
  - Web gets OIDC settings and `WEB_SESSION_SECRET`.
  - `install.ps1` and `upgrade.ps1` add missing secrets to an existing `deploy/.env` and never change existing values (3 new PowerShell tests).
  - CI generates the new secret.
- **Backup bug fixed (found in testing).** After a Docker or PC restart, the backup service started before PostgreSQL accepted connections. It flagged a failure and then slept 6 hours while reporting unhealthy. It now waits up to 5 minutes for the database at start, and retries every 5 minutes after any failure.
- **Tests:**
  - `scripts/e2e-web.mjs` (`pnpm test:e2e-web`, added to CI with the dev Keycloak).
  - `deploy/scripts/keycloak-login.mjs`: a shared Keycloak sign-in helper that handles password change, TOTP enrolment and returning-user codes.
  - The deployment check now also signs in through the web app.
  - The smoke test gives the web app placeholder sign-in settings and checks that the sign-in link is offered.
- **Other:**
  - `apps/web-erp/turbo.json`: typecheck runs after the build, because it reads `.next/types`; the race was found in testing.
  - Table header alignment fixed.

### Bugs found while verifying

- **Forms sometimes stuck on "Saving…" after a successful save.** The server had committed the change and rendered the next page. With the company `loading.tsx`, Next.js 15.5 intermittently did not apply the redirect: about 1 in 4 runs, with server logs showing 201 then 200. Removing `loading.tsx` gave 4/4 clean runs (T-26). The ledger was never at risk, because posts are idempotent.
- **The backup service stayed unhealthy for up to 6 hours after a restart.** Fixed as described above.
- **Missing `companyId` in the OpenAPI contract.** Fixed as described above.

### Commands run and results (2026-11-25)

| Command | Result |
|---|---|
| `pnpm install --frozen-lockfile`, `pnpm format:check` | ✅ |
| `pnpm turbo run build typecheck lint test --force` | ✅ 48/48 tasks; 156 unit tests (validation 53, api 45, web-erp 23, localization 11, api-client 7, design-tokens 5, worker 5, web-ui 1, customer-mobile 3, manager-mobile 3) |
| Fresh database: `db:migrate`, `db:migrate:check` | ✅ "No difference detected" |
| API / worker integration | ✅ 57/57, 2/2 |
| `pnpm test:smoke` | ✅ 11/11 |
| `pnpm test:e2e-web` (dev Keycloak, real API and PostgreSQL) | ✅ 20/20, and 4 consecutive clean runs after the `loading.tsx` fix |
| Production image rebuilt; `docker compose -f deploy/docker-compose.prod.yml up --wait`; `verify-deployment.mjs` | ✅ 14/14 |
| Backup start-up drill (database down when the backup service starts, back after 20 s) | ✅ waited, then backed up; health ok |
| PowerShell helper tests (pwsh 7.4) | ✅ 12/12 |

The 20 browser checks:
1. Protected pages redirect to Keycloak with PKCE.
2. Sign-in with forced password change and TOTP enrolment.
3. The session cookie is httpOnly and SameSite=Lax, and not visible to page scripts.
4. Create a company.
5. Chart of accounts with a hierarchy.
6. A duplicate account code shows the server error.
7. Create periods.
8. The journal form shows exact totals, and the server rejects an unbalanced entry.
9. A balanced journal posts and shows its detail.
10. Reversal links both journals, and reversing twice is not offered.
11. The journal list shows both entries.
12. Closing a period makes later posts into it fail with a clear message.
13. Branches.
14. The audit trail shows the actions and the reason.
15. Six Arabic pages are RTL with no horizontal scroll at 390 px.
16. The language switch keeps the current page.
17. Sign-out ends both the ERP and the Keycloak session.
18. A cross-site sign-out request gets 403.
19. An open-redirect `returnTo` is refused.
20. No uncaught page errors.

The deployment check's new item: in a fresh browser on the production stack, sign-in with password plus one-time code reaches the ERP, with a Secure, httpOnly session cookie.

### Not done or not verified

- **Manager app sign-in and screens (L-06)**: next change.
- **No screens yet to create staff users or assign roles.** Today that means `add-admin.ps1` (administrators only) or the API. Next change.
- Not yet run on the real Windows PC or on real staff phones. GitHub Actions has not run.
- Automated accessibility scanning (axe) is not in place. Labels, landmarks, focus styles, keyboard flow and contrast were built in, and the browser test uses accessible names.
- API error details (for example "Journal is not balanced…") are in English only on Arabic pages.

### Next task

Manager app (Expo) sign-in with `erp-manager-mobile` (PKCE, SecureStore) and read-only journals and periods. Then web screens for staff users, roles and assignments, so the owner can onboard staff without scripts.

## 2026-11-25: Shop server for the Windows PC (Keycloak, HTTPS, backups)

**Owner decision:** Keycloak approved for staff sign-in (D-03).
**Items:** L-01 to L-05 (docs/DECISIONS.md), SEC-04 (provider side). Guide: [docs/DEPLOY_WINDOWS.md](docs/DEPLOY_WINDOWS.md).

### Changes

- `deploy/docker-compose.prod.yml`: PostgreSQL 16, cache and queue Redis, Keycloak 26.4.7 (its own DB and role), a one-shot migration job, API, worker, web, Caddy and a backup service.
  - Only Caddy publishes a port (443). Restart policy is `unless-stopped`, every service has a health check, and logs are size-limited.
- `deploy/Dockerfile`: one image for API, worker, web and migrations. An optional BuildKit secret lets it build behind a TLS-inspecting proxy; the certificate is never stored in the image.
- `deploy/keycloak/realm-erp.json`: the realm definition, used by dev and prod.
  - Clients: `erp-web` (confidential) and `erp-manager-mobile` (public). Both use authorization code + PKCE S256, have direct password grants disabled, and carry an `erp-api` audience mapper.
  - Brute-force lockout, 12-character password policy, 5-minute access tokens, login event logging.
  - The public URL and client secret are injected from the environment.
- `deploy/caddy/Caddyfile`: HTTPS with Caddy's local CA, HSTS. Routes `/api/*` to the API, `/auth/*` to Keycloak, and everything else to web.
- `deploy/backup/backup.sh`:
  - Scheduled `pg_dump` of both databases, each checked with `pg_restore --list`, with a SHA-256 file.
  - Retention: 30 days, but at least 14 dumps kept per database.
  - `LAST_SUCCESS` / `LAST_FAILURE` markers drive the health check.
  - `verify` restores the newest dump into a scratch database and checks that the ledger balances per company.
  - `restore.sh` replaces a live database after a checksum check.
- `deploy/scripts/bootstrap-admin.sh`: creates a Keycloak user with a one-time temporary password and forced password change plus authenticator enrolment.
- `deploy/windows/*.ps1` and the `ErpShop.psm1` module: install, add-admin, export-ca, status, start, stop, backup-now, verify-backup, restore (typed confirmation and a safety backup first), upgrade (backs up first).
- `deploy/scripts/verify-deployment.mjs` (`pnpm deploy:verify`): an end-to-end check of a running server, also added to CI as job `deploy-verify`.
- Dev: Keycloak added to `docker-compose.yml` (`pnpm auth:up`) with the same realm. `apps/api/.env.example` now points at it.
- API: in production, the JWKS URL may use plain http only for an internal single-label host such as `keycloak`, never for a LAN or public address (5 new validation tests).
- Web: middleware no longer language-prefixes `/session/*`, so the OIDC callback URL stays exactly as registered.
- `.gitattributes`: LF line endings for files used in containers, so Windows clones don't break shell scripts.

### Bugs found while verifying

- **Backup failure was silent.** With the database stopped, `backup.sh once` reported `backup ok` for a 0-byte dump and health stayed green, because `set -e` is ignored inside a function called with `||`. Every step now checks its own exit status, and dumps under 1 KB are rejected. Re-tested: exit 1, `LAST_FAILURE.txt` written, health unhealthy, no partial files. The next good backup clears it.
- **The OIDC callback was rewritten to `/en/session/callback`** by the language middleware. Fixed as described above.
- **Prisma could not detect OpenSSL** in the slim image. Switched to the full `node:22-bookworm` image (T-19).
- Verification-script bugs fixed along the way: the TOTP secret is read from the manual-entry key, and Keycloak's order of required actions is handled.

### Commands run and results (2026-11-25; Linux container with Docker 29.9.3, images pulled via `mirror.gcr.io` because Docker Hub rate-limited and quay.io is blocked here)

| Command | Result |
|---|---|
| `docker build -f deploy/Dockerfile` | ✅ about 2.5 min; image 3.44 GB; `openssl version` and Prisma client load inside it |
| `docker compose -f deploy/docker-compose.prod.yml up -d --wait` | ✅ 9 services healthy, migration job exited 0 |
| `node deploy/scripts/verify-deployment.mjs` | ✅ 13/13 (details below) |
| Restore drill using the same steps as `restore.ps1` | ✅ backup taken, row added, safety backup, stop, restore of both DBs, start: the added row was gone, all services healthy, 13/13 again |
| Backup failure drill (database stopped) | ✅ after the fix: exit 1, `LAST_FAILURE.txt` written, health exit 1, no partial or empty dumps |
| `docker compose down`, then `up` (simulated reboot) | ✅ users and audit rows unchanged, HTTPS root CA unchanged, 13/13 |
| PowerShell (pwsh 7.4 container): parse all 12 scripts, then `deploy/windows/tests/ErpShop.Tests.ps1` | ✅ all parse; 9/9 helper checks |
| Dev `pnpm auth:up` and `bootstrap-admin.sh` | ✅ realm imported, issuer `http://localhost:8080/realms/erp`, user created |

The 13 deployment checks:
1. HTTPS certificate chains to the exported shop root CA.
2. API readiness through the proxy.
3. Discovery returns the public issuer.
4. A request without a token gets 401.
5. Direct password grant is refused.
6. A Keycloak user is created needing a password change and TOTP.
7. That user is provisioned as ERP platform admin.
8. Browser sign-in completes both required actions; the TOTP code is computed by the script.
9. A second sign-in uses the SSO session without prompting.
10. A wrong PKCE verifier is rejected (`invalid_grant`).
11. The right verifier gives a token with `iss` = public issuer, `aud` ∋ `erp-api` and `sub` = Keycloak id.
12. The API accepts the token, and `/me` shows a platform admin.
13. A backup is taken and verified by restoring it.

### Not verified

- **Not yet run on the real Windows PC.** The PowerShell scripts were parsed and their pure helpers tested under pwsh on Linux; the commands that call Docker were exercised through the same compose commands on Linux. Still untested on Windows: Docker Desktop on Windows, Windows backup-folder paths, `Import-Certificate`, and the guide itself.
- Installing the CA on real staff phones (Android and iOS), and auto-start after a real Windows reboot.
- The `deploy-verify` CI job has not run on GitHub (Actions availability is unknown).
- Image size (3.4 GB) is not optimized (T-19).

### Next task

P1-10: web ERP sign-in (`/session/*` with the `erp-web` client, server-side session) and screens for companies, chart of accounts, periods, journals and the audit trail. Then manager app sign-in with `erp-manager-mobile` (L-06).

## 2026-11-25: Moved to its own repository

- The project moved from `erp/` in `Abdallah-hanini/my-profile-` to the root of `Abdallah-hanini/my_shope`. `git subtree split` kept its five commits.
- The CI workflow moved to `.github/workflows/ci.yml`, with paths updated for the repository root.
- Earlier entries below mention `erp/` and the profile repo. They describe history and are left unchanged.
- **Fix found by the clean checkout:** the API unit-test task depended on a Prisma client generated by an earlier build. On a fresh install it failed with `Cannot find module '.prisma/client/default'`. The `test` and `test:integration` scripts now run `prisma generate` first.
- **Verified from a fresh `git worktree` checkout and a new database (`erp_shop_clean`):**

| Command | Result |
|---|---|
| `pnpm install --frozen-lockfile`, `pnpm format:check` | ✅ |
| `pnpm turbo run build typecheck lint test` | ✅ 48/48 tasks, 119 unit tests |
| `pnpm db:migrate` run twice, then `pnpm db:migrate:check` | ✅ applied, then "No pending migrations", then "No difference detected" |
| `pnpm --filter @erp/api test:integration` | ✅ 57/57 |
| `pnpm --filter @erp/worker test:integration` | ✅ 2/2 |
| `pnpm test:smoke` | ✅ 11/11 |
| `pnpm contracts:check` | ✅ exit 0 |

- GitHub Actions has not run yet in this repository. Whether Actions works here depends on the account billing issue noted earlier.

## 2026-11-25: Owner decisions on deployment

- This is a separate project for the owner's shop. It moves to a new GitHub repository (link pending), keeping its history.
- Runs on one Windows PC in the shop. One company, one branch. Staff only, on the shop Wi-Fi. The customer app is postponed.
- Recorded in [docs/DECISIONS.md](docs/DECISIONS.md) (D-01 and D-02 decided, D-03 proposed as local Keycloak, plus L-01 to L-06).

## 2026-11-25: Phase 1, API slice (identity, organization, accounting)

**Approval:** the owner approved the Phase 0 gate ("Approve").
**Decisions still open:** D-01 to D-04 were not answered. Work was limited to items that are reversible and independent of them (see assumptions).
**Requirement IDs:** ADM-001 (partial), ADM-002, ADM-007, ACC-001, ACC-002, ACC-008, SEC-03, SEC-04 (API side), SEC-05, SEC-06, ARCH-13 (write side). Plan: [docs/PHASE1_PLAN.md](docs/PHASE1_PLAN.md). Design: [docs/ERD_PHASE1.md](docs/ERD_PHASE1.md).

### Changes

- **Migration** `20261125172931_phase1_identity_org_accounting`: org, iam, platform and accounting tables.
  - Composite `(company_id, id)` foreign keys, so a row cannot reference another company's row.
  - Hand-written, reviewed SQL. The DB blocks UPDATE, DELETE and TRUNCATE on journals, lines and audit events.
  - A deferred trigger checks at commit that each journal balances and has at least 2 lines.
  - Journals need an open period containing the posting date (taking `FOR SHARE` on the period); lines need active posting accounts.
  - An exclusion constraint stops periods overlapping, and the DB blocks reopening a closed period.
  - A `NULLS NOT DISTINCT` unique index stops duplicate role assignments.
- **Authentication:** works with any OIDC provider (jose and JWKS). It checks issuer, audience, expiry and algorithm allow-list. Users are provisioned explicitly; unknown or inactive users get 403. Production refuses to start without OIDC settings.
- **Authorization:** roles per company, assigned company-wide or per branch, with a permission catalog in `@erp/validation`.
  - The permission guard answers 404 for a company where the caller has no role.
  - List queries are filtered to the caller's branches.
  - Users cannot grant or revoke permissions beyond what they hold.
- **Endpoints:**
  - `GET /me`
  - `POST /users`
  - companies: create, list, get
  - branches, roles, role assignments (including revoke), audit events
  - accounts, fiscal periods (including close with an optimistic version check)
  - journals: post, list with a cursor, get, reverse
- **Posting:**
  - `Idempotency-Key` is required. The same key and body replays the original; the same key with a different body returns 409.
  - Numbers are gapless per company and year (`JV-2026-000001`).
  - Money is exact decimal and must fit the currency's minor units.
  - The audit event and outbox event are written in the same transaction as the journal.
  - A reversal is a mirror journal. Only one is allowed per journal, it cannot be dated before the original, and a reversal cannot itself be reversed.
- **Bootstrap CLI** `iam:bootstrap-admin`: creates the first platform administrator; idempotent and audited.
- **Error mapping:** our own DB rule violations become 422 with a safe message, unique conflicts become 409, everything else stays a generic 500. 401 responses carry `WWW-Authenticate: Bearer`.
- **Contracts:** regenerated (17 paths). A unit test keeps Swagger request DTOs in sync with the Zod schemas.
- **Smoke test:** the API now gets placeholder OIDC settings, since production requires them. Added a check that `/me` without a token returns 401, and the harness now fails fast when a process exits.
- **Fixes during this work:**
  - The balance trigger referenced `NEW.journal_id` on the `journal` table; it now reads the id through `to_jsonb`.
  - An idempotent replay could return a journal from a branch outside the caller's scope; scope is now checked first, with a regression test.
  - The mobile tests had act() warnings left over from Phase 0; they now wait for the rendered result.

### Commands run and results (2026-11-25, same container)

| Command | Result |
|---|---|
| `pnpm install --frozen-lockfile`, `pnpm format:check` | ✅ |
| `pnpm turbo run build --force` / `typecheck --force` / `lint --force` | ✅ 12/12, 20/20, 20/20 |
| `pnpm turbo run test --force` | ✅ 119 unit tests: validation 34, api 45, localization 11, design-tokens 5, worker 5, api-client 4, web-ui 1, web-erp 8, customer-mobile 3, manager-mobile 3. No console errors |
| Fresh database `erp_gate_p1`: `pnpm db:migrate`, then again | ✅ 2 migrations applied, then "No pending migrations" |
| `pnpm db:migrate:check` (fresh shadow DB) | ✅ "No difference detected" |
| `pnpm --filter @erp/api test:integration` | ✅ 57/57. Covers authentication (7), tenant isolation (6), roles/scope/escalation (7), posting (15, including 10 concurrent requests with one key giving one journal, and 20 concurrent postings numbered 1–20 with no gaps), reversals (3, including a concurrent double reversal giving exactly one), periods (4, including a deterministic lock test showing a close blocks while a posting holds the period), DB defenses with the API bypassed (6), audit API (2), and the Phase 0 health tests (6) |
| `pnpm --filter @erp/worker test:integration` | ✅ 2/2 |
| `pnpm test:smoke` | ✅ 11/11 |
| `iam:bootstrap-admin` run twice, plus once with invalid input | ✅ one user and one audit event; invalid input rejected |
| `pnpm contracts:check` (after commit) | ✅ exit 0: committed OpenAPI and types match the API |

### Not done or not verified

- **No client screens yet (P1-10).** The web ERP and manager app cannot sign in until an OIDC provider is chosen (D-03). The spec's per-module UI requirements (list, detail, empty and error states) are therefore not met for Phase 1 modules yet.
- Outbox relay (P1-11): events are written but not yet published.
- Maker-checker and approval matrix (P1-12, D-11): manual journals post immediately for anyone with `accounting.journal.post`.
- Not implemented yet: company/branch/account update and deactivation, period reopen, cost centers, multi-currency.
- No rate limiting or MFA enforcement yet. MFA belongs to the OIDC provider (D-03); rate limiting is planned with hardening.
- **CI on GitHub still has not run** (Actions blocked by billing). All steps were run locally.
- Local note: the original dev database `erp` has an earlier, faulty draft of the Phase 1 migration applied, from before the trigger fix. Prisma's safety check correctly blocked me from resetting it, and I did not drop it. Before using it, recreate it with `pnpm db:down` and remove the `pgdata` volume, or point `DATABASE_URL` at a fresh database. CI and fresh databases are unaffected.

### Assumptions (pending owner decisions)

- D-02: the model supports any number of companies. No consolidation or intercompany logic yet.
- D-03: provider-agnostic OIDC; no provider selected or configured.
- D-04 and D-05: no chart template, posting matrix or tax. The chart is built through the API.
- D-07: one currency per company (its base currency). The currency list in `@erp/validation` is a starting set.

### Next task

1. P1-10: web ERP screens for companies, chart of accounts, periods, journal entry, journal list/detail and audit trail. Also manager app read-only journal and period views. Both need D-03, or an agreed dev OIDC provider such as a local Keycloak container.
2. P1-11: outbox relay in the worker.
3. P1-12: maker-checker once D-11 thresholds are agreed.

## 2026-11-25: Phase 0 foundation

**Requirement IDs:** ARCH-01 to ARCH-12, SEC-01, SEC-02, UX-01, UX-02, ADM-006 (partial). See [docs/TRACEABILITY.md](docs/TRACEABILITY.md) and the task plan in [docs/PHASE0_PLAN.md](docs/PHASE0_PLAN.md).

### Changes

- pnpm 10 + Turborepo 2 monorepo in `erp/` with pinned versions (`save-exact`) and a committed lockfile.
- `apps/api`: NestJS 11 on Express. `/api/v1` URI versioning, RFC 9457 errors (no internals leaked), helmet, CORS allow-list, request ids, pino logs with auth/cookie redaction, env validated at startup. Liveness and readiness health checks (PostgreSQL, cache Redis, queue Redis, each with a 1.5 s timeout; 503 with a per-dependency report). OpenAPI generation.
- `apps/api/prisma`: Prisma 6.19. Reviewed foundation migration adds pgcrypto, pg_trgm and 11 empty domain schemas. No tables yet.
- `apps/worker`: BullMQ 5. Heartbeat job scheduler; unknown jobs fail loudly; health server on :4100; graceful shutdown.
- `apps/web-erp`: Next.js 15.5, Tailwind 4. `[locale]` routing (en/ar) with `lang` and `dir`, Accept-Language redirect, live system-status page (server-rendered, `no-store`), `/healthz`, security headers.
- `apps/customer-mobile` and `apps/manager-mobile`: Expo SDK 54 / React Native 0.81, expo-router. Separate names, slugs, schemes and bundle ids. React Query health card, Arabic/English toggle with RTL layout, RTL enabled in the localization plugin.
- Shared packages: contracts, api-client, validation, localization, design-tokens, web-ui, mobile-ui, config.
- `docker-compose.yml`: PostgreSQL 16, an evictable cache Redis (allkeys-lru) and a separate queue Redis (noeviction + AOF), all bound to 127.0.0.1.
- `.github/workflows/erp-ci.yml` (repository root): format, build, typecheck, lint, unit tests, contract drift, migrations and drift, integration tests, smoke test.
- Docs: master spec split into `CLAUDE.md` and `docs/*`, plus PHASE0_PLAN, TRACEABILITY, DECISIONS and this file.

### Commands run and results (2026-11-25, this container: Linux, Node 22.23.5, pnpm 10.28.0, Docker 29.9.3)

| Command | Result |
|---|---|
| `pnpm install --frozen-lockfile` | ✅ exit 0 |
| `pnpm format:check` | ✅ all files formatted |
| `pnpm turbo run build --force` | ✅ 12/12 tasks. Includes `next build` and `expo export` for android + ios, about 2.7 MB JS bundle per platform per app |
| `pnpm turbo run typecheck --force` | ✅ 20/20 tasks |
| `pnpm turbo run lint --force` | ✅ 20/20 tasks, 0 warnings |
| `pnpm turbo run test --force` | ✅ 56 tests in 11 suites: validation 7, localization 11, design-tokens 5, api-client 4, web-ui 1, api 9, worker 5, web-erp 8, customer-mobile 3, manager-mobile 3 |
| `docker compose up -d --wait` | ✅ postgres, redis-cache, redis-queue healthy |
| `pnpm db:migrate` on a fresh database, run twice | ✅ applied, then "No pending migrations" |
| `pnpm db:migrate:check` | ✅ "No difference detected" |
| `pnpm --filter @erp/api test:integration` | ✅ 6/6: live, ready with all dependencies up, schemas and extensions present, 404 as problem+json, security headers, 503 when cache is down |
| `pnpm --filter @erp/worker test:integration` | ✅ 2/2: heartbeat processed, unknown job fails |
| `pnpm test:smoke` | ✅ 10/10: API live/ready, docs off in production, worker ready with heartbeat, web `/healthz`, locale redirect, `/en` and `/ar` at 1280 px and 390 px in Chromium (correct `dir`/`lang`, live status, no horizontal scroll, no page errors) |
| `expo install --check` (both apps) | ✅ "Dependencies are up to date". The check ran offline against Expo's bundled SDK 54 map, so treat it as indicative |
| `pnpm contracts:check` (after commit) | ✅ exit 0 when current. Negative check: editing a DTO description made it exit 1 (drift detected), and it returned to exit 0 after reverting |
| Parent repo `npm test` (profile site) | ✅ 11/11. The existing site is unaffected |

### Not tested / not done

- **CI on GitHub has not run.** The parent README says GitHub Actions is blocked on this account by a billing issue. Every step was run locally instead, as listed above.
- **No mobile device or simulator run.** No iOS simulator or Android emulator is available here. Verified so far: TypeScript, Jest (jest-expo), and production JS bundles via `expo export`. Native builds (EAS or prebuild), Maestro flows and real-device RTL rendering are still to do.
- Native RTL: the apps flip layout with the `direction` style and enable `supportsRTL`. A full native `I18nManager.forceRTL` plus reload on language switch is not implemented yet.
- `prisma migrate diff` only compares the `public` schema. Domain schemas are created by reviewed SQL and checked by the integration test, not by the drift check.
- Not started yet: authentication, RBAC/scopes, tenancy tables, audit, outbox. These are Phase 1.
- No load, security or accessibility scanner runs yet (k6, ZAP, axe). These are Phase 7 targets. Contrast and touch targets are unit-tested.

### Blockers

- None for Phase 0.
- For Phase 1: D-01 (jurisdiction/residency), D-02 (legal entity structure), D-03 (OIDC provider), D-04 (chart of accounts and posting sign-off). See [docs/DECISIONS.md](docs/DECISIONS.md).

### Assumptions

- The ERP lives in `erp/` inside the existing `my-profile-` repository because that is the only repository available. It does not depend on its parent, so it can move as-is.
- Bundle ids `com.example.erp.customer` and `com.example.erp.manager` and the app names are placeholders (D-12).
- All data and credentials are synthetic local-development values.

### Next task (after approval)

Phase 1 kickoff:
1. Produce the detailed ERD and migration review for identity, organization and accounting (docs/DATA.md).
2. Then build the first vertical slice: company, branch and user scope with server-side enforcement, plus cross-tenant isolation tests.
3. Then the audit and outbox tables.
4. Then the chart of accounts, fiscal periods and balanced, immutable journal posting with reversal, plus the tests named in the Phase 1 gate.
