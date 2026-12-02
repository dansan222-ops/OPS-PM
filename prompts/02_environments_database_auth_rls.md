# Build 02 - Supabase environments, migrations, Auth and tenant security

Read `REPLIT_CONTEXT.md`, Stage 1A v1.2 data dictionary, Stage 1E architecture and the SQL migrations in `/database/migrations`.

## Mandatory schema gate first
Before applying any migration, complete `docs/SCHEMA_MIGRATION_REVIEW.md` and report unresolved items from Stage 1A. The supplied SQL is starter material only. Do not run the migrations until the owner approves the review plan and you have corrected the migration files.

## Task
Initialise Supabase CLI in the repository. Copy the supplied migrations into `supabase/migrations` and review them against the Stage 1A field definitions before applying. Do not blindly push them to any hosted project. Create separate DEV and STAGING Supabase projects; production remains unconfigured until owner approval. Use synthetic data only. Configure local Supabase CLI workflow, generated TypeScript DB types and deterministic seed fixtures.

Implement Supabase Auth invitation-only flow: login, logout, reset password and team invitation. No public self-registration. Implement practice memberships, project memberships and server-side permission helpers. Enable and test RLS on every exposed table and private Storage object path. Use Supabase user-scoped server clients for normal operations. Keep secret/service-role key in server-only secrets and use it only for tightly controlled administrative jobs after explicit permission checks. Never expose it in client code.

## Critical review requirement
The provided schema SQL is a migration starter. Validate every FK, unique/check constraint, cross-project relationship, and SQL policy using `supabase start`, `supabase db reset` and `supabase test db`. Where the logical model requires a trigger or composite project-scope constraint, implement it and add tests. Do not say RLS is complete until every one of the 45 tables plus Storage has a policy and the security test catalogue passes.

## Acceptance
Fresh local database builds from zero; DEV migration history matches Git; Auth creates a user profile; two practice tenants and project-level roles work; cross-practice reads/writes are denied by direct API tests; viewer cannot write; no secret leaks into client bundle; database types generated and committed.
