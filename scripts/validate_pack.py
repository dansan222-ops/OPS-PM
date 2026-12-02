#!/usr/bin/env python3
"""Structural integrity checks for the Ochre Replit handover pack.

This checks pack completeness and starter-file consistency only. It does not
execute PostgreSQL migrations or certify RLS/Storage policies.
"""
from __future__ import annotations

import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def require(condition: bool, message: str) -> None:
    if not condition:
        raise SystemExit(f"FAIL: {message}")
    print(f"PASS: {message}")

source_map = json.loads((ROOT / "database/schema_source_map.json").read_text())
expected_tables = set(source_map.keys())
require(len(expected_tables) == 45, f"schema source map contains 45 logical tables (found {len(expected_tables)})")

initial = (ROOT / "database/migrations/202611180001_initial_schema.sql").read_text()
created = set(re.findall(r"create\s+table\s+public\.([a-z_][a-z0-9_]*)", initial, re.I))
require(created == expected_tables, f"initial SQL starter table set matches schema map ({len(created)} tables)")

rls = (ROOT / "database/migrations/202611180002_rls_foundation.sql").read_text()
enabled = set(re.findall(r"alter\s+table\s+public\.([a-z_][a-z0-9_]*)\s+enable\s+row\s+level\s+security", rls, re.I))
require(enabled == expected_tables, f"RLS starter enables RLS on all 45 public tables")

policy_tables = set(re.findall(r"create\s+policy\s+[a-z0-9_]+\s+on\s+public\.([a-z_][a-z0-9_]*)", rls, re.I))
require(policy_tables == expected_tables, f"RLS starter contains at least one named policy for every public table ({len(policy_tables)})")

for name in [
    "202611180001_initial_schema.sql",
    "202611180002_rls_foundation.sql",
    "202611180003_private_document_storage.sql",
]:
    a = ROOT / "database/migrations" / name
    b = ROOT / "supabase/migrations" / name
    require(a.is_file() and b.is_file() and a.read_bytes() == b.read_bytes(), f"database and Supabase CLI copies match: {name}")

prompts = [ROOT / "prompts" / f"{n:02d}_{suffix}.md" for n, suffix in [
    (0, "read_context_and_plan"),
    (1, "toolchain_and_ochre_foundation"),
    (2, "environments_database_auth_rls"),
    (3, "projects_parties_contract_setup"),
    (4, "variations_contract_adjustment"),
    (5, "eot_pc_date_workflow"),
    (6, "progress_claims_certificates_retention"),
    (7, "budget_costs_forecast_lookahead"),
    (8, "events_actions_deadlines_dashboard"),
    (9, "documents_export_observability"),
    (10, "hardening_staging_release"),
]]
require(all(p.is_file() for p in prompts), "Build 00 plus Builds 01-10 prompts are present")

refs = [
    "Master_Product_Development_Brief_v1.1.docx",
    "Stage_1A_Data_Model_v1.2.docx",
    "Stage_1B_Business_Logic_Calculation_Specification_v1.0.docx",
    "Stage_1C_Workflow_Process_Architecture_v1.0.docx",
    "Stage_1D_Ochre_Brand_Aligned_UX_Screen_Architecture_v1.2.docx",
    "Stage_1E_Technical_Architecture_v1.0.docx",
    "Ochre-Brand-Specs.pdf",
    "Ochre-Brand-Overview.pdf",
]
require(all((ROOT / "reference_specs" / n).is_file() for n in refs), "Accepted Stage 0-1E specs and Ochre brand references are present")
require((ROOT / "docs/Stage_1F_Replit_Development_Pack_v1.0.docx").is_file() and (ROOT / "docs/Stage_1F_Replit_Development_Pack_v1.0.pdf").is_file(), "Stage 1F owner-facing guide is included in docs/")

for path in [ROOT / ".env.example", ROOT / "config/.env.example"]:
    txt = path.read_text()
    require("SUPABASE_SECRET_KEY=" in txt and "NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=" in txt,
            f"environment example uses non-public key naming: {path.relative_to(ROOT)}")
    require("SUPABASE_SERVICE_ROLE_KEY=" not in txt and "NEXT_PUBLIC_SUPABASE_SECRET_KEY=" not in txt,
            f"environment example does not advertise a browser-exposed service key: {path.relative_to(ROOT)}")

# Ensure no local real .env files are included in the handover folder.
real_envs = [p for p in ROOT.rglob(".env") if p.is_file()]
require(not real_envs, "no real .env credential file is included")

# Verify synthetic calculation fixtures using the independent Decimal checker.
result = subprocess.run(
    [sys.executable, str(ROOT / "scripts/validate_fixtures.py")],
    check=False, capture_output=True, text=True,
)
require(result.returncode == 0, "synthetic calculation fixture checker passes")
print(result.stdout.strip())

print("\nPack checks passed. This is not a substitute for executing migrations, testing RLS/Storage against a local Supabase stack, or production security review.")
