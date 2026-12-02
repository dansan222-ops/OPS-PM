# Build 07 - Project budget, cost items, commitments and VO look-ahead

Read Stage 1A budget/cost tables and Stage 1B budget/forecast/look-ahead formulas. Use the Stage 1D Ochre Budget & Costs screen.

## Task
Implement immutable original project budget baseline and separate authorised budget revision ledger. Provide categories and flexible cost items for the head contract, consultants, suppliers, authority fees, contingency, client direct and other. One special project cost item represents the head contract and links to the primary contract. External commitments and supplier/consultant invoices are separate. Only approved invoice assessment contributes to recognised actual. Approved invoices draw down their commitment; do not add full commitment plus invoice actual as separate costs. Cost progress updates are physical/service complete and remain distinct from spend ratio.

Implement cost forecast periods by month. A committed forecast row links to exactly one external commitment or the head contract; uncommitted forecast links to neither. Build forecast final cost with no double counting. Implement VO look-ahead scenario selection by submitted/assessed/recommended/custom basis, with margin toggle and residual unposted balance. Scenarios must never post Contract Adjustments, budget revisions, actual costs or EOT determinations.

## Acceptance
Pass BUD-01, COST-01 through COST-03, LOOK-01/02. Verify original budget stays unchanged by VO, authorised budget revision is explicit, commitment drawdown and forecast profile are not double counted, and already-posted VO portions cannot be included again.
