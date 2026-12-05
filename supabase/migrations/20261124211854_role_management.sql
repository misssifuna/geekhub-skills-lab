
-- Stage 2: Role Management
-- Protect role assignments and provide controlled global-role operations.

-- 1. Guard role assignment changes at database level.
CREATE OR REPLACE FUNCTION public.guard_role_assignment_changes()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $function$
DECLARE
  remaining_admins integer;
  remaining_member_roles integer;
BEGIN
  -- Authenticated users must be global administrators.
  -- A null auth.uid() is reserved for trusted server-side operations.
  IF auth.uid() IS NOT NULL
     AND NOT public.has_role('ADMIN'::public.app_role) THEN
    RAISE EXCEPTION 'Only global administrators may manage role assignments.'
      USING ERRCODE = '42501';
  END IF;

  -- Serialize role mutations so concurrent changes cannot remove
  -- the final global administrator.
  PERFORM pg_catalog.pg_advisory_xact_lock(731042, 1);

  IF TG_OP <> 'INSERT' THEN

    -- Prevent removal or demotion of the final global administrator.
    IF OLD.role = 'ADMIN'::public.app_role
       AND OLD.department_id IS NULL
       AND (
         TG_OP = 'DELETE'
         OR NEW.role IS DISTINCT FROM 'ADMIN'::public.app_role
         OR NEW.department_id IS NOT NULL
       ) THEN

      SELECT count(*)
      INTO remaining_admins
      FROM public.role_assignments
      WHERE role = 'ADMIN'::public.app_role
        AND department_id IS NULL
        AND id <> OLD.id;

      IF remaining_admins = 0 THEN
        RAISE EXCEPTION 'The final global administrator cannot be removed or demoted.'
          USING ERRCODE = '23514';
      END IF;
    END IF;

    -- Prevent deleting or moving the last role assignment of a member.
    -- Cascading profile deletion is excluded from this particular check.
    IF pg_catalog.pg_trigger_depth() = 1
       AND (
         TG_OP = 'DELETE'
         OR OLD.member_id IS DISTINCT FROM NEW.member_id
       ) THEN

      SELECT count(*)
      INTO remaining_member_roles
      FROM public.role_assignments
      WHERE member_id = OLD.member_id
        AND id <> OLD.id;

      IF remaining_member_roles = 0 THEN
        RAISE EXCEPTION 'A member must retain at least one role assignment.'
          USING ERRCODE = '23514';
      END IF;
    END IF;

    IF TG_OP = 'DELETE' THEN
      RETURN OLD;
    END IF;

    -- Preserve the original assignment audit information.
    NEW.assigned_by := OLD.assigned_by;
    NEW.assigned_at := OLD.assigned_at;

    RETURN NEW;
  END IF;

  -- Always record the authenticated administrator as the assigner.
  IF auth.uid() IS NOT NULL THEN
    NEW.assigned_by := auth.uid();
  END IF;

  RETURN NEW;
END;
$function$;

DROP TRIGGER IF EXISTS role_assignments_guard_changes
ON public.role_assignments;

CREATE TRIGGER role_assignments_guard_changes
BEFORE INSERT OR UPDATE OR DELETE
ON public.role_assignments
FOR EACH ROW
EXECUTE FUNCTION public.guard_role_assignment_changes();


-- 2. Assign a global role to a member.
CREATE OR REPLACE FUNCTION public.assign_member_role(
  p_member_id uuid,
  p_role public.app_role
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $function$
DECLARE
  new_assignment_id uuid;
BEGIN
  IF auth.uid() IS NULL
     OR NOT public.has_role('ADMIN'::public.app_role) THEN
    RAISE EXCEPTION 'Only authenticated global administrators may assign roles.'
      USING ERRCODE = '42501';
  END IF;

  IF p_member_id IS NULL OR p_role IS NULL THEN
    RAISE EXCEPTION 'A member and a role are required.'
      USING ERRCODE = '22004';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM public.profiles
    WHERE id = p_member_id
  ) THEN
    RAISE EXCEPTION 'The selected member profile does not exist.'
      USING ERRCODE = '23503';
  END IF;

  INSERT INTO public.role_assignments (
    member_id,
    role,
    department_id,
    assigned_by
  )
  VALUES (
    p_member_id,
    p_role,
    NULL,
    auth.uid()
  )
  ON CONFLICT (member_id, role)
    WHERE department_id IS NULL
  DO NOTHING
  RETURNING id INTO new_assignment_id;

  IF new_assignment_id IS NULL THEN
    RAISE EXCEPTION 'This member already has that global role.'
      USING ERRCODE = '23505';
  END IF;

  RETURN new_assignment_id;
END;
$function$;


-- 3. Change an existing global role assignment.
CREATE OR REPLACE FUNCTION public.change_member_role(
  p_assignment_id uuid,
  p_new_role public.app_role
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $function$
DECLARE
  assignment_member_id uuid;
  updated_assignment_id uuid;
BEGIN
  IF auth.uid() IS NULL
     OR NOT public.has_role('ADMIN'::public.app_role) THEN
    RAISE EXCEPTION 'Only authenticated global administrators may change roles.'
      USING ERRCODE = '42501';
  END IF;

  IF p_assignment_id IS NULL OR p_new_role IS NULL THEN
    RAISE EXCEPTION 'An assignment and a new role are required.'
      USING ERRCODE = '22004';
  END IF;

  SELECT member_id
  INTO assignment_member_id
  FROM public.role_assignments
  WHERE id = p_assignment_id
    AND department_id IS NULL
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The global role assignment was not found.'
      USING ERRCODE = 'P0002';
  END IF;

  UPDATE public.role_assignments
  SET role = p_new_role
  WHERE id = p_assignment_id
    AND department_id IS NULL
  RETURNING id INTO updated_assignment_id;

  RETURN updated_assignment_id;

EXCEPTION
  WHEN unique_violation THEN
    RAISE EXCEPTION 'This member already has that global role.'
      USING ERRCODE = '23505';
END;
$function$;


-- 4. Remove an existing global role assignment.
CREATE OR REPLACE FUNCTION public.remove_member_role(
  p_assignment_id uuid
)
RETURNS void
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $function$
DECLARE
  assignment_exists boolean;
BEGIN
  IF auth.uid() IS NULL
     OR NOT public.has_role('ADMIN'::public.app_role) THEN
    RAISE EXCEPTION 'Only authenticated global administrators may remove roles.'
      USING ERRCODE = '42501';
  END IF;

  IF p_assignment_id IS NULL THEN
    RAISE EXCEPTION 'A role assignment is required.'
      USING ERRCODE = '22004';
  END IF;

  SELECT true
  INTO assignment_exists
  FROM public.role_assignments
  WHERE id = p_assignment_id
    AND department_id IS NULL
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The global role assignment was not found.'
      USING ERRCODE = 'P0002';
  END IF;

  DELETE FROM public.role_assignments
  WHERE id = p_assignment_id
    AND department_id IS NULL;
END;
$function$;


-- 5. Restrict RPC execution to authenticated users.
REVOKE ALL ON FUNCTION public.assign_member_role(uuid, public.app_role)
FROM PUBLIC, anon;

REVOKE ALL ON FUNCTION public.change_member_role(uuid, public.app_role)
FROM PUBLIC, anon;

REVOKE ALL ON FUNCTION public.remove_member_role(uuid)
FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.assign_member_role(uuid, public.app_role)
TO authenticated;

GRANT EXECUTE ON FUNCTION public.change_member_role(uuid, public.app_role)
TO authenticated;

GRANT EXECUTE ON FUNCTION public.remove_member_role(uuid)
TO authenticated;
