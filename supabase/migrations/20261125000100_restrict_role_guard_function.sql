-- Stage 2: Restrict direct execution of the role guard trigger function.
-- The trigger remains installed and enabled.
-- Only the function owner retains execution privileges.

REVOKE ALL
ON FUNCTION public.guard_role_assignment_changes()
FROM PUBLIC, anon, authenticated, service_role;
