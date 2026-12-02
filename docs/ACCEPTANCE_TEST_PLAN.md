# Stage 1F acceptance and release test plan

## Core suite
- Calculation cases: `fixtures/calculation_tests.json` (mirrors Stage 1B IDs GST-01 through AUD-01).
- Security cases: `database/tests/security_acceptance_tests.md`.
- Workflow suite: Stage 1C WF-01 through WF-20, copied into automated tests when each domain module is implemented.
- UX checks: Stage 1D v1.2 acceptance criteria, particularly Project Overview, VO submitted count, prior progress claims, Timeline & Actions, Budget & Costs and Mobile Project Pulse.

## Required test layers
1. Unit: exact decimal helpers, GST normalisation, VO tranche calculation, EOT date calculation, retention cap, claim cumulative normalisation, cost roll-up and look-ahead isolation.
2. Database: migrations from empty state; constraints; transactional posting; idempotency; reversal links; RLS and Storage policies using pgTAP / Supabase test db.
3. Integration: server route to domain service to database; permission checks; atomic rollback; event/action creation.
4. E2E: login, create project, confirm contract, create VO, partial approval, EOT determination, claim/certificate issue and reissue, budget update, action follow-up, mobile status view.
5. Security: direct API tests for tenant and project isolation; secrets scan; object path tests; private response/cache checks.

## Release go/no-go
- All required calculation and workflow tests pass with exact expected values.
- All practices/project access denial tests pass.
- No high/critical security defect remains.
- All 45 table RLS policies and Storage policies are tested; all schema changes are migration-controlled.
- Database and documents restore together from backups.
- Build, lint, TypeScript strict and end-to-end checks pass.
- Production region/provider terms and privacy/data flows reviewed; owner approves production use.
