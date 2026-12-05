-- Two lookups that scanned whole tables (docs/database/AUDIT.md, with measurements):
--   a customer's vehicles, and a part's latest stock movements across all branches.
-- Prisma runs migrations in a transaction, so these are ordinary (not CONCURRENTLY) builds:
-- writes to each table wait while its index is built. Roll back with DROP INDEX.
CREATE INDEX "vehicle_company_id_customer_id_idx" ON "crm"."vehicle" ("company_id", "customer_id");
CREATE INDEX "stock_movement_part_id_created_at_idx" ON "inventory"."stock_movement" ("part_id", "created_at" DESC);
