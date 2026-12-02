-- Generated initial schema from Stage 1A Data Model v1.2 (45 proposed tables).
-- Review and apply locally with Supabase CLI before any remote deployment.
-- This is a starter migration, not a substitute for the Replit Agent validation steps.
create extension if not exists pgcrypto;
create schema if not exists private;

-- TABLES

create table public.practices (
  "id" uuid primary key default gen_random_uuid(),
  "name" varchar(160) not null,
  "timezone" varchar(64) not null,
  "status" varchar(20) not null,
  "created_at" timestamptz not null default now(),
  "updated_at" timestamptz not null default now(),
  "reminder_window_days" integer not null default 3
);

create table public.user_profiles (
  "id" uuid primary key,
  "email" varchar(254) not null,
  "display_name" varchar(160) not null,
  "status" varchar(20) not null,
  "created_at" timestamptz not null default now(),
  "updated_at" timestamptz not null default now(),
  constraint user_profiles_auth_user_fk foreign key (id) references auth.users(id) on delete cascade
);

create table public.practice_memberships (
  "id" uuid primary key default gen_random_uuid(),
  "practice_id" uuid not null,
  "user_id" uuid not null,
  "role" varchar(30) not null,
  "status" varchar(20) not null,
  "joined_at" timestamptz,
  "created_at" timestamptz not null default now()
);

create table public.projects (
  "id" uuid primary key default gen_random_uuid(),
  "practice_id" uuid not null,
  "project_number" varchar(40) not null,
  "name" varchar(200) not null,
  "description" text,
  "location_text" varchar(240),
  "jurisdiction" varchar(80) not null,
  "timezone" varchar(64) not null,
  "status" varchar(20) not null,
  "created_by" uuid not null,
  "created_at" timestamptz not null default now(),
  "updated_at" timestamptz not null default now()
);

create table public.project_memberships (
  "id" uuid primary key default gen_random_uuid(),
  "project_id" uuid not null,
  "practice_membership_id" uuid not null,
  "access_level" varchar(20) not null,
  "created_at" timestamptz not null default now()
);

create table public.project_parties (
  "id" uuid primary key default gen_random_uuid(),
  "project_id" uuid not null,
  "party_role" varchar(40) not null,
  "organisation_name" varchar(200) not null,
  "contact_name" varchar(160),
  "email" varchar(254),
  "phone" varchar(40),
  "is_active" boolean not null,
  "created_at" timestamptz not null default now()
);

create table public.project_records (
  "id" uuid primary key default gen_random_uuid(),
  "project_id" uuid not null,
  "record_type" varchar(30) not null,
  "reference" varchar(60) not null,
  "title" varchar(240) not null,
  "created_by" uuid not null,
  "created_at" timestamptz not null default now(),
  "archived_at" timestamptz
);

create table public.documents (
  "id" uuid primary key default gen_random_uuid(),
  "project_id" uuid not null,
  "project_record_id" uuid,
  "document_type" varchar(40) not null,
  "file_name" varchar(255) not null,
  "storage_key" text not null,
  "mime_type" varchar(120) not null,
  "size_bytes" bigint not null,
  "sha256_checksum" char(64) not null,
  "version_number" integer not null,
  "uploaded_by" uuid not null,
  "uploaded_at" timestamptz not null default now(),
  "metadata" jsonb
);

create table public.record_events (
  "id" uuid primary key default gen_random_uuid(),
  "project_id" uuid not null,
  "project_record_id" uuid not null,
  "event_type" varchar(50) not null,
  "occurred_on" date not null,
  "occurred_time" time,
  "recorded_at" timestamptz not null default now(),
  "actor_user_id" uuid not null,
  "stakeholder_party_id" uuid,
  "document_id" uuid,
  "notes" text,
  "event_metadata" jsonb,
  "idempotency_key" varchar(120)
);

create table public.process_actions (
  "id" uuid primary key default gen_random_uuid(),
  "project_id" uuid not null,
  "project_record_id" uuid,
  "programme_milestone_id" uuid,
  "source_event_id" uuid,
  "title" varchar(240) not null,
  "action_type" varchar(40) not null,
  "due_date_kind" varchar(24),
  "owner_user_id" uuid,
  "response_expected_from_party_id" uuid,
  "raised_at" timestamptz not null default now(),
  "due_date" date,
  "due_time" time,
  "due_rule_snapshot" jsonb,
  "status" varchar(24) not null,
  "priority" varchar(12) not null,
  "completed_by_user_id" uuid,
  "completed_at" timestamptz,
  "completion_outcome" text,
  "creation_source" varchar(24) not null default 'user_created',
  "created_by" uuid not null,
  "created_at" timestamptz not null default now()
);

create table public.audit_events (
  "id" uuid primary key default gen_random_uuid(),
  "practice_id" uuid not null,
  "project_id" uuid,
  "project_record_id" uuid,
  "entity_table" varchar(80) not null,
  "entity_id" uuid not null,
  "action_type" varchar(30) not null,
  "before_data" jsonb,
  "after_data" jsonb,
  "reason" text,
  "actor_user_id" uuid not null,
  "recorded_at" timestamptz not null default now(),
  "request_id" uuid
);

create table public.contracts (
  "id" uuid primary key default gen_random_uuid(),
  "project_id" uuid not null,
  "project_record_id" uuid not null,
  "contract_type" varchar(20) not null,
  "edition" varchar(80),
  "contract_number" varchar(80),
  "contract_date" date,
  "executed_date" date,
  "site_possession_date" date,
  "original_pc_date" date,
  "original_sum_source_amount" numeric(18,2) not null,
  "original_sum_tax_basis" varchar(16) not null,
  "original_sum_ex_gst" numeric(18,2) not null,
  "original_sum_gst" numeric(18,2) not null,
  "currency" char(3) not null default 'AUD',
  "status" varchar(20) not null,
  "created_at" timestamptz not null default now()
);

create table public.contract_rules (
  "id" uuid primary key default gen_random_uuid(),
  "contract_id" uuid not null,
  "rule_code" varchar(60) not null,
  "version_number" integer not null,
  "rule_value" jsonb not null,
  "unit" varchar(30),
  "calculation_basis" varchar(80),
  "clause_reference" varchar(120),
  "source_document_id" uuid,
  "source_page" integer,
  "confirmation_status" varchar(16) not null,
  "confirmed_by" uuid,
  "confirmed_at" timestamptz,
  "effective_from" date,
  "effective_to" date,
  "created_at" timestamptz not null default now()
);

create table public.document_extraction_runs (
  "id" uuid primary key default gen_random_uuid(),
  "document_id" uuid not null,
  "extraction_type" varchar(40) not null,
  "status" varchar(20) not null,
  "provider_name" varchar(80),
  "model_version" varchar(100),
  "started_at" timestamptz,
  "completed_at" timestamptz,
  "error_message" text,
  "created_by" uuid not null
);

create table public.document_extraction_fields (
  "id" uuid primary key default gen_random_uuid(),
  "extraction_run_id" uuid not null,
  "field_key" varchar(80) not null,
  "extracted_value" jsonb not null,
  "confidence" numeric(5,4),
  "page_number" integer,
  "evidence_text" text,
  "review_status" varchar(16) not null,
  "confirmed_value" jsonb,
  "confirmed_by" uuid,
  "confirmed_at" timestamptz
);

create table public.variations (
  "id" uuid primary key default gen_random_uuid(),
  "project_id" uuid not null,
  "project_record_id" uuid not null,
  "contract_id" uuid not null,
  "submitted_by_party_id" uuid,
  "description" text not null,
  "submitted_total_source_amount" numeric(18,2) not null,
  "submitted_total_tax_basis" varchar(16) not null,
  "submitted_total_ex_gst" numeric(18,2) not null,
  "submitted_total_gst" numeric(18,2) not null,
  "created_at" timestamptz not null default now()
);

create table public.variation_items (
  "id" uuid primary key default gen_random_uuid(),
  "variation_id" uuid not null,
  "line_number" integer not null,
  "description" text not null,
  "quantity" numeric(18,4),
  "unit" varchar(30),
  "rate_ex_gst" numeric(18,4),
  "sign" smallint not null,
  "submitted_source_amount" numeric(18,2) not null,
  "submitted_tax_basis" varchar(16) not null,
  "submitted_amount_ex_gst" numeric(18,2) not null,
  "submitted_gst_amount" numeric(18,2) not null,
  "cost_category" varchar(60),
  "created_at" timestamptz not null default now()
);

create table public.variation_item_assessments (
  "id" uuid primary key default gen_random_uuid(),
  "variation_item_id" uuid not null,
  "version_number" integer not null,
  "assessed_base_amount_ex_gst" numeric(18,2) not null,
  "recommended_base_amount_ex_gst" numeric(18,2),
  "margin_applies" boolean not null,
  "margin_rate_percent" numeric(9,4) not null,
  "assessor_user_id" uuid not null,
  "assessed_at" timestamptz not null,
  "assessment_notes" text,
  "status" varchar(20) not null
);

create table public.variation_item_decisions (
  "id" uuid primary key default gen_random_uuid(),
  "variation_item_id" uuid not null,
  "assessment_id" uuid,
  "decision_type" varchar(24) not null,
  "approved_base_amount_ex_gst" numeric(18,2) not null,
  "margin_applies" boolean not null,
  "margin_rate_percent" numeric(9,4) not null,
  "decision_maker_party_id" uuid,
  "decision_maker_user_id" uuid,
  "decision_at" timestamptz not null,
  "reason" text,
  "record_event_id" uuid not null,
  "created_at" timestamptz not null default now()
);

create table public.contract_adjustments (
  "id" uuid primary key default gen_random_uuid(),
  "contract_id" uuid not null,
  "variation_decision_id" uuid,
  "adjustment_type" varchar(24) not null,
  "base_amount_ex_gst" numeric(18,2) not null,
  "margin_amount_ex_gst" numeric(18,2) not null,
  "adjustment_amount_ex_gst" numeric(18,2) not null,
  "gst_amount" numeric(18,2) not null,
  "trigger_event_id" uuid not null,
  "effective_at" timestamptz not null,
  "reversal_of_adjustment_id" uuid,
  "reason" text,
  "created_by" uuid not null,
  "created_at" timestamptz not null default now(),
  "calculation_snapshot" jsonb not null
);

create table public.eots (
  "id" uuid primary key default gen_random_uuid(),
  "project_id" uuid not null,
  "project_record_id" uuid not null,
  "contract_id" uuid not null,
  "cause" varchar(80) not null,
  "delay_event_date" date,
  "description" text not null,
  "claimed_days" numeric(8,2) not null,
  "claimed_day_basis" varchar(20) not null,
  "associated_cost_flag" boolean not null,
  "claimed_cost_ex_gst" numeric(18,2),
  "created_at" timestamptz not null default now()
);

create table public.eot_assessments (
  "id" uuid primary key default gen_random_uuid(),
  "eot_id" uuid not null,
  "version_number" integer not null,
  "assessed_days" numeric(8,2) not null,
  "recommended_days" numeric(8,2),
  "assessor_user_id" uuid not null,
  "assessed_at" timestamptz not null,
  "notes" text,
  "status" varchar(20) not null
);

create table public.eot_determinations (
  "id" uuid primary key default gen_random_uuid(),
  "eot_id" uuid not null,
  "assessment_id" uuid,
  "outcome" varchar(24) not null,
  "determined_days" numeric(8,2) not null,
  "date_method" varchar(30) not null,
  "override_pc_date" date,
  "decision_at" timestamptz not null,
  "decision_maker_party_id" uuid,
  "decision_maker_user_id" uuid,
  "record_event_id" uuid not null,
  "reason" text,
  "created_at" timestamptz not null default now()
);

create table public.pc_adjustments (
  "id" uuid primary key default gen_random_uuid(),
  "contract_id" uuid not null,
  "eot_determination_id" uuid,
  "days_granted" numeric(8,2) not null,
  "calculation_method" varchar(30) not null,
  "previous_pc_date" date not null,
  "resulting_pc_date" date not null,
  "effective_at" timestamptz not null,
  "record_event_id" uuid not null,
  "confirmed_by" uuid not null,
  "created_at" timestamptz not null default now(),
  "adjustment_type" varchar(24) not null,
  "reversal_of_pc_adjustment_id" uuid,
  "posted_sequence" bigint not null,
  "reason" text,
  "calculation_snapshot" jsonb not null
);

create table public.progress_claims (
  "id" uuid primary key default gen_random_uuid(),
  "project_id" uuid not null,
  "project_record_id" uuid not null,
  "contract_id" uuid not null,
  "claim_number" varchar(60) not null,
  "period_start" date not null,
  "period_end" date not null,
  "claim_basis" varchar(24) not null,
  "source_amount" numeric(18,2) not null,
  "source_tax_basis" varchar(16) not null,
  "submitted_amount_ex_gst" numeric(18,2) not null,
  "submitted_gst_amount" numeric(18,2) not null,
  "normalised_current_period_amount_ex_gst" numeric(18,2) not null,
  "currency" char(3) not null default 'AUD',
  "created_at" timestamptz not null default now()
);

create table public.claim_assessments (
  "id" uuid primary key default gen_random_uuid(),
  "progress_claim_id" uuid not null,
  "version_number" integer not null,
  "assessed_work_value_ex_gst" numeric(18,2) not null,
  "assessed_gst_amount" numeric(18,2) not null,
  "other_deductions_ex_gst" numeric(18,2) not null default 0,
  "assessor_user_id" uuid not null,
  "assessed_at" timestamptz not null,
  "notes" text,
  "status" varchar(20) not null
);

create table public.payment_certificates (
  "id" uuid primary key default gen_random_uuid(),
  "progress_claim_id" uuid not null,
  "certificate_number" varchar(60) not null,
  "version_number" integer not null,
  "status" varchar(20) not null,
  "certified_work_value_ex_gst" numeric(18,2) not null,
  "gst_amount" numeric(18,2) not null,
  "retention_withheld_ex_gst" numeric(18,2) not null,
  "other_deductions_ex_gst" numeric(18,2) not null default 0,
  "net_amount_payable" numeric(18,2) not null,
  "issued_at" timestamptz,
  "payment_due_date" date,
  "actual_payment_date" date,
  "issued_by" uuid,
  "supersedes_certificate_id" uuid,
  "created_at" timestamptz not null default now(),
  "claim_assessment_id" uuid not null,
  "calculation_snapshot" jsonb not null
);

create table public.retention_transactions (
  "id" uuid primary key default gen_random_uuid(),
  "contract_id" uuid not null,
  "payment_certificate_id" uuid,
  "entry_type" varchar(20) not null,
  "signed_amount_ex_gst" numeric(18,2) not null,
  "occurred_at" timestamptz not null default now(),
  "reason" text,
  "record_event_id" uuid,
  "created_by" uuid not null,
  "created_at" timestamptz not null default now(),
  "reverses_transaction_id" uuid,
  "idempotency_key" varchar(120) not null,
  "calculation_snapshot" jsonb not null
);

create table public.project_budgets (
  "id" uuid primary key default gen_random_uuid(),
  "project_id" uuid not null,
  "source_amount" numeric(18,2) not null,
  "source_tax_basis" varchar(16) not null,
  "original_budget_ex_gst" numeric(18,2) not null,
  "gst_amount" numeric(18,2) not null,
  "currency" char(3) not null default 'AUD',
  "baseline_date" date not null,
  "confirmed_by" uuid not null,
  "created_at" timestamptz not null default now()
);

create table public.budget_revisions (
  "id" uuid primary key default gen_random_uuid(),
  "project_budget_id" uuid not null,
  "revision_number" integer not null,
  "change_amount_ex_gst" numeric(18,2) not null,
  "reason" text not null,
  "authority_reference" varchar(120),
  "authorised_by_party_id" uuid,
  "authorised_by_user_id" uuid,
  "authorised_at" timestamptz not null,
  "created_at" timestamptz not null default now()
);

create table public.budget_revision_allocations (
  "id" uuid primary key default gen_random_uuid(),
  "budget_revision_id" uuid not null,
  "project_cost_item_id" uuid not null,
  "allocation_change_ex_gst" numeric(18,2) not null,
  "reason" text,
  "created_at" timestamptz not null default now()
);

create table public.budget_categories (
  "id" uuid primary key default gen_random_uuid(),
  "project_id" uuid not null,
  "category_code" varchar(40) not null,
  "name" varchar(100) not null,
  "category_type" varchar(30) not null,
  "is_system_category" boolean not null,
  "display_order" integer not null,
  "created_at" timestamptz not null default now()
);

create table public.project_cost_items (
  "id" uuid primary key default gen_random_uuid(),
  "project_id" uuid not null,
  "budget_category_id" uuid not null,
  "description" varchar(240) not null,
  "budget_allocation_ex_gst" numeric(18,2) not null,
  "linked_contract_id" uuid,
  "supplier_or_consultant_party_id" uuid,
  "progress_method" varchar(24) not null,
  "status" varchar(20) not null,
  "created_at" timestamptz not null default now(),
  "updated_at" timestamptz not null default now()
);

create table public.cost_commitments (
  "id" uuid primary key default gen_random_uuid(),
  "project_cost_item_id" uuid not null,
  "commitment_reference" varchar(80),
  "description" varchar(240) not null,
  "supplier_party_id" uuid,
  "committed_amount_ex_gst" numeric(18,2) not null,
  "currency" char(3) not null default 'AUD',
  "effective_date" date,
  "status" varchar(20) not null,
  "created_at" timestamptz not null default now()
);

create table public.cost_invoices (
  "id" uuid primary key default gen_random_uuid(),
  "project_id" uuid not null,
  "project_record_id" uuid not null,
  "project_cost_item_id" uuid not null,
  "cost_commitment_id" uuid,
  "invoice_reference" varchar(80) not null,
  "invoice_date" date,
  "supplier_party_id" uuid,
  "source_amount" numeric(18,2) not null,
  "source_tax_basis" varchar(16) not null,
  "submitted_amount_ex_gst" numeric(18,2) not null,
  "submitted_gst_amount" numeric(18,2) not null,
  "currency" char(3) not null default 'AUD',
  "created_at" timestamptz not null default now()
);

create table public.invoice_assessments (
  "id" uuid primary key default gen_random_uuid(),
  "cost_invoice_id" uuid not null,
  "version_number" integer not null,
  "assessed_amount_ex_gst" numeric(18,2) not null,
  "approved_amount_ex_gst" numeric(18,2) not null,
  "gst_amount" numeric(18,2) not null,
  "decision_status" varchar(20) not null,
  "assessor_user_id" uuid not null,
  "assessed_at" timestamptz not null,
  "notes" text,
  "created_at" timestamptz not null default now()
);

create table public.cost_forecast_periods (
  "id" uuid primary key default gen_random_uuid(),
  "project_cost_item_id" uuid not null,
  "forecast_month" date not null,
  "forecast_type" varchar(20) not null,
  "cost_commitment_id" uuid,
  "forecast_amount_ex_gst" numeric(18,2) not null,
  "version_number" integer not null,
  "notes" text,
  "created_by" uuid not null,
  "created_at" timestamptz not null default now(),
  "contract_id" uuid
);

create table public.lookahead_scenarios (
  "id" uuid primary key default gen_random_uuid(),
  "project_id" uuid not null,
  "name" varchar(120) not null,
  "is_default" boolean not null,
  "notes" text,
  "created_by" uuid not null,
  "created_at" timestamptz not null default now(),
  "updated_at" timestamptz not null default now()
);

create table public.lookahead_scenario_items (
  "id" uuid primary key default gen_random_uuid(),
  "scenario_id" uuid not null,
  "variation_item_id" uuid not null,
  "is_included" boolean not null,
  "amount_basis" varchar(20) not null,
  "custom_amount_ex_gst" numeric(18,2),
  "margin_applies" boolean,
  "margin_rate_percent" numeric(9,4),
  "included_amount_ex_gst" numeric(18,2) not null,
  "updated_at" timestamptz not null default now()
);

create table public.programme_milestones (
  "id" uuid primary key default gen_random_uuid(),
  "project_id" uuid not null,
  "milestone_name" varchar(160) not null,
  "milestone_type" varchar(40) not null,
  "baseline_date" date,
  "forecast_date" date,
  "actual_date" date,
  "status" varchar(20) not null,
  "notes" text,
  "created_by" uuid not null,
  "created_at" timestamptz not null default now(),
  "updated_at" timestamptz not null default now()
);

create table public.record_relationships (
  "id" uuid primary key default gen_random_uuid(),
  "project_id" uuid not null,
  "from_project_record_id" uuid not null,
  "to_project_record_id" uuid not null,
  "relationship_type" varchar(40) not null,
  "note" text,
  "created_by" uuid not null,
  "created_at" timestamptz not null default now()
);

create table public.financial_source_lines (
  "id" uuid primary key default gen_random_uuid(),
  "project_id" uuid not null,
  "project_record_id" uuid not null,
  "line_number" integer not null,
  "description" varchar(240) not null,
  "source_amount" numeric(18,2) not null,
  "source_tax_basis" varchar(16) not null,
  "gst_rate_percent" numeric(9,4),
  "amount_ex_gst" numeric(18,2) not null,
  "gst_amount" numeric(18,2) not null,
  "currency" char(3) not null default 'AUD',
  "created_by" uuid not null,
  "created_at" timestamptz not null default now()
);

create table public.cost_progress_updates (
  "id" uuid primary key default gen_random_uuid(),
  "project_id" uuid not null,
  "project_cost_item_id" uuid not null,
  "percentage_complete" numeric(5,2) not null,
  "progress_method" varchar(24) not null,
  "effective_date" date not null,
  "notes" text,
  "created_by" uuid not null,
  "created_at" timestamptz not null default now()
);

create table public.project_work_calendars (
  "id" uuid primary key default gen_random_uuid(),
  "project_id" uuid not null,
  "calendar_name" varchar(120) not null,
  "timezone" varchar(64) not null,
  "jurisdiction" varchar(80) not null,
  "working_weekdays" smallint[] not null default ARRAY[1,2,3,4,5]::smallint[],
  "version_number" integer not null,
  "effective_from" date not null,
  "effective_to" date,
  "is_default" boolean not null default false,
  "confirmation_status" varchar(16) not null,
  "confirmed_by" uuid,
  "confirmed_at" timestamptz,
  "created_by" uuid not null,
  "created_at" timestamptz not null default now(),
  "updated_at" timestamptz not null default now()
);

create table public.project_calendar_exceptions (
  "id" uuid primary key default gen_random_uuid(),
  "calendar_id" uuid not null,
  "exception_date" date not null,
  "exception_type" varchar(30) not null,
  "description" varchar(240) not null,
  "source_reference" text,
  "source_document_id" uuid,
  "confirmation_status" varchar(16) not null,
  "confirmed_by" uuid,
  "confirmed_at" timestamptz,
  "created_by" uuid not null,
  "created_at" timestamptz not null default now(),
  "updated_at" timestamptz not null default now()
);


-- FOREIGN KEYS (added after table creation to avoid dependency-order problems)

alter table public.practice_memberships add constraint fk_practice_memberships_practice_id foreign key (practice_id) references public.practices(id) on delete restrict;
alter table public.practice_memberships add constraint fk_practice_memberships_user_id foreign key (user_id) references public.user_profiles(id) on delete restrict;
alter table public.projects add constraint fk_projects_practice_id foreign key (practice_id) references public.practices(id) on delete restrict;
alter table public.projects add constraint fk_projects_created_by foreign key (created_by) references public.user_profiles(id) on delete restrict;
alter table public.project_memberships add constraint fk_project_memberships_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.project_memberships add constraint fk_project_memberships_practice_membership_id foreign key (practice_membership_id) references public.practice_memberships(id) on delete restrict;
alter table public.project_parties add constraint fk_project_parties_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.project_records add constraint fk_project_records_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.project_records add constraint fk_project_records_created_by foreign key (created_by) references public.user_profiles(id) on delete restrict;
alter table public.documents add constraint fk_documents_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.documents add constraint fk_documents_project_record_id foreign key (project_record_id) references public.project_records(id) on delete restrict;
alter table public.documents add constraint fk_documents_uploaded_by foreign key (uploaded_by) references public.user_profiles(id) on delete restrict;
alter table public.record_events add constraint fk_record_events_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.record_events add constraint fk_record_events_project_record_id foreign key (project_record_id) references public.project_records(id) on delete restrict;
alter table public.record_events add constraint fk_record_events_actor_user_id foreign key (actor_user_id) references public.user_profiles(id) on delete restrict;
alter table public.record_events add constraint fk_record_events_stakeholder_party_id foreign key (stakeholder_party_id) references public.project_parties(id) on delete restrict;
alter table public.record_events add constraint fk_record_events_document_id foreign key (document_id) references public.documents(id) on delete restrict;
alter table public.process_actions add constraint fk_process_actions_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.process_actions add constraint fk_process_actions_project_record_id foreign key (project_record_id) references public.project_records(id) on delete restrict;
alter table public.process_actions add constraint fk_process_actions_programme_milestone_id foreign key (programme_milestone_id) references public.programme_milestones(id) on delete restrict;
alter table public.process_actions add constraint fk_process_actions_source_event_id foreign key (source_event_id) references public.record_events(id) on delete restrict;
alter table public.process_actions add constraint fk_process_actions_response_expected_from_party_id foreign key (response_expected_from_party_id) references public.project_parties(id) on delete restrict;
alter table public.process_actions add constraint fk_process_actions_completed_by_user_id foreign key (completed_by_user_id) references public.user_profiles(id) on delete restrict;
alter table public.process_actions add constraint fk_process_actions_created_by foreign key (created_by) references public.user_profiles(id) on delete restrict;
alter table public.audit_events add constraint fk_audit_events_practice_id foreign key (practice_id) references public.practices(id) on delete restrict;
alter table public.audit_events add constraint fk_audit_events_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.audit_events add constraint fk_audit_events_project_record_id foreign key (project_record_id) references public.project_records(id) on delete restrict;
alter table public.audit_events add constraint fk_audit_events_actor_user_id foreign key (actor_user_id) references public.user_profiles(id) on delete restrict;
alter table public.contracts add constraint fk_contracts_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.contracts add constraint fk_contracts_project_record_id foreign key (project_record_id) references public.project_records(id) on delete restrict;
alter table public.contract_rules add constraint fk_contract_rules_contract_id foreign key (contract_id) references public.contracts(id) on delete restrict;
alter table public.contract_rules add constraint fk_contract_rules_source_document_id foreign key (source_document_id) references public.documents(id) on delete restrict;
alter table public.contract_rules add constraint fk_contract_rules_confirmed_by foreign key (confirmed_by) references public.user_profiles(id) on delete restrict;
alter table public.document_extraction_runs add constraint fk_document_extraction_runs_document_id foreign key (document_id) references public.documents(id) on delete restrict;
alter table public.document_extraction_runs add constraint fk_document_extraction_runs_created_by foreign key (created_by) references public.user_profiles(id) on delete restrict;
alter table public.document_extraction_fields add constraint fk_document_extraction_fields_extraction_run_id foreign key (extraction_run_id) references public.document_extraction_runs(id) on delete restrict;
alter table public.document_extraction_fields add constraint fk_document_extraction_fields_confirmed_by foreign key (confirmed_by) references public.user_profiles(id) on delete restrict;
alter table public.variations add constraint fk_variations_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.variations add constraint fk_variations_project_record_id foreign key (project_record_id) references public.project_records(id) on delete restrict;
alter table public.variations add constraint fk_variations_contract_id foreign key (contract_id) references public.contracts(id) on delete restrict;
alter table public.variations add constraint fk_variations_submitted_by_party_id foreign key (submitted_by_party_id) references public.project_parties(id) on delete restrict;
alter table public.variation_items add constraint fk_variation_items_variation_id foreign key (variation_id) references public.variations(id) on delete restrict;
alter table public.variation_item_assessments add constraint fk_variation_item_assessments_variation_item_id foreign key (variation_item_id) references public.variation_items(id) on delete restrict;
alter table public.variation_item_assessments add constraint fk_variation_item_assessments_assessor_user_id foreign key (assessor_user_id) references public.user_profiles(id) on delete restrict;
alter table public.variation_item_decisions add constraint fk_variation_item_decisions_variation_item_id foreign key (variation_item_id) references public.variation_items(id) on delete restrict;
alter table public.variation_item_decisions add constraint fk_variation_item_decisions_assessment_id foreign key (assessment_id) references public.variation_item_assessments(id) on delete restrict;
alter table public.variation_item_decisions add constraint fk_variation_item_decisions_decision_maker_party_id foreign key (decision_maker_party_id) references public.project_parties(id) on delete restrict;
alter table public.variation_item_decisions add constraint fk_variation_item_decisions_decision_maker_user_id foreign key (decision_maker_user_id) references public.user_profiles(id) on delete restrict;
alter table public.variation_item_decisions add constraint fk_variation_item_decisions_record_event_id foreign key (record_event_id) references public.record_events(id) on delete restrict;
alter table public.contract_adjustments add constraint fk_contract_adjustments_contract_id foreign key (contract_id) references public.contracts(id) on delete restrict;
alter table public.contract_adjustments add constraint fk_contract_adjustments_variation_decision_id foreign key (variation_decision_id) references public.variation_item_decisions(id) on delete restrict;
alter table public.contract_adjustments add constraint fk_contract_adjustments_trigger_event_id foreign key (trigger_event_id) references public.record_events(id) on delete restrict;
alter table public.contract_adjustments add constraint fk_contract_adjustments_reversal_of_adjustment_id foreign key (reversal_of_adjustment_id) references public.contract_adjustments(id) on delete restrict;
alter table public.contract_adjustments add constraint fk_contract_adjustments_created_by foreign key (created_by) references public.user_profiles(id) on delete restrict;
alter table public.eots add constraint fk_eots_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.eots add constraint fk_eots_project_record_id foreign key (project_record_id) references public.project_records(id) on delete restrict;
alter table public.eots add constraint fk_eots_contract_id foreign key (contract_id) references public.contracts(id) on delete restrict;
alter table public.eot_assessments add constraint fk_eot_assessments_eot_id foreign key (eot_id) references public.eots(id) on delete restrict;
alter table public.eot_assessments add constraint fk_eot_assessments_assessor_user_id foreign key (assessor_user_id) references public.user_profiles(id) on delete restrict;
alter table public.eot_determinations add constraint fk_eot_determinations_eot_id foreign key (eot_id) references public.eots(id) on delete restrict;
alter table public.eot_determinations add constraint fk_eot_determinations_assessment_id foreign key (assessment_id) references public.eot_assessments(id) on delete restrict;
alter table public.eot_determinations add constraint fk_eot_determinations_decision_maker_party_id foreign key (decision_maker_party_id) references public.project_parties(id) on delete restrict;
alter table public.eot_determinations add constraint fk_eot_determinations_decision_maker_user_id foreign key (decision_maker_user_id) references public.user_profiles(id) on delete restrict;
alter table public.eot_determinations add constraint fk_eot_determinations_record_event_id foreign key (record_event_id) references public.record_events(id) on delete restrict;
alter table public.pc_adjustments add constraint fk_pc_adjustments_contract_id foreign key (contract_id) references public.contracts(id) on delete restrict;
alter table public.pc_adjustments add constraint fk_pc_adjustments_eot_determination_id foreign key (eot_determination_id) references public.eot_determinations(id) on delete restrict;
alter table public.pc_adjustments add constraint fk_pc_adjustments_record_event_id foreign key (record_event_id) references public.record_events(id) on delete restrict;
alter table public.pc_adjustments add constraint fk_pc_adjustments_confirmed_by foreign key (confirmed_by) references public.user_profiles(id) on delete restrict;
alter table public.pc_adjustments add constraint fk_pc_adjustments_reversal_of_pc_adjustment_id foreign key (reversal_of_pc_adjustment_id) references public.pc_adjustments(id) on delete restrict;
alter table public.progress_claims add constraint fk_progress_claims_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.progress_claims add constraint fk_progress_claims_project_record_id foreign key (project_record_id) references public.project_records(id) on delete restrict;
alter table public.progress_claims add constraint fk_progress_claims_contract_id foreign key (contract_id) references public.contracts(id) on delete restrict;
alter table public.claim_assessments add constraint fk_claim_assessments_progress_claim_id foreign key (progress_claim_id) references public.progress_claims(id) on delete restrict;
alter table public.claim_assessments add constraint fk_claim_assessments_assessor_user_id foreign key (assessor_user_id) references public.user_profiles(id) on delete restrict;
alter table public.payment_certificates add constraint fk_payment_certificates_progress_claim_id foreign key (progress_claim_id) references public.progress_claims(id) on delete restrict;
alter table public.payment_certificates add constraint fk_payment_certificates_issued_by foreign key (issued_by) references public.user_profiles(id) on delete restrict;
alter table public.payment_certificates add constraint fk_payment_certificates_supersedes_certificate_id foreign key (supersedes_certificate_id) references public.payment_certificates(id) on delete restrict;
alter table public.payment_certificates add constraint fk_payment_certificates_claim_assessment_id foreign key (claim_assessment_id) references public.claim_assessments(id) on delete restrict;
alter table public.retention_transactions add constraint fk_retention_transactions_contract_id foreign key (contract_id) references public.contracts(id) on delete restrict;
alter table public.retention_transactions add constraint fk_retention_transactions_payment_certificate_id foreign key (payment_certificate_id) references public.payment_certificates(id) on delete restrict;
alter table public.retention_transactions add constraint fk_retention_transactions_record_event_id foreign key (record_event_id) references public.record_events(id) on delete restrict;
alter table public.retention_transactions add constraint fk_retention_transactions_created_by foreign key (created_by) references public.user_profiles(id) on delete restrict;
alter table public.retention_transactions add constraint fk_retention_transactions_reverses_transaction_id foreign key (reverses_transaction_id) references public.retention_transactions(id) on delete restrict;
alter table public.project_budgets add constraint fk_project_budgets_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.project_budgets add constraint fk_project_budgets_confirmed_by foreign key (confirmed_by) references public.user_profiles(id) on delete restrict;
alter table public.budget_revisions add constraint fk_budget_revisions_project_budget_id foreign key (project_budget_id) references public.project_budgets(id) on delete restrict;
alter table public.budget_revisions add constraint fk_budget_revisions_authorised_by_party_id foreign key (authorised_by_party_id) references public.project_parties(id) on delete restrict;
alter table public.budget_revisions add constraint fk_budget_revisions_authorised_by_user_id foreign key (authorised_by_user_id) references public.user_profiles(id) on delete restrict;
alter table public.budget_revision_allocations add constraint fk_budget_revision_allocations_budget_revision_id foreign key (budget_revision_id) references public.budget_revisions(id) on delete restrict;
alter table public.budget_revision_allocations add constraint fk_budget_revision_allocations_project_cost_item_id foreign key (project_cost_item_id) references public.project_cost_items(id) on delete restrict;
alter table public.budget_categories add constraint fk_budget_categories_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.project_cost_items add constraint fk_project_cost_items_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.project_cost_items add constraint fk_project_cost_items_linked_contract_id foreign key (linked_contract_id) references public.contracts(id) on delete restrict;
alter table public.project_cost_items add constraint fk_project_cost_items_supplier_or_consultant_party_id foreign key (supplier_or_consultant_party_id) references public.project_parties(id) on delete restrict;
alter table public.cost_commitments add constraint fk_cost_commitments_project_cost_item_id foreign key (project_cost_item_id) references public.project_cost_items(id) on delete restrict;
alter table public.cost_commitments add constraint fk_cost_commitments_supplier_party_id foreign key (supplier_party_id) references public.project_parties(id) on delete restrict;
alter table public.cost_invoices add constraint fk_cost_invoices_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.cost_invoices add constraint fk_cost_invoices_project_record_id foreign key (project_record_id) references public.project_records(id) on delete restrict;
alter table public.cost_invoices add constraint fk_cost_invoices_project_cost_item_id foreign key (project_cost_item_id) references public.project_cost_items(id) on delete restrict;
alter table public.cost_invoices add constraint fk_cost_invoices_cost_commitment_id foreign key (cost_commitment_id) references public.cost_commitments(id) on delete restrict;
alter table public.cost_invoices add constraint fk_cost_invoices_supplier_party_id foreign key (supplier_party_id) references public.project_parties(id) on delete restrict;
alter table public.invoice_assessments add constraint fk_invoice_assessments_cost_invoice_id foreign key (cost_invoice_id) references public.cost_invoices(id) on delete restrict;
alter table public.invoice_assessments add constraint fk_invoice_assessments_assessor_user_id foreign key (assessor_user_id) references public.user_profiles(id) on delete restrict;
alter table public.cost_forecast_periods add constraint fk_cost_forecast_periods_project_cost_item_id foreign key (project_cost_item_id) references public.project_cost_items(id) on delete restrict;
alter table public.cost_forecast_periods add constraint fk_cost_forecast_periods_cost_commitment_id foreign key (cost_commitment_id) references public.cost_commitments(id) on delete restrict;
alter table public.cost_forecast_periods add constraint fk_cost_forecast_periods_created_by foreign key (created_by) references public.user_profiles(id) on delete restrict;
alter table public.cost_forecast_periods add constraint fk_cost_forecast_periods_contract_id foreign key (contract_id) references public.contracts(id) on delete restrict;
alter table public.lookahead_scenarios add constraint fk_lookahead_scenarios_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.lookahead_scenarios add constraint fk_lookahead_scenarios_created_by foreign key (created_by) references public.user_profiles(id) on delete restrict;
alter table public.lookahead_scenario_items add constraint fk_lookahead_scenario_items_scenario_id foreign key (scenario_id) references public.lookahead_scenarios(id) on delete restrict;
alter table public.lookahead_scenario_items add constraint fk_lookahead_scenario_items_variation_item_id foreign key (variation_item_id) references public.variation_items(id) on delete restrict;
alter table public.programme_milestones add constraint fk_programme_milestones_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.programme_milestones add constraint fk_programme_milestones_created_by foreign key (created_by) references public.user_profiles(id) on delete restrict;
alter table public.record_relationships add constraint fk_record_relationships_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.record_relationships add constraint fk_record_relationships_from_project_record_id foreign key (from_project_record_id) references public.project_records(id) on delete restrict;
alter table public.record_relationships add constraint fk_record_relationships_to_project_record_id foreign key (to_project_record_id) references public.project_records(id) on delete restrict;
alter table public.record_relationships add constraint fk_record_relationships_created_by foreign key (created_by) references public.user_profiles(id) on delete restrict;
alter table public.financial_source_lines add constraint fk_financial_source_lines_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.financial_source_lines add constraint fk_financial_source_lines_project_record_id foreign key (project_record_id) references public.project_records(id) on delete restrict;
alter table public.financial_source_lines add constraint fk_financial_source_lines_created_by foreign key (created_by) references public.user_profiles(id) on delete restrict;
alter table public.cost_progress_updates add constraint fk_cost_progress_updates_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.cost_progress_updates add constraint fk_cost_progress_updates_project_cost_item_id foreign key (project_cost_item_id) references public.project_cost_items(id) on delete restrict;
alter table public.cost_progress_updates add constraint fk_cost_progress_updates_created_by foreign key (created_by) references public.user_profiles(id) on delete restrict;
alter table public.project_work_calendars add constraint fk_project_work_calendars_project_id foreign key (project_id) references public.projects(id) on delete restrict;
alter table public.project_work_calendars add constraint fk_project_work_calendars_confirmed_by foreign key (confirmed_by) references public.user_profiles(id) on delete restrict;
alter table public.project_work_calendars add constraint fk_project_work_calendars_created_by foreign key (created_by) references public.user_profiles(id) on delete restrict;
alter table public.project_calendar_exceptions add constraint fk_project_calendar_exceptions_calendar_id foreign key (calendar_id) references public.project_work_calendars(id) on delete restrict;
alter table public.project_calendar_exceptions add constraint fk_project_calendar_exceptions_source_document_id foreign key (source_document_id) references public.documents(id) on delete restrict;
alter table public.project_calendar_exceptions add constraint fk_project_calendar_exceptions_confirmed_by foreign key (confirmed_by) references public.user_profiles(id) on delete restrict;
alter table public.project_calendar_exceptions add constraint fk_project_calendar_exceptions_created_by foreign key (created_by) references public.user_profiles(id) on delete restrict;

-- UNIQUE CONSTRAINTS AND INDEXES

create unique index ux_user_profiles_email_lower on public.user_profiles (lower(email));
alter table public.practice_memberships add constraint uq_practice_memberships_practice_user unique (practice_id, user_id);
alter table public.projects add constraint uq_projects_practice_number unique (practice_id, project_number);
alter table public.project_memberships add constraint uq_project_memberships unique (project_id, practice_membership_id);
alter table public.project_records add constraint uq_project_records_ref unique (project_id, record_type, reference);
alter table public.contracts add constraint uq_contracts_project unique (project_id);
alter table public.contracts add constraint uq_contracts_record unique (project_record_id);
alter table public.contract_rules add constraint uq_contract_rules_version unique (contract_id, rule_code, version_number);
alter table public.document_extraction_fields add constraint uq_extraction_fields_key unique (extraction_run_id, field_key);
alter table public.variations add constraint uq_variations_record unique (project_record_id);
alter table public.variation_items add constraint uq_variation_items_line unique (variation_id, line_number);
alter table public.variation_item_assessments add constraint uq_variation_item_assessments_version unique (variation_item_id, version_number);
alter table public.variation_item_decisions add constraint uq_variation_decisions_event unique (record_event_id);
alter table public.contract_adjustments add constraint uq_contract_adjustments_decision unique (variation_decision_id);
alter table public.eots add constraint uq_eots_record unique (project_record_id);
alter table public.eot_assessments add constraint uq_eot_assessments_version unique (eot_id, version_number);
alter table public.eot_determinations add constraint uq_eot_determinations_event unique (record_event_id);
alter table public.pc_adjustments add constraint uq_pc_adjustments_determination unique (eot_determination_id);
alter table public.pc_adjustments add constraint uq_pc_adjustments_reversal unique (reversal_of_pc_adjustment_id);
alter table public.progress_claims add constraint uq_progress_claims_number unique (contract_id, claim_number);
alter table public.progress_claims add constraint uq_progress_claims_record unique (project_record_id);
alter table public.claim_assessments add constraint uq_claim_assessments_version unique (progress_claim_id, version_number);
alter table public.payment_certificates add constraint uq_payment_certificates_version unique (progress_claim_id, version_number);
alter table public.project_budgets add constraint uq_project_budgets_project unique (project_id);
alter table public.budget_revisions add constraint uq_budget_revisions_number unique (project_budget_id, revision_number);
alter table public.budget_revision_allocations add constraint uq_budget_revision_allocations unique (budget_revision_id, project_cost_item_id);
alter table public.budget_categories add constraint uq_budget_categories_code unique (project_id, category_code);
alter table public.cost_invoices add constraint uq_cost_invoices_record unique (project_record_id);
alter table public.invoice_assessments add constraint uq_invoice_assessments_version unique (cost_invoice_id, version_number);
alter table public.lookahead_scenario_items add constraint uq_lookahead_scenario_items unique (scenario_id, variation_item_id);
alter table public.financial_source_lines add constraint uq_financial_source_lines unique (project_record_id, line_number);
alter table public.project_work_calendars add constraint uq_work_calendars_version unique (project_id, calendar_name, version_number);
alter table public.project_calendar_exceptions add constraint uq_calendar_exceptions_date unique (calendar_id, exception_date);
create unique index uq_payment_certificates_current_issued on public.payment_certificates(progress_claim_id) where status = 'issued';
create unique index uq_cost_items_linked_contract on public.project_cost_items(linked_contract_id) where linked_contract_id is not null;
create unique index uq_lookahead_default_per_project on public.lookahead_scenarios(project_id) where is_default = true;
create unique index uq_retention_idempotency_key on public.retention_transactions(idempotency_key);
create unique index uq_project_calendar_confirmed_default_version on public.project_work_calendars(project_id, effective_from) where is_default = true and confirmation_status = 'confirmed';
create index ix_projects_221 on public.projects (practice_id, status);
create index ix_project_memberships_222 on public.project_memberships (practice_membership_id, project_id);
create index ix_project_records_223 on public.project_records (project_id, record_type);
create index ix_documents_224 on public.documents (project_id, project_record_id);
create index ix_record_events_225 on public.record_events (project_record_id, occurred_on, recorded_at);
create index ix_process_actions_226 on public.process_actions (project_id, status, due_date);
create index ix_process_actions_227 on public.process_actions (owner_user_id, status, due_date);
create index ix_audit_events_228 on public.audit_events (practice_id, recorded_at desc);
create index ix_variations_229 on public.variations (contract_id, created_at);
create index ix_variation_items_230 on public.variation_items (variation_id, line_number);
create index ix_contract_adjustments_231 on public.contract_adjustments (contract_id, effective_at);
create index ix_pc_adjustments_232 on public.pc_adjustments (contract_id, posted_sequence);
create index ix_progress_claims_233 on public.progress_claims (contract_id, period_end);
create index ix_payment_certificates_234 on public.payment_certificates (progress_claim_id, status);
create index ix_retention_transactions_235 on public.retention_transactions (contract_id, occurred_at);
create index ix_project_cost_items_236 on public.project_cost_items (project_id, budget_category_id);
create index ix_cost_invoices_237 on public.cost_invoices (project_cost_item_id, invoice_date);
create index ix_cost_forecast_periods_238 on public.cost_forecast_periods (project_cost_item_id, forecast_month);
create index ix_programme_milestones_239 on public.programme_milestones (project_id, forecast_date);
create index ix_project_work_calendars_240 on public.project_work_calendars (project_id, effective_from, effective_to);

-- CHECK CONSTRAINTS / BASIC INVARIANTS

alter table public.practices add constraint ck_practices_1 check (reminder_window_days between 0 and 30);
alter table public.practice_memberships add constraint ck_practice_memberships_1 check (role in ('practice_admin','project_manager','team_member'));
alter table public.practice_memberships add constraint ck_practice_memberships_2 check (status in ('invited','active','suspended','removed'));
alter table public.projects add constraint ck_projects_1 check (status in ('active','on_hold','completed','archived'));
alter table public.project_memberships add constraint ck_project_memberships_1 check (access_level in ('view','edit','manage'));
alter table public.project_records add constraint ck_project_records_1 check (record_type in ('contract','variation','eot','progress_claim','cost_invoice'));
alter table public.process_actions add constraint ck_process_actions_1 check (action_type in ('review','assess','respond','approve','instruct','certify','pay_due','report','follow_up','confirm','other'));
alter table public.process_actions add constraint ck_process_actions_2 check (status in ('not_started','in_progress','awaiting_response','completed','cancelled'));
alter table public.process_actions add constraint ck_process_actions_3 check (priority in ('low','normal','high'));
alter table public.process_actions add constraint ck_process_actions_4 check (creation_source in ('system_generated','user_created','imported'));
alter table public.process_actions add constraint ck_process_actions_5 check ((due_date is null and due_date_kind is null) or (due_date is not null and due_date_kind in ('contractual','internal_target','programme','payment_due','manual_confirmed')));
alter table public.process_actions add constraint ck_process_actions_6 check ((status <> 'completed') or (completed_at is not null and completed_by_user_id is not null));
alter table public.process_actions add constraint ck_process_actions_7 check ((due_date_kind <> 'programme') or programme_milestone_id is not null);
alter table public.contracts add constraint ck_contracts_1 check (contract_type in ('AS4000','AS2124'));
alter table public.contracts add constraint ck_contracts_2 check (original_sum_source_amount >= 0);
alter table public.contracts add constraint ck_contracts_3 check (original_sum_ex_gst >= 0);
alter table public.contracts add constraint ck_contracts_4 check (original_sum_gst >= 0);
alter table public.contract_rules add constraint ck_contract_rules_1 check (confirmation_status in ('suggested','confirmed','rejected','superseded'));
alter table public.document_extraction_runs add constraint ck_document_extraction_runs_1 check (status in ('queued','running','review_required','confirmed','failed','cancelled'));
alter table public.document_extraction_fields add constraint ck_document_extraction_fields_1 check (review_status in ('pending','confirmed','corrected','rejected'));
alter table public.document_extraction_fields add constraint ck_document_extraction_fields_2 check (confidence is null or (confidence >= 0 and confidence <= 1));
alter table public.variation_items add constraint ck_variation_items_1 check (sign in (-1,1));
alter table public.variation_item_assessments add constraint ck_variation_item_assessments_1 check (margin_rate_percent >= 0);
alter table public.variation_item_assessments add constraint ck_variation_item_assessments_2 check (version_number > 0);
alter table public.variation_item_decisions add constraint ck_variation_item_decisions_1 check (decision_type in ('approved','part_approved','rejected','deferred','withdrawn'));
alter table public.variation_item_decisions add constraint ck_variation_item_decisions_2 check (margin_rate_percent >= 0);
alter table public.variation_item_decisions add constraint ck_variation_item_decisions_3 check (approved_base_amount_ex_gst = 0 or decision_type in ('approved','part_approved'));
alter table public.contract_adjustments add constraint ck_contract_adjustments_1 check (adjustment_type in ('variation','reversal','manual_correction'));
alter table public.eots add constraint ck_eots_1 check (claimed_days >= 0);
alter table public.eots add constraint ck_eots_2 check (claimed_day_basis in ('calendar','business','contract_defined','date_override'));
alter table public.eot_assessments add constraint ck_eot_assessments_1 check (assessed_days >= 0);
alter table public.eot_assessments add constraint ck_eot_assessments_2 check (version_number > 0);
alter table public.eot_determinations add constraint ck_eot_determinations_1 check (outcome in ('approved','part_approved','rejected','no_extension','other'));
alter table public.eot_determinations add constraint ck_eot_determinations_2 check (determined_days >= 0);
alter table public.eot_determinations add constraint ck_eot_determinations_3 check (date_method in ('calendar_days','business_days','confirmed_date_override','other_confirmed'));
alter table public.eot_determinations add constraint ck_eot_determinations_4 check ((date_method <> 'confirmed_date_override') or override_pc_date is not null);
alter table public.pc_adjustments add constraint ck_pc_adjustments_1 check (adjustment_type in ('eot_determination','reversal','manual_correction'));
alter table public.pc_adjustments add constraint ck_pc_adjustments_2 check ((adjustment_type = 'eot_determination' and eot_determination_id is not null) or (adjustment_type <> 'eot_determination' and eot_determination_id is null));
alter table public.pc_adjustments add constraint ck_pc_adjustments_3 check ((adjustment_type = 'reversal' and reversal_of_pc_adjustment_id is not null) or (adjustment_type <> 'reversal' and reversal_of_pc_adjustment_id is null));
alter table public.progress_claims add constraint ck_progress_claims_1 check (claim_basis in ('current_period','cumulative_to_date'));
alter table public.progress_claims add constraint ck_progress_claims_2 check (period_end >= period_start);
alter table public.payment_certificates add constraint ck_payment_certificates_1 check (status in ('draft','issued','superseded','void'));
alter table public.payment_certificates add constraint ck_payment_certificates_2 check ((status <> 'issued') or (issued_at is not null and issued_by is not null));
alter table public.retention_transactions add constraint ck_retention_transactions_1 check (entry_type in ('withholding','release','reversal','correction'));
alter table public.budget_categories add constraint ck_budget_categories_1 check (category_type in ('head_contract','consultant','supplier','authority_fee','contingency','client_direct','other'));
alter table public.project_cost_items add constraint ck_project_cost_items_1 check (progress_method in ('percentage','milestone','manual','not_tracked'));
alter table public.project_cost_items add constraint ck_project_cost_items_2 check (status in ('active','closed','archived'));
alter table public.cost_commitments add constraint ck_cost_commitments_1 check (status in ('proposed','active','varied','closed','cancelled'));
alter table public.cost_commitments add constraint ck_cost_commitments_2 check (committed_amount_ex_gst >= 0);
alter table public.invoice_assessments add constraint ck_invoice_assessments_1 check (decision_status in ('pending','approved','part_approved','rejected'));
alter table public.cost_forecast_periods add constraint ck_cost_forecast_periods_1 check (forecast_type in ('committed','uncommitted'));
alter table public.cost_forecast_periods add constraint ck_cost_forecast_periods_2 check ((forecast_type = 'uncommitted' and cost_commitment_id is null and contract_id is null) or (forecast_type = 'committed' and ((cost_commitment_id is not null and contract_id is null) or (cost_commitment_id is null and contract_id is not null))));
alter table public.lookahead_scenario_items add constraint ck_lookahead_scenario_items_1 check (amount_basis in ('submitted','assessed','recommended','custom'));
alter table public.lookahead_scenario_items add constraint ck_lookahead_scenario_items_2 check ((amount_basis = 'custom') = (custom_amount_ex_gst is not null));
alter table public.programme_milestones add constraint ck_programme_milestones_1 check (status in ('not_started','in_progress','complete','at_risk','cancelled'));
alter table public.financial_source_lines add constraint ck_financial_source_lines_1 check (source_tax_basis in ('exclusive','inclusive','no_gst'));
alter table public.cost_progress_updates add constraint ck_cost_progress_updates_1 check (percentage_complete between 0 and 100);
alter table public.project_work_calendars add constraint ck_project_work_calendars_1 check (confirmation_status in ('suggested','confirmed','rejected','superseded'));
alter table public.project_work_calendars add constraint ck_project_work_calendars_2 check (cardinality(working_weekdays) > 0);
alter table public.project_work_calendars add constraint ck_project_work_calendars_3 check (working_weekdays <@ array[1,2,3,4,5,6,7]::smallint[]);
alter table public.project_work_calendars add constraint ck_project_work_calendars_4 check (version_number > 0);
alter table public.project_work_calendars add constraint ck_project_work_calendars_5 check (effective_to is null or effective_to >= effective_from);
alter table public.project_work_calendars add constraint ck_project_work_calendars_6 check ((confirmation_status <> 'confirmed') or (confirmed_by is not null and confirmed_at is not null));
alter table public.project_calendar_exceptions add constraint ck_project_calendar_exceptions_1 check (exception_type in ('public_holiday','project_shutdown','working_day_override'));
alter table public.project_calendar_exceptions add constraint ck_project_calendar_exceptions_2 check (confirmation_status in ('suggested','confirmed','rejected'));
alter table public.project_calendar_exceptions add constraint ck_project_calendar_exceptions_3 check ((confirmation_status <> 'confirmed') or (confirmed_by is not null and confirmed_at is not null));

-- NOTE: project-scoped composite FK checks and subtype-record_type consistency are validated in server domain services and RLS tests;
-- Replit must add database triggers/constraints for any remaining cross-project paths before the schema gate is accepted.
