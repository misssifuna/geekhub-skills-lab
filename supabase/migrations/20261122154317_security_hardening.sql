
-- GeekHub Skills Lab: security hardening.
-- Restrict API-role privileges while preserving RLS and Auth triggers.

BEGIN;

-- 1. Restrict access to application tables.
REVOKE ALL PRIVILEGES ON TABLE
    public.profiles,
    public.departments,
    public.member_departments,
    public.role_assignments
FROM PUBLIC, anon, authenticated;

-- Authenticated users receive ordinary data-operation privileges.
-- RLS policies determine which rows they may access or modify.
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE
    public.profiles,
    public.departments,
    public.member_departments,
    public.role_assignments
TO authenticated;

-- 2. Restrict the Auth profile-creation trigger function.
-- The function remains owned by postgres and attached to auth.users.
REVOKE ALL PRIVILEGES ON FUNCTION
    public.handle_new_auth_user()
FROM PUBLIC, anon, authenticated, service_role;

ALTER FUNCTION public.handle_new_auth_user()
SET search_path = '';

-- 3. Restrict the RLS helper functions.
REVOKE ALL PRIVILEGES ON FUNCTION
    public.has_role(public.app_role)
FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL PRIVILEGES ON FUNCTION
    public.can_view_member(uuid)
FROM PUBLIC, anon, authenticated, service_role;

-- These functions are required by authenticated RLS policies.
GRANT EXECUTE ON FUNCTION
    public.has_role(public.app_role)
TO authenticated;

GRANT EXECUTE ON FUNCTION
    public.can_view_member(uuid)
TO authenticated;

-- All referenced objects in these functions are schema-qualified.
ALTER FUNCTION public.has_role(public.app_role)
SET search_path = '';

ALTER FUNCTION public.can_view_member(uuid)
SET search_path = '';

-- 4. Restrict the timestamp trigger function.
REVOKE ALL PRIVILEGES ON FUNCTION
    public.set_updated_at()
FROM PUBLIC, anon, authenticated, service_role;

ALTER FUNCTION public.set_updated_at()
SET search_path = '';

COMMIT;
