# Owner decisions and gates

## Confirmed
- Replit + GitHub for development/source control; Supabase + Vercel for production stack.
- Australian production region acceptable if service choice is not tied to Perth-only location. Starting preference remains Sydney `ap-southeast-2` and Vercel `syd1`; verify exact region, services and subprocessors at account creation.
- AI extraction provider remains undecided; begin with mock adapter and synthetic PDFs. Choose provider only after privacy, retention, model training, data location and subprocessor review.
- No real client data in Replit. Use synthetic data only.
- No builder/construction-company functions or external client portal in MVP.
- Accepted Ochre palette and Stage 1D UX v1.2.

## Still needs a production-time decision
- Exact Supabase/Vercel plan tier and contract terms.
- Domain name and transactional email/SMTP provider.
- Final support/data processing/subprocessor review and data-processing agreement.
- Document backup destination in an independent Australian-region storage account and restore frequency.
- Actual AI provider for contract PDF candidate extraction.
- Licensed Ardela Edge X01 and Prompt font files if the brand owner wants those fonts embedded in production. Until supplied, use Arial/system sans-serif.

## No-go conditions
Do not connect production data until RLS and Storage access tests pass; database and object restore tests are completed; private cache policy verified; secret scan clean; privacy and customer terms ready; production region and data flows reviewed; and owner signs off.
