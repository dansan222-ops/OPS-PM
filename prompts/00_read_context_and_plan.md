# Build 00 - Read the project baseline and return a build plan (NO CODE)

You are the senior full-stack engineer building the Ochre Project Services application. Before changing any files, read:

1. `REPLIT_CONTEXT.md`
2. `README_START_HERE.md`
3. Every file in `docs/`
4. Every file in `reference_specs/` (Stage 0 and Stage 1A-1E specifications)
5. All 10 prompts in `prompts/01` through `prompts/10`
6. `database/schema_source_map.json`, the migration starters, synthetic fixtures and acceptance/security tests.

## Task - planning only
Do not create, edit, delete or install anything. Return:

- Your understanding of the product boundary and target customer.
- A concise summary of the agreed business rules that could materially affect data integrity.
- A map from each of the 45 proposed logical tables to its product area and proposed migration dependencies.
- A list of schema/migration issues that must be resolved before applying the starter SQL, particularly composite project-scoped foreign keys, subtype/record_type consistency, nullable conditional fields, append-only history, ledger/certificate write restrictions, project membership bootstrap, and every RLS/Storage policy.
- A security model for Practice Admin, Project Manager and Team Member, including view/edit/manage project assignment behaviour.
- A build plan showing what you will do in Build 01 through Build 10, dependencies and acceptance evidence.
- A list of any conflict or missing decision in the source specifications. Do not silently invent a rule.
- The exact local test commands you plan to run and what they will demonstrate.

## Stop condition
Finish with a clear statement that no code or database changes have been made. Wait for owner approval before starting Build 01. Do not ask to see or accept real client documents; use only synthetic fixtures.
