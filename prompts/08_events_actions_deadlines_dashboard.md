# Build 08 - Timeline, process actions and derived project dashboard

Read Stage 1A record_events/process_actions/project calendars, Stage 1C workflow catalogue and Stage 1D project overview/timeline UX.

## Task
Implement the business event timeline and process-action inbox. Business event records `occurred_on` separately from `recorded_at`, actor, external stakeholder, linked document and notes. Process action keeps internal owner distinct from external response-expected party. Show contractual deadline, internal target, programme date, payment due date or manual-confirmed date distinctly. Due state is derived at display time (overdue / due today / due soon / future / no due date) and not stored as a stale flag. Use confirmed rule and confirmed versioned project calendar for business-day date calculations. Store immutable due-rule snapshot. Late-entered/corrected events may offer controlled recalculation but must preserve the prior due date and reason.

Build project dashboard from authoritative records: original/current Contract Sum, submitted VOs count/value, posted VO total, selected look-ahead scenario exposure, original budget/current authorised budget, actual/committed/forecast, current PC, cumulative certified and percentage, current and previous claims, upcoming/overdue actions and milestone dates. Dashboard values are read-only and link to source records.

## Acceptance
Pass Stage 1C WF-01 through WF-20. Confirm no due event automatically approves VO/EOT or posts a financial/date adjustment; action owner vs external responder clear; project dashboard amounts reconcile to ledgers; no manually editable derived totals.
