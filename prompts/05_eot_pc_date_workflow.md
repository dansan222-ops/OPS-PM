# Build 05 - EOT register, determinations and PC Adjustment Ledger

Read Stage 1A EOT/PC tables, Stage 1B EOT rules, Stage 1C EOT workflow/deadlines, and Stage 1D screen layouts.

## Task
Implement delay/EOT records, claimed days, versioned assessments, recommendation, determination, Principal/authorised decision actor, associated cost flag and linked records. Preserve separate event dates for submission, receipt, assessment, recommendation, determination and certificate/notice issue where required.

Calculate a proposed PC date from the current authoritative PC date using only a confirmed contract rule and confirmed project work calendar. Offer calendar days, business days or confirmed-date override. Show previous date, days, method and proposed result before posting. On authorised confirmation, write a single PC adjustment entry, event and audit event atomically. Original PC date remains immutable. Corrections/reversals use new ledger rows and sequenced history; do not rebase history silently. EOT-associated costs are exposure only and do not alter Contract Sum unless a separate eligible VO/contract adjustment is completed.

## Acceptance
Pass EOT-01 and EOT-02; test sequential EOTs from current date, unconfirmed method, missing calendar, date override, correction/reversal, retry idempotency and no contract-sum effect from EOT cost flag alone.
