"""Validate arithmetic in the synthetic Ochre sample projects. No network access."""
from decimal import Decimal, ROUND_HALF_UP
from datetime import date, timedelta
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
fx = json.loads((ROOT / "fixtures" / "projects.json").read_text())
D = Decimal

assert len(fx["practices"]) == 2
p = fx["practices"][0]
project = p["projects"][0]
vo = project["variations"]
submitted = sum(D(i["submitted"]) for i in vo["items"])
assert submitted == D(vo["submitted_total_ex_gst"]) == D("65000.00")
posted = sum(D(i["posted_adjustment"]) for i in vo["items"])
assert posted == D(vo["expected_posted_adjustments_ex_gst"]) == D("44500.00")
current_sum = D(project["original_contract_sum_ex_gst"]) + posted
assert current_sum == D(vo["expected_current_contract_sum_ex_gst"]) == D("8044500.00")

lookahead = project["pending_lookahead_item"]
assert D(lookahead["assessed_base_ex_gst"]) * (D("1") + D(lookahead["margin_rate_percent"]) / D("100")) == D(lookahead["potential_exposure_ex_gst"])
assert current_sum + D(lookahead["potential_exposure_ex_gst"]) == D(lookahead["scenario_contract_sum_ex_gst"])
assert D(lookahead["approved_contract_sum_remains"]) == current_sum

claims = project["claims"]
assert D(claims["claim_2_cumulative_ex_gst"]) - D(claims["claim_1_cumulative_ex_gst"]) == D(claims["claim_2_current_period_ex_gst"])
assert D(claims["claim_2_cumulative_gst"]) - D(claims["claim_1_cumulative_gst"]) == D(claims["claim_2_current_period_gst"])
certified = sum(D(x) for x in claims["current_issued_certificates_ex_gst"])
assert certified == D(claims["cumulative_certified_ex_gst"])
percent = (certified / current_sum * D("100")).quantize(D("0.0001"), rounding=ROUND_HALF_UP)
assert percent == D(claims["percentage_certified"])

ret = project["retention_test"]
cap = D(ret["current_contract_sum_ex_gst"]) * D(ret["cap_rate_percent"]) / D("100")
remaining_cap = cap - D(ret["prior_held_ex_gst"])
withheld = min(D(ret["eligible_certificate_value_ex_gst"]) * D(ret["retention_rate_percent"]) / D("100"), remaining_cap)
assert cap == D(ret["cap_amount_ex_gst"])
assert withheld == D(ret["retention_withheld_ex_gst"])
assert D(ret["prior_held_ex_gst"]) + withheld == D(ret["new_held_balance"])
assert D(ret["eligible_certificate_value_ex_gst"]) + D(ret["certificate_gst"]) - withheld == D(ret["net_payable"])

budget = D(project["original_project_budget_ex_gst"]) + D(project["authorised_budget_revision_ex_gst"])
assert budget == D("9800000.00")
assert D(project["original_project_budget_ex_gst"]) == D("10000000.00")

ext = project["external_cost_test"]
assert D(ext["consultant_commitment_ex_gst"]) - D(ext["approved_invoice_actual_ex_gst"]) == D(ext["remaining_commitment_ex_gst"])

# Calendar-day example uses the agreed 10-day result; the contract start/counting rule must still be confirmed.
assert (date(2027, 9, 30) + timedelta(days=10)).isoformat() == "2027-10-10"
print("Synthetic fixture checks passed: VO, look-ahead, claims, certificates, retention, budget, commitment and EOT date example.")
