# Build 10 - Hardening, staging acceptance and controlled production release

Read all Stage 0 / Stage 1A-1E specs and the Stage 1F security test catalogue.

## Task
Run full unit, integration, pgTAP/RLS and Playwright end-to-end suites. Complete cross-practice and project-role tests. Test database migration from empty DB and upgrade from previous migration state. Validate transaction rollback and idempotency. Verify private cache headers, no secret leakage, dependency/security scan, file validations, storage backup/restore and database backup/restore runbook.

Create separate DEV, STAGING and PROD environment checklists. Production region preference: Australian region; Sydney (ap-southeast-2 database/storage and syd1 app functions) is an accepted starting option subject to final provider/plan/subprocessor and data-flow review. Perth-based users can access the Sydney deployment over the internet; do not claim region selection means every processing path is Australia-only. Use synthetic data in Replit and staging. Do not onboard real client data until owner signs the production data-readiness gate.

## Acceptance
All tests pass or documented non-critical exceptions approved; restore test succeeds for database + document objects; no critical/high security issue; production variables/region confirmed; privacy notice, terms and data processing documentation are prepared before commercial onboarding. Report release decision as go/no-go, with evidence.
