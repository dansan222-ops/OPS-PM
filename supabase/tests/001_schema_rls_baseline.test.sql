-- Structural pgTAP checks for the starter schema. These do not replace tenant-isolation tests.
select plan(5);

select is(
  (select count(*)::integer from pg_class c join pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relkind='r'),
  45,
  'Stage 1A logical model has 45 public tables'
);

select is(
  (select count(*)::integer from pg_class c join pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relkind='r' and c.relrowsecurity),
  45,
  'RLS is enabled on every public table'
);

select is(
  (select count(distinct tablename)::integer from pg_policies where schemaname='public'),
  45,
  'Every public table has at least one RLS policy'
);

select ok(
  not exists (
    select 1 from information_schema.role_table_grants
    where grantee='anon' and table_schema='public'
      and privilege_type in ('SELECT','INSERT','UPDATE','DELETE')
  ),
  'Anonymous role has no direct privileges on public tables'
);

select ok(
  exists (select 1 from storage.buckets where id='project-documents' and public=false)
  and exists (select 1 from pg_policies where schemaname='storage' and tablename='objects' and policyname='project_documents_select')
  and exists (select 1 from pg_policies where schemaname='storage' and tablename='objects' and policyname='project_documents_insert'),
  'Private project document bucket has select and insert policies'
);

select * from finish();
