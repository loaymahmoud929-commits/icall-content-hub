-- Run after schema.sql. Creates the department workspace if it does not exist.
insert into public.departments(name, slug)
values ('Project Management Department', 'project-management')
on conflict (slug) do update set name = excluded.name;

-- Bootstrap the first Super Admin:
-- 1) In Supabase Dashboard > Authentication > Users, create the first user with:
--    email: admin01@employees.icall.internal
--    password: a unique password of at least 12 characters
--    mark email as confirmed.
-- 2) Copy that user's Auth UID.
-- 3) Run the following query, replacing AUTH_USER_UUID with the copied UUID:
--
-- insert into public.profiles
--   (id, department_id, employee_id, full_name, email, status, is_super_admin)
-- select
--   'AUTH_USER_UUID'::uuid,
--   d.id,
--   'ADMIN01',
--   'Department Super Admin',
--   'admin01@employees.icall.internal',
--   'active',
--   true
-- from public.departments d where d.slug = 'project-management';
--
-- Do not enable public sign-ups. Do not expose SUPABASE_SERVICE_ROLE_KEY.
-- The Admin API only permits the Super Admin profile to provision users.
