-- GeekHub Skills Lab: identity and organisation foundation.
-- Apply only to a dedicated Skills Lab Supabase project after review.
create extension if not exists pgcrypto;

create type public.app_role as enum ('ADMIN', 'TRAINER', 'SUPERVISOR', 'LEARNER');
create type public.member_status as enum ('ACTIVE', 'INVITED', 'SUSPENDED');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  email text not null,
  avatar_url text,
  status public.member_status not null default 'INVITED',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index profiles_email_lower_unique on public.profiles (lower(email));

create table public.departments (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  description text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.member_departments (
  id uuid primary key default gen_random_uuid(),
  member_id uuid not null references public.profiles(id) on delete cascade,
  department_id uuid not null references public.departments(id) on delete restrict,
  is_primary boolean not null default false,
  assigned_by uuid references public.profiles(id) on delete set null,
  assigned_at timestamptz not null default now(),
  unique (member_id, department_id)
);

create unique index one_primary_department_per_member
  on public.member_departments(member_id)
  where is_primary = true;

create table public.role_assignments (
  id uuid primary key default gen_random_uuid(),
  member_id uuid not null references public.profiles(id) on delete cascade,
  role public.app_role not null,
  department_id uuid references public.departments(id) on delete cascade,
  assigned_by uuid references public.profiles(id) on delete set null,
  assigned_at timestamptz not null default now()
);

create unique index role_assignment_unique_global
  on public.role_assignments(member_id, role)
  where department_id is null;

create unique index role_assignment_unique_department
  on public.role_assignments(member_id, role, department_id)
  where department_id is not null;

create index member_departments_department_idx on public.member_departments(department_id);
create index role_assignments_member_idx on public.role_assignments(member_id);
create index role_assignments_department_idx on public.role_assignments(department_id);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

create trigger departments_set_updated_at
before update on public.departments
for each row execute function public.set_updated_at();

create or replace function public.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = public, auth, pg_temp
as $$
begin
  insert into public.profiles (id, email, display_name, status)
  values (
    new.id,
    coalesce(new.email, ''),
    coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name', ''),
    'INVITED'
  )
  on conflict (id) do update
    set email = excluded.email;
  return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_auth_user();

create or replace function public.has_role(required_role public.app_role)
returns boolean
language sql
stable
security definer
set search_path = public, auth, pg_temp
as $$
  select exists (
    select 1
    from public.role_assignments ra
    where ra.member_id = (select auth.uid())
      and ra.role = required_role
      and ra.department_id is null
  );
$$;

create or replace function public.can_view_member(target_member_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public, auth, pg_temp
as $$
  select
    target_member_id = (select auth.uid())
    or public.has_role('ADMIN')
    or exists (
      select 1
      from public.member_departments target_md
      join public.role_assignments viewer_ra
        on viewer_ra.member_id = (select auth.uid())
       and viewer_ra.role in ('TRAINER', 'SUPERVISOR')
       and (
         viewer_ra.department_id is null
         or viewer_ra.department_id = target_md.department_id
       )
      where target_md.member_id = target_member_id
    );
$$;

alter table public.profiles enable row level security;
alter table public.departments enable row level security;
alter table public.member_departments enable row level security;
alter table public.role_assignments enable row level security;

create policy "members can view permitted profiles"
on public.profiles for select to authenticated
using (public.can_view_member(id));

create policy "administrators can manage profiles"
on public.profiles for all to authenticated
using (public.has_role('ADMIN'))
with check (public.has_role('ADMIN'));

create policy "authenticated members can view active departments"
on public.departments for select to authenticated
using (is_active or public.has_role('ADMIN'));

create policy "administrators can manage departments"
on public.departments for all to authenticated
using (public.has_role('ADMIN'))
with check (public.has_role('ADMIN'));

create policy "members can view permitted department assignments"
on public.member_departments for select to authenticated
using (public.can_view_member(member_id));

create policy "administrators can manage department assignments"
on public.member_departments for all to authenticated
using (public.has_role('ADMIN'))
with check (public.has_role('ADMIN'));

create policy "members can view their role assignments"
on public.role_assignments for select to authenticated
using (member_id = (select auth.uid()) or public.has_role('ADMIN'));

create policy "administrators can manage role assignments"
on public.role_assignments for all to authenticated
using (public.has_role('ADMIN'))
with check (public.has_role('ADMIN'));

comment on table public.profiles is 'Private GeekHub Skills Lab member profile linked to Supabase Auth.';
comment on table public.role_assignments is 'Role grants. Department-scoped grants must be checked against department membership.';
comment on function public.can_view_member(uuid) is 'Restricts member visibility to self, administrators, and appropriately scoped trainers/supervisors.';

-- Bootstrap note:
-- After the first authorised administrator has been provisioned through Supabase Auth,
-- grant ADMIN using the Supabase SQL editor with that user's auth UUID.
-- Do not expose the service-role key or enable public self-registration to bootstrap access.
