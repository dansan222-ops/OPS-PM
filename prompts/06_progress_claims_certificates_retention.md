# Build 06 - Monthly progress claims, certification, GST and retention

Read Stage 1A claim/certificate/retention schema and Stage 1B claim/tax/retention rules. Implement the approved Stage 1D Progress Claims page showing current claim plus at least one previous claim (two when available).

## Task
Capture claim number, period, submission date/event, current-period or cumulative-to-date basis, source amount/tax basis/GST, previous comparable cumulative claim, normalised current-period amount, and attachments. Store claim assessment versions separately from certificates. Only the current issued certificate version for each claim contributes to cumulative certified work. Superseded/void versions remain visible but excluded.

Use exact decimal arithmetic. Primary Contract Sum and percentage-certified control basis are ex-GST. Preserve source tax basis and component GST. GST for cumulative-to-date claims is current cumulative GST less prior cumulative GST. Retention rules are configurable by contract: rate, eligibility basis, cap type, cap reference (Original Contract Sum / Current Contract Sum / fixed), withholding trigger, releases manually authorised. For example only, 10% to a 5% cap. On reissue, reverse previous retention withholding and post replacement atomically. Actual payment date is optional and must not be inferred from certificate issue. Forecast line is forecast monthly claims/certification, not actual cash paid.

## Acceptance
Pass GST-01 through GST-03, RND-01, CLAIM-01/02, CERT-01/02, RET-01/02. Check no duplicate retention on reissue, no double count of cumulative claims, percentage can exceed 100% with an exception, and no invented actual payment date.
