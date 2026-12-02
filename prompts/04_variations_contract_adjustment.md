# Build 04 - Variation register, item assessments and Contract Sum ledger

Read Stage 1A variation/contract_adjustment tables, all Stage 1B VO formulas/decision gates and Stage 1C variation event workflow. Preserve Stage 1D v1.2 register and detail layouts.

## Task
Implement VO register with total count submitted-to-date and submitted value. Each VO can contain multiple unrelated items. Preserve original source submission values and document. Add versioned assessment per item; separate recommendation, decision tranches, Principal approval, instruction and Contract Sum adjustment trigger events. Add per-item/per-tranche margin toggle and rate. Partial approvals must leave unapproved residual amounts visible.

Implement a server-side decimal calculation service using decimal.js (or equivalent) and database atomic posting operation. Current Contract Sum = confirmed original ex-GST sum + valid signed Contract Adjustment Ledger entries. Apply margin only to the approved base tranche when enabled. Do not post until configured per-contract trigger event is recorded and authorised user confirms. Use idempotency; a decision posts at most once. Correction/reversal is a new signed ledger row, never an edit to a posted row. Look-ahead residuals must not be counted as approved adjustments.

## Acceptance
Pass VO-01 through VO-07 and AUD-01; test negative omission, margin off/on, partial approvals, trigger absent, retried posting, revised assessment after a posted decision and audit history. Verify submitted VO count counts VO header records (not item lines) and excludes duplicate document versions.
