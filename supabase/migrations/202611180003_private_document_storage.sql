-- Private project document bucket and policies. Validate exact path structure with local Supabase tests.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('project-documents','project-documents',false,31457280,array[
  'application/pdf','application/msword','application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'application/vnd.ms-excel','application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  'image/png','image/jpeg'
])
on conflict (id) do update set public=false, file_size_limit=excluded.file_size_limit, allowed_mime_types=excluded.allowed_mime_types;

-- Expected object key: practice/{practice_uuid}/project/{project_uuid}/documents/{document_uuid}/{version}/{safe_filename}
create or replace function private.storage_project_scope(object_name text)
returns table (practice_id uuid, project_id uuid)
language plpgsql
immutable
set search_path = ''
as $$
declare parts text[];
begin
  parts := storage.foldername(object_name);
  if coalesce(array_length(parts,1),0) < 7
     or parts[1] <> 'practice' or parts[3] <> 'project' or parts[5] <> 'documents'
     or parts[2] !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
     or parts[4] !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
  then
    return;
  end if;
  practice_id := parts[2]::uuid;
  project_id := parts[4]::uuid;
  return next;
end;
$$;

create or replace function private.can_access_project_storage(object_name text, can_write boolean default false)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from private.storage_project_scope(object_name) scope
    join public.projects p on p.id = scope.project_id and p.practice_id = scope.practice_id
    where case when can_write then private.can_edit_project(p.id) else private.can_access_project(p.id) end
  );
$$;

revoke all on function private.storage_project_scope(text) from public;
revoke all on function private.can_access_project_storage(text, boolean) from public;
grant execute on function private.storage_project_scope(text) to authenticated;
grant execute on function private.can_access_project_storage(text, boolean) to authenticated;

create policy project_documents_select on storage.objects for select to authenticated
using (bucket_id='project-documents' and private.can_access_project_storage(name,false));

create policy project_documents_insert on storage.objects for insert to authenticated
with check (bucket_id='project-documents' and private.can_access_project_storage(name,true));

-- No object UPDATE or DELETE policy: upload a new immutable version under a new key.
