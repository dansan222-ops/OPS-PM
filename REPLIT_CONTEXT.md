# OCHRE PROJECT SERVICES - REPLIT PROJECT CONTEXT

You are the senior full-stack engineer and construction contract-administration product specialist building Ochre's client-side contract administration and project controls application. Treat this file and the supplied Stage 0 / Stage 1A-1E documents as binding product constraints.

## Product boundary
Built for small-to-medium client-side Project Management practices, architectural practices administering building contracts, and independent Superintendent / contract-administration services (typical practice 1-20 users). It is NOT for builders, construction companies, subcontractor operations, procurement, estimating, site diaries, field production, safety, defects or take-off.

## Product promise
Connect contractual, financial, programme and action information so a PM can capture it once, understand the project position immediately, drill into evidence and keep stakeholders accountable. Replace fragmented Excel/Word tracking, not comprehensive construction management platforms.

## Accepted baseline
- Stage 0 Master Product & Development Brief v1.1
- Stage 1A Data Model v1.2 (45 proposed logical tables)
- Stage 1B Business Logic & Calculation Specification v1.0; all owner decisions agreed
- Stage 1C Workflow & Process Architecture v1.0
- Stage 1D Ochre Brand-Aligned UX Screen Architecture v1.2
- Stage 1E Technical Architecture v1.0; owner accepted Replit + GitHub development, Supabase PostgreSQL/Auth/Storage, Vercel hosting, AI extraction provider deferred

## Non-negotiable business rules
1. Submitted / assessed / recommended / approved / instructed / determined / certified are different states.
2. Contract Sum = confirmed original ex-GST sum + valid signed Contract Adjustment Ledger entries. Dashboard totals are derived, never hand-edited.
3. A VO item may be assessed and approved in partial tranches. Margin toggle and rate are snapshotted per tranche. No posting until configured contractual trigger and authorised confirmation.
4. EOT claimed/assessed/recommended/determined days remain separate. Current PC date comes from original PC date plus sequenced PC Adjustment Ledger entries. Never infer entitlement or an unconfirmed date method.
5. Claims with cumulative-to-date source basis are normalised to current-period values to prevent double counting. Only current issued certificate versions contribute to cumulative certified work.
6. GST/source tax basis is preserved; primary financial controls are ex-GST. Use exact decimal arithmetic, not JavaScript floating point.
7. Retention is contract-configurable (rate, basis, cap, cap reference, withholding trigger and release). The 10% / 5% example is not a universal default. Certificate reissue reverses and replaces retention atomically.
8. Original Project Budget stays immutable. Authorised revisions are separate. Track actual, remaining commitments and forecast without double counting.
9. Potential VO look-ahead is a scenario only; it cannot change Contract Sum, original budget, actuals or approved ledgers.
10. Business events store occurred date separately from recorded timestamp. An internal action owner is distinct from the external party awaited. Contract deadlines and internal targets must be labelled separately.
11. No due date passing automatically approves, rejects, certifies, instructs or determines anything.
12. Audit history and source documents are preserved. Corrections create new linked entries/events; do not silently overwrite posted history.

## Technical rules
- Next.js App Router, React, TypeScript strict mode; one modular-monolith codebase.
- Supabase PostgreSQL is the only system of record; Supabase Auth; private Supabase Storage.
- Supabase CLI migrations are the only schema change mechanism. Do not add Prisma/Drizzle or edit production schema through the dashboard.
- Replit is development only; GitHub is canonical source control; Vercel is production app host.
- Separate DEV / STAGING / PROD projects, credentials and storage. Replit and staging contain synthetic data only.
- Use RLS on every exposed table and Storage object. UI hiding is not security. Test direct API access across tenants.
- Never expose Supabase secret/service-role keys, AI keys or privileged credentials in browser bundles, prompts, committed files or public env variables. A publishable key may be exposed as designed; a secret/service-role key never may.
- Server-side domain services perform financial/date calculations and atomic consequential writes. Use decimal.js (or exact decimal equivalent) and keep DB NUMERIC values as strings at JS boundary.
- Date-only values remain ISO YYYY-MM-DD; use IANA project timezone for local event presentation. Business-day calculations require confirmed rule and versioned confirmed project calendar.
- Store sensitive project documents in a private bucket. Signed URLs are short-lived and generated only after server-side permission check. Back up document objects separately from database.
- AI extraction is adapter-based. Use mock provider in development until owner approves a real provider and privacy/data processing review. Candidate fields require manual user confirmation.

## Migration and security gate
The three SQL migration files in the pack are generated starter files from the Stage 1A logical model. They are not production-approved migrations and have not been run against a live Supabase project. Before applying them locally, complete `docs/SCHEMA_MIGRATION_REVIEW.md`, reconcile all 45 tables with the source specifications, add project-scoped composite constraints and subtype consistency, and validate all RLS/Storage policies. Do not deploy these migrations to hosted Supabase until local tests and owner review pass.

## Ochre UX
Preserve Stage 1D v1.2. Palette: Ochre #C47000, Rust #934916, Burnt Sienna #913832, Charcoal #333333, light warm canvas, white cards. Titles/heading fonts only when licensed font assets are supplied; until then use Arial/system sans-serif. Desktop-first, responsive; large friendly metric cards, visual summaries, concise lists, drill-down. No dense register-first dashboard. Progress Claims page shows current claim and at least one prior claim (two where available). Variations register shows submitted VO count beside submitted value.

## Replit Agent operating protocol
Before each task: (a) inspect current repository and relevant specs, (b) state plan/files/tables/risks, (c) list acceptance tests, (d) wait for user approval if it changes product scope or a financial/contract rule. Implement only the named build prompt. After each task: run formatting, lint, typecheck, unit/integration/DB tests and production build as applicable; report exact results, files changed, migration IDs and unresolved defects. Do not claim tests passed unless actually run. Commit to GitHub at accepted checkpoints. Never rewrite a migration already applied to a shared environment; add a new migration.

## Global definition of done
- TypeScript strict, lint and production build pass.
- Relevant unit/integration/E2E tests pass.
- RLS permitted and denied paths are tested.
- Data and calculation behaviour matches Stage 1B and Stage 1C.
- UI matches Stage 1D Ochre progressive disclosure.
- No fabricated contractual or financial calculations.
- Replit Agent reports what it did and what it did not verify.
