# Schema migration review gate - mandatory before applying starter SQL

The migration files in this pack are generated starters derived from the Stage 1A v1.2 logical table catalogue. They are not certified production migrations and were not executed against a live Supabase project during preparation. Replit Agent must review and validate them locally.

## Mandatory reconciliation
1. Confirm every table and field against `reference_specs/Stage_1A_Data_Model_v1.2.docx` and `database/schema_source_map.json`.
2. Confirm nullability. Where the logical data model says `nullable`, preserve nullable even if the prose says a value is required conditionally (for example, completed action fields). Add explicit conditional CHECK constraints or domain-service validation.
3. Confirm every FK target. Add missing FK mappings such as superseded-certificate links and ensure self-referencing reversal constraints are correct.
4. Add composite project/practice-scoped FKs so a child record cannot point to a parent in another project even when both UUIDs are valid. Include documents, events, actions, record relationships, line items, cost forecast references, budget allocations, calendar exceptions and source lines.
5. Enforce `project_records.record_type` matches exactly one subtype row. Enforce one primary head contract per project.
6. Enforce source and evidence immutability. Original uploaded files must never be overwritten. Revisions are new versions.
7. Enforce immutable posted ledgers and issued certificates. Direct browser writes to `contract_adjustments`, `pc_adjustments`, `retention_transactions` and issued certificate versions must be denied. Use narrowly scoped, audited atomic database functions for authorised postings, invoked using the authenticated user's context.
8. Events, audit rows and financial source snapshots are append-only. Corrections are new linked entries.
9. Confirm all tables in exposed schemas have RLS enabled and explicit policies. Test permitted and denied paths for each role, each project membership level, and two separate practices. UI filtering is not security.
10. Confirm `project_memberships` initial-row creation can occur after a project is created, without granting team members the ability to invite/manage other users.
11. Confirm Storage object path structure is validated and the practice/project IDs in the path match the owning project. Bucket is private. No update/delete policy on immutable source objects.
12. Confirm no table is hard-deleted by the UI; use soft archive or controlled retention process unless the owner explicitly approves otherwise.
13. Review deletion behaviour. The starter uses restrictive FKs to prevent accidental cascade deletion of audit and business history. Keep this principle unless a tested, owner-approved lifecycle requires otherwise.
14. Validate `updated_at` handling, version uniqueness, idempotency constraints, status enumerations, amount sign conventions and all configured GST / retention / forecast rules.
15. Confirm generated SQL defaults are valid literals and every default matches the logical schema.

## Local validation commands
- `supabase start`
- `supabase db reset`
- `supabase test db` (after pgTAP tests are authored)
- Generate and commit typed DB definitions using the current Supabase CLI command.
- Run migration-from-empty and migration-upgrade tests.

Do not run `supabase db push` against any hosted project until all schema, RLS, Storage, workflow and calculation tests pass and the owner explicitly approves deployment.
