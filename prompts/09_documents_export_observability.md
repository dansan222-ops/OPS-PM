# Build 09 - Document repository, controlled exports and operational visibility

Read Stage 1A documents/extraction records, Stage 1E private storage, backup, privacy and monitoring rules, and Stage 1D document screen.

## Task
Complete secure project document repository: private bucket only, immutable original object, checksum, file metadata, project and optional record link, version, safe preview/download with short-lived signed URLs. Ensure storage object policies match exact key convention and cannot be bypassed by guessed path. Provide basic CSV/PDF exports of project registers and status summary only where permissions permit. Do not build full CDE/document-control workflows or automatic formal notice issuance.

Add logs for exceptions and posting failures but never log contract text, document bodies, signed URLs, access tokens, passwords or sensitive financial payloads. Add health checks and error reporting with scrubbed metadata. AI provider remains mock adapter until owner separately selects a vendor after privacy/data-processing review.

## Acceptance
Security storage tests pass; document versioning works; export matches filtered source records and includes export timestamp; no public document URL; AI candidate data never bypasses human confirmation.
