create extension if not exists pgcrypto;

create table public.departments (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  created_at timestamptz not null default now()
);

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  department_id uuid not null references public.departments(id),
  employee_id text not null,
  full_name text not null,
  email text not null,
  status text not null default 'active' check (status in ('active','suspended')),
  is_super_admin boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (department_id, employee_id),
  unique (department_id, email)
);

create table public.permissions (
  key text primary key,
  description text not null
);

insert into public.permissions(key, description) values
 ('dashboard.view','View department dashboard'),
 ('documents.view','View shared documents'),
 ('documents.upload','Upload documents'),
 ('documents.edit','Edit document metadata'),
 ('documents.delete','Delete documents'),
 ('discussions.view','View discussions'),
 ('discussions.create','Create discussions'),
 ('discussions.reply','Reply to discussions'),
 ('discussions.moderate','Pin or moderate discussions'),
 ('users.view','View department employees'),
 ('users.create','Create employee accounts'),
 ('users.edit','Edit employee profiles and permissions'),
 ('users.suspend','Suspend employee access'),
 ('audit.view','View activity audit log')
on conflict (key) do nothing;

create table public.profile_permissions (
  profile_id uuid not null references public.profiles(id) on delete cascade,
  permission_key text not null references public.permissions(key) on delete cascade,
  granted_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  primary key(profile_id, permission_key)
);

create table public.documents (
  id uuid primary key default gen_random_uuid(),
  department_id uuid not null references public.departments(id),
  title text not null,
  category text not null,
  file_type text not null,
  description text not null default '',
  storage_path text not null,
  original_file_name text not null,
  uploaded_by uuid not null references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.discussions (
  id uuid primary key default gen_random_uuid(),
  department_id uuid not null references public.departments(id),
  title text not null,
  category text not null default 'General',
  content text not null,
  author_id uuid not null references public.profiles(id),
  is_pinned boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.discussion_replies (
  id uuid primary key default gen_random_uuid(),
  discussion_id uuid not null references public.discussions(id) on delete cascade,
  author_id uuid not null references public.profiles(id),
  content text not null,
  created_at timestamptz not null default now()
);

create table public.audit_logs (
  id bigint generated always as identity primary key,
  department_id uuid not null references public.departments(id),
  actor_id uuid references public.profiles(id) on delete set null,
  action text not null,
  target_type text,
  target_id text,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index documents_department_created_idx on public.documents(department_id, created_at desc);
create index discussions_department_created_idx on public.discussions(department_id, created_at desc);
create index replies_discussion_created_idx on public.discussion_replies(discussion_id, created_at);
create index audit_department_created_idx on public.audit_logs(department_id, created_at desc);

create or replace function public.current_department_id()
returns uuid language sql stable security definer
set search_path = public
as $$
  select department_id from public.profiles
  where id = auth.uid() and status = 'active'
$$;

create or replace function public.is_super_admin()
returns boolean language sql stable security definer
set search_path = public
as $$
  select coalesce((select is_super_admin from public.profiles
    where id = auth.uid() and status = 'active'), false)
$$;

create or replace function public.has_permission(permission_name text)
returns boolean language sql stable security definer
set search_path = public
as $$
  select public.is_super_admin() or exists (
    select 1 from public.profiles p
    join public.profile_permissions pp on pp.profile_id = p.id
    where p.id = auth.uid()
      and p.status = 'active'
      and p.department_id = public.current_department_id()
      and pp.permission_key = permission_name
  )
$$;

alter table public.departments enable row level security;
alter table public.profiles enable row level security;
alter table public.permissions enable row level security;
alter table public.profile_permissions enable row level security;
alter table public.documents enable row level security;
alter table public.discussions enable row level security;
alter table public.discussion_replies enable row level security;
alter table public.audit_logs enable row level security;

create policy "active users read own department" on public.departments
for select to authenticated using (id = public.current_department_id());

create policy "users read department profiles" on public.profiles
for select to authenticated
using (
  id = auth.uid()
  or (
    department_id = public.current_department_id()
    and public.has_permission('users.view')
  )
);

-- Prevent authenticated clients from changing account ownership or privilege fields.
-- Admin API operations use the service role and remain able to suspend/manage accounts.
create or replace function public.guard_profile_security_fields()
returns trigger
language plpgsql
security definer
set search_path = public
as $function$
begin
  if auth.role() = 'authenticated' and (
    new.id is distinct from old.id
    or new.department_id is distinct from old.department_id
    or new.employee_id is distinct from old.employee_id
    or new.status is distinct from old.status
    or new.is_super_admin is distinct from old.is_super_admin
  ) then
    raise exception 'Protected profile fields can only be changed by the server administrator';
  end if;
  new.updated_at = now();
  return new;
end;
$function$;

create trigger profiles_guard_security_fields
before update on public.profiles
for each row execute function public.guard_profile_security_fields();

create policy "admins update department profiles" on public.profiles
for update to authenticated
using (
  department_id = public.current_department_id()
  and public.has_permission('users.edit')
)
with check (department_id = public.current_department_id());

create policy "authenticated read permission catalog" on public.permissions
for select to authenticated using (true);

-- Use a SECURITY DEFINER helper to avoid recursive RLS evaluation on profiles.
create or replace function public.can_manage_profile_permissions(target_profile_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $function$
  select public.has_permission('users.edit')
    and exists (
      select 1
      from public.profiles p
      where p.id = target_profile_id
        and p.department_id = public.current_department_id()
    );
$function$;

create policy "admins manage profile permissions" on public.profile_permissions
for all to authenticated
using (public.can_manage_profile_permissions(profile_id))
with check (public.can_manage_profile_permissions(profile_id));

create policy "read department documents" on public.documents
for select to authenticated using (department_id = public.current_department_id() and public.has_permission('documents.view'));
create policy "upload department documents" on public.documents
for insert to authenticated with check (department_id = public.current_department_id() and uploaded_by = auth.uid() and public.has_permission('documents.upload'));
create policy "edit department documents" on public.documents
for update to authenticated using (department_id = public.current_department_id() and public.has_permission('documents.edit'))
with check (department_id = public.current_department_id());
create policy "delete department documents" on public.documents
for delete to authenticated using (department_id = public.current_department_id() and public.has_permission('documents.delete'));

create policy "read department discussions" on public.discussions
for select to authenticated using (department_id = public.current_department_id() and public.has_permission('discussions.view'));
create policy "create department discussions" on public.discussions
for insert to authenticated with check (department_id = public.current_department_id() and author_id = auth.uid() and public.has_permission('discussions.create'));
create policy "moderate department discussions" on public.discussions
for update to authenticated using (department_id = public.current_department_id() and public.has_permission('discussions.moderate'))
with check (department_id = public.current_department_id());

create policy "read replies for visible discussions" on public.discussion_replies
for select to authenticated using (exists(select 1 from public.discussions d where d.id = discussion_id and d.department_id = public.current_department_id() and public.has_permission('discussions.view')));
create policy "create replies" on public.discussion_replies
for insert to authenticated with check (author_id = auth.uid() and public.has_permission('discussions.reply') and exists(select 1 from public.discussions d where d.id = discussion_id and d.department_id = public.current_department_id()));

create policy "admins read audit logs" on public.audit_logs
for select to authenticated using (department_id = public.current_department_id() and public.has_permission('audit.view'));
create policy "users insert own audit events" on public.audit_logs
for insert to authenticated with check (department_id = public.current_department_id() and (actor_id = auth.uid() or public.is_super_admin()));

insert into storage.buckets(id, name, public, file_size_limit, allowed_mime_types)
values ('department-documents','department-documents',false,52428800,
 array['application/pdf','image/jpeg','image/png','image/webp','application/vnd.openxmlformats-officedocument.wordprocessingml.document','application/vnd.openxmlformats-officedocument.spreadsheetml.sheet','application/vnd.openxmlformats-officedocument.presentationml.presentation'])
on conflict (id) do nothing;

create policy "department members read files" on storage.objects
for select to authenticated using (
 bucket_id = 'department-documents'
 and (storage.foldername(name))[1] = public.current_department_id()::text
 and public.has_permission('documents.view')
);
create policy "permitted members upload files" on storage.objects
for insert to authenticated with check (
 bucket_id = 'department-documents'
 and (storage.foldername(name))[1] = public.current_department_id()::text
 and public.has_permission('documents.upload')
);
create policy "permitted members delete files" on storage.objects
for delete to authenticated using (
 bucket_id = 'department-documents'
 and (storage.foldername(name))[1] = public.current_department_id()::text
 and public.has_permission('documents.delete')
);

-- Bootstrap is intentionally manual and must be done only after creating your first Auth user.
-- 1) Create a department row and note its UUID.
-- 2) Create your user in Supabase Auth (disable public sign-ups).
-- 3) Insert your profile with is_super_admin=true using that Auth user's UUID.
-- Never expose the Supabase service-role key in browser code.
