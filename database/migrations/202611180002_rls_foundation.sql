-- RLS foundation generated from Stage 1A v1.2. Validate in local Supabase before deployment.
create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to authenticated;

create or replace function private.can_access_practice(p_practice_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.practice_memberships pm
    where pm.practice_id = p_practice_id
      and pm.user_id = auth.uid()
      and pm.status = 'active'
  );
$$;

create or replace function private.can_manage_practice(p_practice_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.practice_memberships pm
    where pm.practice_id = p_practice_id
      and pm.user_id = auth.uid()
      and pm.status = 'active'
      and pm.role = 'practice_admin'
  );
$$;

create or replace function private.can_access_project(p_project_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.projects p
    join public.practice_memberships pm
      on pm.practice_id = p.practice_id
     and pm.user_id = auth.uid()
     and pm.status = 'active'
    left join public.project_memberships pr
      on pr.project_id = p.id
     and pr.practice_membership_id = pm.id
    where p.id = p_project_id
      and (pm.role = 'practice_admin' or pr.id is not null)
  );
$$;

create or replace function private.can_edit_project(p_project_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.projects p
    join public.practice_memberships pm
      on pm.practice_id = p.practice_id
     and pm.user_id = auth.uid()
     and pm.status = 'active'
    left join public.project_memberships pr
      on pr.project_id = p.id
     and pr.practice_membership_id = pm.id
    where p.id = p_project_id
      and (
        pm.role = 'practice_admin'
        or (pm.role in ('project_manager','team_member') and pr.access_level in ('edit','manage'))
      )
  );
$$;

create or replace function private.can_access_profile(p_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select p_user_id = auth.uid() or exists (
    select 1
    from public.practice_memberships mine
    join public.practice_memberships theirs on theirs.practice_id = mine.practice_id
    where mine.user_id = auth.uid() and mine.status = 'active'
      and theirs.user_id = p_user_id and theirs.status = 'active'
  );
$$;

revoke all on function private.can_access_practice(uuid) from public;
revoke all on function private.can_manage_practice(uuid) from public;
revoke all on function private.can_access_project(uuid) from public;
revoke all on function private.can_edit_project(uuid) from public;
revoke all on function private.can_access_profile(uuid) from public;
grant execute on function private.can_access_practice(uuid) to authenticated;
grant execute on function private.can_manage_practice(uuid) to authenticated;
grant execute on function private.can_access_project(uuid) to authenticated;
grant execute on function private.can_edit_project(uuid) to authenticated;
grant execute on function private.can_access_profile(uuid) to authenticated;

alter table public.practices enable row level security;
alter table public.user_profiles enable row level security;
alter table public.practice_memberships enable row level security;
alter table public.projects enable row level security;
alter table public.project_memberships enable row level security;
alter table public.project_parties enable row level security;
alter table public.project_records enable row level security;
alter table public.documents enable row level security;
alter table public.record_events enable row level security;
alter table public.process_actions enable row level security;
alter table public.audit_events enable row level security;
alter table public.contracts enable row level security;
alter table public.contract_rules enable row level security;
alter table public.document_extraction_runs enable row level security;
alter table public.document_extraction_fields enable row level security;
alter table public.variations enable row level security;
alter table public.variation_items enable row level security;
alter table public.variation_item_assessments enable row level security;
alter table public.variation_item_decisions enable row level security;
alter table public.contract_adjustments enable row level security;
alter table public.eots enable row level security;
alter table public.eot_assessments enable row level security;
alter table public.eot_determinations enable row level security;
alter table public.pc_adjustments enable row level security;
alter table public.progress_claims enable row level security;
alter table public.claim_assessments enable row level security;
alter table public.payment_certificates enable row level security;
alter table public.retention_transactions enable row level security;
alter table public.project_budgets enable row level security;
alter table public.budget_revisions enable row level security;
alter table public.budget_revision_allocations enable row level security;
alter table public.budget_categories enable row level security;
alter table public.project_cost_items enable row level security;
alter table public.cost_commitments enable row level security;
alter table public.cost_invoices enable row level security;
alter table public.invoice_assessments enable row level security;
alter table public.cost_forecast_periods enable row level security;
alter table public.lookahead_scenarios enable row level security;
alter table public.lookahead_scenario_items enable row level security;
alter table public.programme_milestones enable row level security;
alter table public.record_relationships enable row level security;
alter table public.financial_source_lines enable row level security;
alter table public.cost_progress_updates enable row level security;
alter table public.project_work_calendars enable row level security;
alter table public.project_calendar_exceptions enable row level security;

create policy practices_select_member on public.practices for select to authenticated using (private.can_access_practice(id));
create policy practices_update_admin on public.practices for update to authenticated using (private.can_manage_practice(id)) with check (private.can_manage_practice(id));
create policy user_profiles_select_related on public.user_profiles for select to authenticated using (private.can_access_profile(id));
create policy user_profiles_update_self on public.user_profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid());
create policy practice_memberships_select_member on public.practice_memberships for select to authenticated using (private.can_access_practice(practice_id));
create policy practice_memberships_manage_admin on public.practice_memberships for all to authenticated using (private.can_manage_practice(practice_id)) with check (private.can_manage_practice(practice_id));
create policy projects_select_access on public.projects for select to authenticated using (private.can_access_project(id));
create policy projects_insert_practice_user on public.projects for insert to authenticated with check (private.can_access_practice(practice_id) and exists (select 1 from public.practice_memberships pm where pm.practice_id = projects.practice_id and pm.user_id = auth.uid() and pm.status = 'active' and pm.role in ('practice_admin','project_manager')));
create policy projects_update_edit on public.projects for update to authenticated using (private.can_edit_project(id)) with check (private.can_edit_project(id));
create policy project_memberships_select_project on public.project_memberships for select to authenticated using (private.can_access_project(project_id));
create policy project_memberships_insert_manager on public.project_memberships for insert to authenticated with check (exists (select 1 from public.projects p join public.practice_memberships pm on pm.practice_id=p.practice_id where p.id=project_memberships.project_id and pm.user_id=auth.uid() and pm.status='active' and pm.role in ('practice_admin','project_manager')));
create policy project_memberships_update_admin on public.project_memberships for update to authenticated using (exists (select 1 from public.projects p where p.id=project_memberships.project_id and private.can_manage_practice(p.practice_id))) with check (exists (select 1 from public.projects p where p.id=project_memberships.project_id and private.can_manage_practice(p.practice_id)));
create policy project_parties_select_project on public.project_parties for select to authenticated using (private.can_access_project(project_id));
create policy project_parties_insert_project on public.project_parties for insert to authenticated with check (private.can_edit_project(project_id));
create policy project_parties_update_project on public.project_parties for update to authenticated using (private.can_edit_project(project_id)) with check (private.can_edit_project(project_id));
create policy project_records_select_project on public.project_records for select to authenticated using (private.can_access_project(project_id));
create policy project_records_insert_project on public.project_records for insert to authenticated with check (private.can_edit_project(project_id));
create policy project_records_update_project on public.project_records for update to authenticated using (private.can_edit_project(project_id)) with check (private.can_edit_project(project_id));
create policy documents_select_project on public.documents for select to authenticated using (private.can_access_project(project_id));
create policy documents_insert_project on public.documents for insert to authenticated with check (private.can_edit_project(project_id));
create policy record_events_select_project on public.record_events for select to authenticated using (private.can_access_project(project_id));
create policy record_events_insert_project on public.record_events for insert to authenticated with check (private.can_edit_project(project_id));
create policy process_actions_select_project on public.process_actions for select to authenticated using (private.can_access_project(project_id));
create policy process_actions_insert_project on public.process_actions for insert to authenticated with check (private.can_edit_project(project_id));
create policy process_actions_update_project on public.process_actions for update to authenticated using (private.can_edit_project(project_id)) with check (private.can_edit_project(project_id));
create policy contracts_select_project on public.contracts for select to authenticated using (private.can_access_project(project_id));
create policy contracts_insert_project on public.contracts for insert to authenticated with check (private.can_edit_project(project_id));
create policy contracts_update_project on public.contracts for update to authenticated using (private.can_edit_project(project_id)) with check (private.can_edit_project(project_id));
create policy variations_select_project on public.variations for select to authenticated using (private.can_access_project(project_id));
create policy variations_insert_project on public.variations for insert to authenticated with check (private.can_edit_project(project_id));
create policy variations_update_project on public.variations for update to authenticated using (private.can_edit_project(project_id)) with check (private.can_edit_project(project_id));
create policy eots_select_project on public.eots for select to authenticated using (private.can_access_project(project_id));
create policy eots_insert_project on public.eots for insert to authenticated with check (private.can_edit_project(project_id));
create policy eots_update_project on public.eots for update to authenticated using (private.can_edit_project(project_id)) with check (private.can_edit_project(project_id));
create policy progress_claims_select_project on public.progress_claims for select to authenticated using (private.can_access_project(project_id));
create policy progress_claims_insert_project on public.progress_claims for insert to authenticated with check (private.can_edit_project(project_id));
create policy progress_claims_update_project on public.progress_claims for update to authenticated using (private.can_edit_project(project_id)) with check (private.can_edit_project(project_id));
create policy project_budgets_select_project on public.project_budgets for select to authenticated using (private.can_access_project(project_id));
create policy project_budgets_insert_project on public.project_budgets for insert to authenticated with check (private.can_edit_project(project_id));
create policy project_budgets_update_project on public.project_budgets for update to authenticated using (private.can_edit_project(project_id)) with check (private.can_edit_project(project_id));
create policy budget_categories_select_project on public.budget_categories for select to authenticated using (private.can_access_project(project_id));
create policy budget_categories_insert_project on public.budget_categories for insert to authenticated with check (private.can_edit_project(project_id));
create policy budget_categories_update_project on public.budget_categories for update to authenticated using (private.can_edit_project(project_id)) with check (private.can_edit_project(project_id));
create policy project_cost_items_select_project on public.project_cost_items for select to authenticated using (private.can_access_project(project_id));
create policy project_cost_items_insert_project on public.project_cost_items for insert to authenticated with check (private.can_edit_project(project_id));
create policy project_cost_items_update_project on public.project_cost_items for update to authenticated using (private.can_edit_project(project_id)) with check (private.can_edit_project(project_id));
create policy cost_invoices_select_project on public.cost_invoices for select to authenticated using (private.can_access_project(project_id));
create policy cost_invoices_insert_project on public.cost_invoices for insert to authenticated with check (private.can_edit_project(project_id));
create policy cost_invoices_update_project on public.cost_invoices for update to authenticated using (private.can_edit_project(project_id)) with check (private.can_edit_project(project_id));
create policy lookahead_scenarios_select_project on public.lookahead_scenarios for select to authenticated using (private.can_access_project(project_id));
create policy lookahead_scenarios_insert_project on public.lookahead_scenarios for insert to authenticated with check (private.can_edit_project(project_id));
create policy lookahead_scenarios_update_project on public.lookahead_scenarios for update to authenticated using (private.can_edit_project(project_id)) with check (private.can_edit_project(project_id));
create policy programme_milestones_select_project on public.programme_milestones for select to authenticated using (private.can_access_project(project_id));
create policy programme_milestones_insert_project on public.programme_milestones for insert to authenticated with check (private.can_edit_project(project_id));
create policy programme_milestones_update_project on public.programme_milestones for update to authenticated using (private.can_edit_project(project_id)) with check (private.can_edit_project(project_id));
create policy record_relationships_select_project on public.record_relationships for select to authenticated using (private.can_access_project(project_id));
create policy record_relationships_insert_project on public.record_relationships for insert to authenticated with check (private.can_edit_project(project_id));
create policy financial_source_lines_select_project on public.financial_source_lines for select to authenticated using (private.can_access_project(project_id));
create policy financial_source_lines_insert_project on public.financial_source_lines for insert to authenticated with check (private.can_edit_project(project_id));
create policy cost_progress_updates_select_project on public.cost_progress_updates for select to authenticated using (private.can_access_project(project_id));
create policy cost_progress_updates_insert_project on public.cost_progress_updates for insert to authenticated with check (private.can_edit_project(project_id));
create policy project_work_calendars_select_project on public.project_work_calendars for select to authenticated using (private.can_access_project(project_id));
create policy project_work_calendars_insert_project on public.project_work_calendars for insert to authenticated with check (private.can_edit_project(project_id));
create policy project_work_calendars_update_project on public.project_work_calendars for update to authenticated using (private.can_edit_project(project_id)) with check (private.can_edit_project(project_id));
create policy audit_events_select_practice on public.audit_events for select to authenticated using (private.can_access_practice(practice_id));
create policy audit_events_insert_practice on public.audit_events for insert to authenticated with check (private.can_access_practice(practice_id) and actor_user_id = auth.uid());
create policy contract_rules_select_project on public.contract_rules for select to authenticated using (exists (select 1 from public.contracts c where c.id = contract_rules.contract_id and private.can_access_project(c.project_id)));
create policy contract_rules_insert_project on public.contract_rules for insert to authenticated with check (exists (select 1 from public.contracts c where c.id = contract_rules.contract_id and private.can_access_project(c.project_id)));
create policy contract_rules_update_project on public.contract_rules for update to authenticated using (exists (select 1 from public.contracts c where c.id = contract_rules.contract_id and private.can_access_project(c.project_id))) with check (exists (select 1 from public.contracts c where c.id = contract_rules.contract_id and private.can_access_project(c.project_id)));
create policy document_extraction_runs_select_project on public.document_extraction_runs for select to authenticated using (exists (select 1 from public.documents d where d.id = document_extraction_runs.document_id and private.can_access_project(d.project_id)));
create policy document_extraction_runs_insert_project on public.document_extraction_runs for insert to authenticated with check (exists (select 1 from public.documents d where d.id = document_extraction_runs.document_id and private.can_access_project(d.project_id)));
create policy document_extraction_runs_update_project on public.document_extraction_runs for update to authenticated using (exists (select 1 from public.documents d where d.id = document_extraction_runs.document_id and private.can_access_project(d.project_id))) with check (exists (select 1 from public.documents d where d.id = document_extraction_runs.document_id and private.can_access_project(d.project_id)));
create policy document_extraction_fields_select_project on public.document_extraction_fields for select to authenticated using (exists (select 1 from public.document_extraction_runs r join public.documents d on d.id = r.document_id where r.id = document_extraction_fields.extraction_run_id and private.can_access_project(d.project_id)));
create policy document_extraction_fields_insert_project on public.document_extraction_fields for insert to authenticated with check (exists (select 1 from public.document_extraction_runs r join public.documents d on d.id = r.document_id where r.id = document_extraction_fields.extraction_run_id and private.can_access_project(d.project_id)));
create policy document_extraction_fields_update_project on public.document_extraction_fields for update to authenticated using (exists (select 1 from public.document_extraction_runs r join public.documents d on d.id = r.document_id where r.id = document_extraction_fields.extraction_run_id and private.can_access_project(d.project_id))) with check (exists (select 1 from public.document_extraction_runs r join public.documents d on d.id = r.document_id where r.id = document_extraction_fields.extraction_run_id and private.can_access_project(d.project_id)));
create policy variation_items_select_project on public.variation_items for select to authenticated using (exists (select 1 from public.variations v where v.id = variation_items.variation_id and private.can_access_project(v.project_id)));
create policy variation_items_insert_project on public.variation_items for insert to authenticated with check (exists (select 1 from public.variations v where v.id = variation_items.variation_id and private.can_access_project(v.project_id)));
create policy variation_items_update_project on public.variation_items for update to authenticated using (exists (select 1 from public.variations v where v.id = variation_items.variation_id and private.can_access_project(v.project_id))) with check (exists (select 1 from public.variations v where v.id = variation_items.variation_id and private.can_access_project(v.project_id)));
create policy variation_item_assessments_select_project on public.variation_item_assessments for select to authenticated using (exists (select 1 from public.variation_items i join public.variations v on v.id = i.variation_id where i.id = variation_item_assessments.variation_item_id and private.can_access_project(v.project_id)));
create policy variation_item_assessments_insert_project on public.variation_item_assessments for insert to authenticated with check (exists (select 1 from public.variation_items i join public.variations v on v.id = i.variation_id where i.id = variation_item_assessments.variation_item_id and private.can_access_project(v.project_id)));
create policy variation_item_assessments_update_project on public.variation_item_assessments for update to authenticated using (exists (select 1 from public.variation_items i join public.variations v on v.id = i.variation_id where i.id = variation_item_assessments.variation_item_id and private.can_access_project(v.project_id))) with check (exists (select 1 from public.variation_items i join public.variations v on v.id = i.variation_id where i.id = variation_item_assessments.variation_item_id and private.can_access_project(v.project_id)));
create policy variation_item_decisions_select_project on public.variation_item_decisions for select to authenticated using (exists (select 1 from public.variation_items i join public.variations v on v.id = i.variation_id where i.id = variation_item_decisions.variation_item_id and private.can_access_project(v.project_id)));
create policy variation_item_decisions_insert_project on public.variation_item_decisions for insert to authenticated with check (exists (select 1 from public.variation_items i join public.variations v on v.id = i.variation_id where i.id = variation_item_decisions.variation_item_id and private.can_access_project(v.project_id)));
create policy variation_item_decisions_update_project on public.variation_item_decisions for update to authenticated using (exists (select 1 from public.variation_items i join public.variations v on v.id = i.variation_id where i.id = variation_item_decisions.variation_item_id and private.can_access_project(v.project_id))) with check (exists (select 1 from public.variation_items i join public.variations v on v.id = i.variation_id where i.id = variation_item_decisions.variation_item_id and private.can_access_project(v.project_id)));
create policy contract_adjustments_select_project on public.contract_adjustments for select to authenticated using (exists (select 1 from public.contracts c where c.id = contract_adjustments.contract_id and private.can_access_project(c.project_id)));
create policy eot_assessments_select_project on public.eot_assessments for select to authenticated using (exists (select 1 from public.eots e where e.id = eot_assessments.eot_id and private.can_access_project(e.project_id)));
create policy eot_assessments_insert_project on public.eot_assessments for insert to authenticated with check (exists (select 1 from public.eots e where e.id = eot_assessments.eot_id and private.can_access_project(e.project_id)));
create policy eot_assessments_update_project on public.eot_assessments for update to authenticated using (exists (select 1 from public.eots e where e.id = eot_assessments.eot_id and private.can_access_project(e.project_id))) with check (exists (select 1 from public.eots e where e.id = eot_assessments.eot_id and private.can_access_project(e.project_id)));
create policy eot_determinations_select_project on public.eot_determinations for select to authenticated using (exists (select 1 from public.eots e where e.id = eot_determinations.eot_id and private.can_access_project(e.project_id)));
create policy eot_determinations_insert_project on public.eot_determinations for insert to authenticated with check (exists (select 1 from public.eots e where e.id = eot_determinations.eot_id and private.can_access_project(e.project_id)));
create policy eot_determinations_update_project on public.eot_determinations for update to authenticated using (exists (select 1 from public.eots e where e.id = eot_determinations.eot_id and private.can_access_project(e.project_id))) with check (exists (select 1 from public.eots e where e.id = eot_determinations.eot_id and private.can_access_project(e.project_id)));
create policy pc_adjustments_select_project on public.pc_adjustments for select to authenticated using (exists (select 1 from public.contracts c where c.id = pc_adjustments.contract_id and private.can_access_project(c.project_id)));
create policy claim_assessments_select_project on public.claim_assessments for select to authenticated using (exists (select 1 from public.progress_claims p where p.id = claim_assessments.progress_claim_id and private.can_access_project(p.project_id)));
create policy claim_assessments_insert_project on public.claim_assessments for insert to authenticated with check (exists (select 1 from public.progress_claims p where p.id = claim_assessments.progress_claim_id and private.can_access_project(p.project_id)));
create policy claim_assessments_update_project on public.claim_assessments for update to authenticated using (exists (select 1 from public.progress_claims p where p.id = claim_assessments.progress_claim_id and private.can_access_project(p.project_id))) with check (exists (select 1 from public.progress_claims p where p.id = claim_assessments.progress_claim_id and private.can_access_project(p.project_id)));
create policy payment_certificates_select_project on public.payment_certificates for select to authenticated using (exists (select 1 from public.progress_claims p where p.id = payment_certificates.progress_claim_id and private.can_access_project(p.project_id)));
create policy retention_transactions_select_project on public.retention_transactions for select to authenticated using (exists (select 1 from public.contracts c where c.id = retention_transactions.contract_id and private.can_access_project(c.project_id)));
create policy budget_revisions_select_project on public.budget_revisions for select to authenticated using (exists (select 1 from public.project_budgets b where b.id = budget_revisions.project_budget_id and private.can_access_project(b.project_id)));
create policy budget_revisions_insert_project on public.budget_revisions for insert to authenticated with check (exists (select 1 from public.project_budgets b where b.id = budget_revisions.project_budget_id and private.can_access_project(b.project_id)));
create policy budget_revisions_update_project on public.budget_revisions for update to authenticated using (exists (select 1 from public.project_budgets b where b.id = budget_revisions.project_budget_id and private.can_access_project(b.project_id))) with check (exists (select 1 from public.project_budgets b where b.id = budget_revisions.project_budget_id and private.can_access_project(b.project_id)));
create policy budget_revision_allocations_select_project on public.budget_revision_allocations for select to authenticated using (exists (select 1 from public.budget_revisions r join public.project_budgets b on b.id = r.project_budget_id where r.id = budget_revision_allocations.budget_revision_id and private.can_access_project(b.project_id)));
create policy budget_revision_allocations_insert_project on public.budget_revision_allocations for insert to authenticated with check (exists (select 1 from public.budget_revisions r join public.project_budgets b on b.id = r.project_budget_id where r.id = budget_revision_allocations.budget_revision_id and private.can_access_project(b.project_id)));
create policy budget_revision_allocations_update_project on public.budget_revision_allocations for update to authenticated using (exists (select 1 from public.budget_revisions r join public.project_budgets b on b.id = r.project_budget_id where r.id = budget_revision_allocations.budget_revision_id and private.can_access_project(b.project_id))) with check (exists (select 1 from public.budget_revisions r join public.project_budgets b on b.id = r.project_budget_id where r.id = budget_revision_allocations.budget_revision_id and private.can_access_project(b.project_id)));
create policy cost_commitments_select_project on public.cost_commitments for select to authenticated using (exists (select 1 from public.project_cost_items i where i.id = cost_commitments.project_cost_item_id and private.can_access_project(i.project_id)));
create policy cost_commitments_insert_project on public.cost_commitments for insert to authenticated with check (exists (select 1 from public.project_cost_items i where i.id = cost_commitments.project_cost_item_id and private.can_access_project(i.project_id)));
create policy cost_commitments_update_project on public.cost_commitments for update to authenticated using (exists (select 1 from public.project_cost_items i where i.id = cost_commitments.project_cost_item_id and private.can_access_project(i.project_id))) with check (exists (select 1 from public.project_cost_items i where i.id = cost_commitments.project_cost_item_id and private.can_access_project(i.project_id)));
create policy invoice_assessments_select_project on public.invoice_assessments for select to authenticated using (exists (select 1 from public.cost_invoices i where i.id = invoice_assessments.cost_invoice_id and private.can_access_project(i.project_id)));
create policy invoice_assessments_insert_project on public.invoice_assessments for insert to authenticated with check (exists (select 1 from public.cost_invoices i where i.id = invoice_assessments.cost_invoice_id and private.can_access_project(i.project_id)));
create policy invoice_assessments_update_project on public.invoice_assessments for update to authenticated using (exists (select 1 from public.cost_invoices i where i.id = invoice_assessments.cost_invoice_id and private.can_access_project(i.project_id))) with check (exists (select 1 from public.cost_invoices i where i.id = invoice_assessments.cost_invoice_id and private.can_access_project(i.project_id)));
create policy cost_forecast_periods_select_project on public.cost_forecast_periods for select to authenticated using (exists (select 1 from public.project_cost_items i where i.id = cost_forecast_periods.project_cost_item_id and private.can_access_project(i.project_id)));
create policy cost_forecast_periods_insert_project on public.cost_forecast_periods for insert to authenticated with check (exists (select 1 from public.project_cost_items i where i.id = cost_forecast_periods.project_cost_item_id and private.can_access_project(i.project_id)));
create policy cost_forecast_periods_update_project on public.cost_forecast_periods for update to authenticated using (exists (select 1 from public.project_cost_items i where i.id = cost_forecast_periods.project_cost_item_id and private.can_access_project(i.project_id))) with check (exists (select 1 from public.project_cost_items i where i.id = cost_forecast_periods.project_cost_item_id and private.can_access_project(i.project_id)));
create policy lookahead_scenario_items_select_project on public.lookahead_scenario_items for select to authenticated using (exists (select 1 from public.lookahead_scenarios s where s.id = lookahead_scenario_items.scenario_id and private.can_access_project(s.project_id)));
create policy lookahead_scenario_items_insert_project on public.lookahead_scenario_items for insert to authenticated with check (exists (select 1 from public.lookahead_scenarios s where s.id = lookahead_scenario_items.scenario_id and private.can_access_project(s.project_id)));
create policy lookahead_scenario_items_update_project on public.lookahead_scenario_items for update to authenticated using (exists (select 1 from public.lookahead_scenarios s where s.id = lookahead_scenario_items.scenario_id and private.can_access_project(s.project_id))) with check (exists (select 1 from public.lookahead_scenarios s where s.id = lookahead_scenario_items.scenario_id and private.can_access_project(s.project_id)));
create policy project_calendar_exceptions_select_project on public.project_calendar_exceptions for select to authenticated using (exists (select 1 from public.project_work_calendars c where c.id = project_calendar_exceptions.calendar_id and private.can_access_project(c.project_id)));
create policy project_calendar_exceptions_insert_project on public.project_calendar_exceptions for insert to authenticated with check (exists (select 1 from public.project_work_calendars c where c.id = project_calendar_exceptions.calendar_id and private.can_access_project(c.project_id)));
create policy project_calendar_exceptions_update_project on public.project_calendar_exceptions for update to authenticated using (exists (select 1 from public.project_work_calendars c where c.id = project_calendar_exceptions.calendar_id and private.can_access_project(c.project_id))) with check (exists (select 1 from public.project_work_calendars c where c.id = project_calendar_exceptions.calendar_id and private.can_access_project(c.project_id)));
revoke all on all tables in schema public from anon;
revoke all on all sequences in schema public from anon;
-- Ledger, issued-certificate and retention tables are read-only to ordinary browser clients.
-- Implement audited SECURITY DEFINER posting RPCs with fixed search_path and strict validation in module builds.
-- Do not use service_role in browser code.