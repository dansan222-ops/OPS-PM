# Replit pack contents and start sequence

## Start files
- `REPLIT_CONTEXT.md` - persistent project instructions to keep at repository root.
- `prompts/00_read_context_and_plan.md` - paste first; planning only, no code.
- `prompts/01` to `prompts/10` - sequenced implementation tasks. Submit one at a time.
- `README_START_HERE.md` - quick setup, guardrails and sequence.
- `Stage_1F_Replit_Development_Pack_v1.0.docx` / `.pdf` - owner-facing handover guide.

## Technical artifacts
- `database/schema_source_map.json` - 45-table logical field catalogue extracted from Stage 1A v1.2.
- `database/migrations/` - generated initial PostgreSQL schema, RLS foundation and private document Storage policy starters.
- `supabase/migrations/` - identical starter files in Supabase CLI's expected directory structure.
- `supabase/config.toml` and `supabase/seed.sql` - local development starting configuration / seed notes.
- `config/.env.example` and root `.env.example` - variable names only; no secrets.

## Synthetic test material
- `fixtures/projects.json` - two synthetic practices; AS4000 and AS2124 example projects; synthetic users/parties; sample VO items, claims, retention, budget and actions.
- `fixtures/calculation_tests.json` - Stage 1B calculation cases with expected results.
- `database/tests/security_acceptance_tests.md` - tenancy, project access, document storage, ledger and release tests.
- `docs/ACCEPTANCE_TEST_PLAN.md` - unit, DB, integration, end-to-end and release acceptance layers.

## Reference specifications
`reference_specs/` includes the owner-approved Stage 0 and Stage 1A-1E documents so Replit Agent can use the full source material instead of relying on this condensed summary.

## Recommended first session
1. Extract the ZIP or clone the private GitHub repository.
2. Run `python scripts/validate_pack.py` and `python scripts/validate_fixtures.py`.
3. Import the repository into Replit.
4. Run Build 00 in planning-only mode and review its report before approving Build 01.

## Recommended local-first loop
1. Build UI shell and components with mock data.
2. Bring up local Supabase; inspect and validate migrations.
3. Generate synthetic test identities through Supabase Auth (not direct inserts into `auth.users`).
4. Verify tenant/project isolation before adding detailed contract modules.
5. Implement one workflow module at a time and run its calculation/workflow tests.
6. Connect dashboards only to authoritative records and derived queries.
7. Use staging synthetic data for release rehearsal.
8. Owner approves any production configuration or use of actual project documents.
