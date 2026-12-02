# Ochre Replit Development Pack v1.0

This is the controlled handover for building the Ochre Project Services application with Replit Agent. It contains product guardrails, one read-only planning prompt plus 10 sequential build prompts, a 45-table schema migration starter, an RLS foundation, private Storage policy starter, synthetic project fixtures and acceptance/security tests.

## Start here
1. Read `REPLIT_CONTEXT.md` and `docs/PRODUCT_BASELINE.md`.
2. Create a private GitHub repository for the application.
3. Create a Replit App by importing the GitHub repository (or upload this ZIP, then connect GitHub).
4. Put `REPLIT_CONTEXT.md` in the repository root and ask Replit Agent to read it before doing any work.
5. Paste `prompts/00_read_context_and_plan.md` first. It is planning-only and must not change code. Review its findings.
6. Do not supply real project documents, client names, live VO/claim/invoice data or production credentials to Replit. Use only fixtures in `fixtures/`.
7. After the owner approves the Build 00 plan, paste `prompts/01_toolchain_and_ochre_foundation.md`. Proceed one prompt at a time through Build 10.

## Important migration caution
`database/migrations/202611180001_initial_schema.sql` is generated from the Stage 1A v1.2 logical field catalogue; `0002_rls_foundation.sql` is an initial policy foundation; `0003_private_document_storage.sql` is a Storage policy starter. They are deliberately labelled starters. Replit must complete `docs/SCHEMA_MIGRATION_REVIEW.md`, inspect, test and reconcile them against all source specs before running `supabase db reset` locally. The RLS migration is a policy starter, not a certified security implementation. Replit must finish project-scoped composite constraints, first-project membership bootstrap, append-only event/document rules, read-only ledger/certificate rules, RPC-only posting and all negative tenant-isolation tests before it is accepted. Do not deploy the starter migrations to a hosted project without local tests and owner review.

## Agreed architecture
- Replit Agent: development workspace only
- GitHub: canonical source repository
- Next.js App Router + React + TypeScript: web application
- Supabase PostgreSQL: one system of record
- Supabase Auth: invitation-only practice users
- Supabase private Storage: source project documents
- Vercel: production web hosting
- Australian deployment preference: choose an available Australian region. Sydney `ap-southeast-2` for Supabase and `syd1` for Vercel functions are the recommended starting configuration, not a Perth-specific requirement. Perth-based users can use the same deployment. Verify exact plan, service coverage, subprocessors and data flows; region selection does not mean every data flow or support process is Australia-only.

## Build sequence
01 Toolchain and Ochre foundation
02 Environments, migrations, Auth and RLS
03 Projects, parties and contract setup
04 Variations and Contract Sum adjustments
05 EOTs and PC date
06 Progress claims, certificates and retention
07 Budget, costs, forecast and VO look-ahead
08 Events, actions, deadlines and dashboard
09 Documents, exports and observability
10 Hardening, staging and controlled release

## Owner decisions already confirmed
Contract Sum display ex-GST as primary; VO trigger configured per contract; margin per approved tranche; retention cap based on Original Contract Sum / Current Contract Sum / fixed amount as confirmed; retention release manually authorised in MVP; EOT date method requires confirmed contract rule or date override; forecast line refers to monthly claims/certification, not paid cash; budget controls ex-GST; physical progress separate from spend.

## Do not onboard production information until
- RLS and storage path tests pass;
- actual hosting plan/region/subprocessors have been reviewed;
- separate database and object backups plus restore drill are complete;
- privacy notice, terms and data-processing arrangements are prepared;
- app, database and workflows pass the production readiness gate.
