# Security and tenant-isolation acceptance tests

Run these against local Supabase and the staging project before any production data is loaded. Use at least two practices, two users per practice, and one user with no project assignment.

## Identity and tenancy
1. Anonymous user cannot read or write any practice or project data.
2. Practice Alpha user cannot enumerate or read Practice Beta projects, records, contacts, documents, actions, budget lines, ledgers or dashboard views through UI, REST, RPC or direct API calls.
3. Practice Beta cannot infer the existence of Alpha records through error messages, counts, UUID guesses or storage object paths.
4. A member of a practice without a project_memberships row cannot access that project unless the person is practice_admin.
5. `view` access can read but cannot create/update/delete operational records.
6. `edit` access can create/update permitted project records but cannot manage practice members or change practice settings.
7. Only practice_admin can invite/remove practice members and change practice-level settings.
8. A removed/suspended practice membership immediately loses access on the next request.

## Storage and documents
9. Project document bucket is private; no public URL can retrieve objects.
10. Signed download URL is issued only after current project access check and expires within the configured short duration.
11. A user from another practice cannot read, upload, overwrite, move or delete an object by guessing its storage key.
12. Upload validation checks file extension, MIME type, signature, size and project path. Executable HTML/script uploads are rejected or quarantined.
13. Original document bytes are never overwritten; a new upload creates a new immutable metadata/version record.
14. Logs do not include document bodies, passwords, access tokens, private signed URLs or client financial information.

## Ledger and audit protection
15. Direct browser insert/update/delete of Contract Adjustment Ledger, PC Adjustment Ledger, Retention Ledger, issued certificates and append-only business events is denied where the workflow requires an atomic server/RPC operation.
16. A valid server-side posting command writes the event, ledger entry, calculation snapshot and audit event atomically. Failure at any step rolls back all writes.
17. Replaying the same idempotency key creates no duplicate ledger entry.
18. A user cannot alter a posted ledger row or issued certificate snapshot; corrections are new linked entries.
19. `service_role` / Supabase secret key is absent from client bundles, public environment variables, source control and Replit prompt text.
20. SQL helper functions use a fixed search_path, minimum grants and a documented execution model.

## Data-flow and operational controls
21. Development and staging use synthetic records and separate Supabase projects / credentials from production.
22. Replit receives no executed client contracts, live claims, invoices, correspondence or client-identifying records.
23. Production server responses containing project data are private / no-store and are not shared-cacheable.
24. Backup and restore test restores both database records and private file objects, not metadata alone.
25. A change to an RLS policy is accompanied by permitted-user and denied-user regression tests.

**Release gate:** all tests pass. No unresolved critical/high security finding is accepted for production onboarding.
