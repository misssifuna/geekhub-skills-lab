-- Stage 3: Department Management
-- Department lifecycle, membership allocation, department-scoped roles,
-- row-level visibility, and global-role protection.
--
-- Apply only to the local GeekHub Skills Lab database after review.

-- ---------------------------------------------------------------------------
-- 1. Department-scoped visibility
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.can_view_member(target_member_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $function$
  SELECT
    target_member_id = (SELECT auth.uid())
    OR public.has_role('ADMIN'::public.app_role)
    OR EXISTS (
      SELECT 1
      FROM public.member_departments AS target_md
      JOIN public.departments AS target_d
        ON target_d.id = target_md.department_id
      JOIN public.role_assignments AS viewer_ra
        ON viewer_ra.member_id = (SELECT auth.uid())
       AND viewer_ra.role IN (
         'TRAINER'::public.app_role,
         'SUPERVISOR'::public.app_role
       )
       AND (
         viewer_ra.department_id IS NULL
         OR (
           viewer_ra.department_id = target_md.department_id
           AND target_d.is_active = true
         )
       )
      WHERE target_md.member_id = target_member_id
    );
$function$;

-- This helper is row-specific. A department-scoped supervisor sees only
-- membership rows for their own active department. Global trainers and
-- supervisors see membership rows across departments.
CREATE OR REPLACE FUNCTION public.can_view_department_membership(
  target_member_id uuid,
  target_department_id uuid
)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY INVOKER
SET search_path = ''
AS $function$
  SELECT
    target_member_id = (SELECT auth.uid())
    OR public.has_role('ADMIN'::public.app_role)
    OR EXISTS (
      SELECT 1
      FROM public.role_assignments AS viewer_ra
      WHERE viewer_ra.member_id = (SELECT auth.uid())
        AND viewer_ra.role IN (
          'TRAINER'::public.app_role,
          'SUPERVISOR'::public.app_role
        )
        AND (
          viewer_ra.department_id IS NULL
          OR (
            viewer_ra.department_id = target_department_id
            AND EXISTS (
              SELECT 1
              FROM public.departments AS target_d
              WHERE target_d.id = target_department_id
                AND target_d.is_active = true
            )
          )
        )
    );
$function$;

REVOKE ALL
ON FUNCTION public.can_view_department_membership(uuid, uuid)
FROM PUBLIC, anon;

GRANT EXECUTE
ON FUNCTION public.can_view_department_membership(uuid, uuid)
TO authenticated;

DROP POLICY IF EXISTS "members can view permitted department assignments"
ON public.member_departments;

CREATE POLICY "members can view permitted department assignments"
ON public.member_departments
FOR SELECT
TO authenticated
USING (
  public.can_view_department_membership(member_id, department_id)
);

-- ---------------------------------------------------------------------------
-- 2. Department table permissions
-- ---------------------------------------------------------------------------

-- The previous ALL policy also allowed deletion. Department deletion is not
-- part of the first release; departments are deactivated instead.
DROP POLICY IF EXISTS "administrators can manage departments"
ON public.departments;

CREATE POLICY "global administrators can create departments"
ON public.departments
FOR INSERT
TO authenticated
WITH CHECK (public.has_role('ADMIN'::public.app_role));

CREATE POLICY "global administrators can update departments"
ON public.departments
FOR UPDATE
TO authenticated
USING (public.has_role('ADMIN'::public.app_role))
WITH CHECK (public.has_role('ADMIN'::public.app_role));

-- ---------------------------------------------------------------------------
-- 3. Refine the role-assignment guard
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.guard_role_assignment_changes()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $function$
DECLARE
  remaining_admins integer;
  remaining_global_roles integer;
BEGIN
  IF auth.uid() IS NOT NULL
     AND NOT public.has_role('ADMIN'::public.app_role) THEN
    RAISE EXCEPTION 'Only global administrators may manage role assignments.'
      USING ERRCODE = '42501';
  END IF;

  -- Serialize mutations protecting the final global administrator and
  -- each member's final global role.
  PERFORM pg_catalog.pg_advisory_xact_lock(731042, 1);

  IF TG_OP <> 'INSERT' THEN

    -- Assignment identity and scope are immutable. Scope changes must use
    -- explicit membership/role workflows rather than rewriting an assignment.
    IF TG_OP = 'UPDATE'
       AND (
         NEW.id IS DISTINCT FROM OLD.id
         OR NEW.member_id IS DISTINCT FROM OLD.member_id
         OR NEW.department_id IS DISTINCT FROM OLD.department_id
       ) THEN
      RAISE EXCEPTION 'A role assignment cannot be moved between members or scopes.'
        USING ERRCODE = '23514';
    END IF;

    -- Never remove or demote the final global administrator.
    IF OLD.role = 'ADMIN'::public.app_role
       AND OLD.department_id IS NULL
       AND (
         TG_OP = 'DELETE'
         OR NEW.role IS DISTINCT FROM 'ADMIN'::public.app_role
         OR NEW.department_id IS NOT NULL
         OR NEW.member_id IS DISTINCT FROM OLD.member_id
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

    -- Department-scoped roles do not count as global roles. A member must
    -- retain at least one global role when a global assignment is removed
    -- or moved to another member/department. Cascading profile deletion is
    -- excluded from this member-level check.
    IF pg_catalog.pg_trigger_depth() = 1
       AND OLD.department_id IS NULL
       AND (
         TG_OP = 'DELETE'
         OR NEW.department_id IS NOT NULL
         OR NEW.member_id IS DISTINCT FROM OLD.member_id
       ) THEN

      SELECT count(*)
      INTO remaining_global_roles
      FROM public.role_assignments
      WHERE member_id = OLD.member_id
        AND department_id IS NULL
        AND id <> OLD.id;

      IF remaining_global_roles = 0 THEN
        RAISE EXCEPTION 'A member must retain at least one global role.'
          USING ERRCODE = '23514';
      END IF;
    END IF;

    IF TG_OP = 'DELETE' THEN
      RETURN OLD;
    END IF;

    -- Assignment audit fields are immutable after creation.
    NEW.assigned_by := OLD.assigned_by;
    NEW.assigned_at := OLD.assigned_at;

    -- Updates to department roles must preserve the same constraints as
    -- inserts, including the prohibition on department-scoped ADMIN.
    IF NEW.department_id IS NOT NULL THEN
      IF NEW.role NOT IN (
        'TRAINER'::public.app_role,
        'SUPERVISOR'::public.app_role,
        'LEARNER'::public.app_role
      ) THEN
        RAISE EXCEPTION 'ADMIN is a global role and cannot be department-scoped.'
          USING ERRCODE = '23514';
      END IF;

      IF NOT EXISTS (
        SELECT 1
        FROM public.member_departments AS md
        JOIN public.departments AS d
          ON d.id = md.department_id
        WHERE md.member_id = NEW.member_id
          AND md.department_id = NEW.department_id
          AND d.is_active = true
      ) THEN
        RAISE EXCEPTION 'The member must belong to an active department before receiving a department role.'
          USING ERRCODE = '23514';
      END IF;

      IF NOT EXISTS (
        SELECT 1
        FROM public.role_assignments AS global_ra
        WHERE global_ra.member_id = NEW.member_id
          AND global_ra.department_id IS NULL
      ) THEN
        RAISE EXCEPTION 'A member must have a global role before receiving a department role.'
          USING ERRCODE = '23514';
      END IF;
    END IF;

    RETURN NEW;
  END IF;

  -- A department-scoped role is limited to non-administrative roles.
  IF NEW.department_id IS NOT NULL THEN
    IF NEW.role NOT IN (
      'TRAINER'::public.app_role,
      'SUPERVISOR'::public.app_role,
      'LEARNER'::public.app_role
    ) THEN
      RAISE EXCEPTION 'ADMIN is a global role and cannot be department-scoped.'
        USING ERRCODE = '23514';
    END IF;

    IF NOT EXISTS (
      SELECT 1
      FROM public.member_departments AS md
      JOIN public.departments AS d
        ON d.id = md.department_id
      WHERE md.member_id = NEW.member_id
        AND md.department_id = NEW.department_id
        AND d.is_active = true
    ) THEN
      RAISE EXCEPTION 'The member must belong to an active department before receiving a department role.'
        USING ERRCODE = '23514';
    END IF;

    IF NOT EXISTS (
      SELECT 1
      FROM public.role_assignments AS global_ra
      WHERE global_ra.member_id = NEW.member_id
        AND global_ra.department_id IS NULL
    ) THEN
      RAISE EXCEPTION 'A member must have a global role before receiving a department role.'
        USING ERRCODE = '23514';
    END IF;
  END IF;

  IF auth.uid() IS NOT NULL THEN
    NEW.assigned_by := auth.uid();
  END IF;

  RETURN NEW;
END;
$function$;

REVOKE ALL
ON FUNCTION public.guard_role_assignment_changes()
FROM PUBLIC, anon, authenticated, service_role;

-- ---------------------------------------------------------------------------
-- 4. Guard department membership mutations
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.guard_member_department_changes()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $function$
BEGIN
  IF auth.uid() IS NOT NULL
     AND NOT public.has_role('ADMIN'::public.app_role) THEN
    RAISE EXCEPTION 'Only global administrators may manage department memberships.'
      USING ERRCODE = '42501';
  END IF;

  IF TG_OP <> 'INSERT' THEN
    -- A membership cannot be removed or moved while department roles remain.
    IF (
      TG_OP = 'DELETE'
      OR NEW.member_id IS DISTINCT FROM OLD.member_id
      OR NEW.department_id IS DISTINCT FROM OLD.department_id
    ) AND EXISTS (
      SELECT 1
      FROM public.role_assignments AS ra
      WHERE ra.member_id = OLD.member_id
        AND ra.department_id = OLD.department_id
    ) THEN
      RAISE EXCEPTION 'Remove the member''s department roles before removing or moving this membership.'
        USING ERRCODE = '23514';
    END IF;

    IF TG_OP = 'DELETE' THEN
      RETURN OLD;
    END IF;

    NEW.assigned_by := OLD.assigned_by;
    NEW.assigned_at := OLD.assigned_at;
  END IF;

  -- Require an active department for new memberships and department moves.
  -- Primary-status changes may still update historical inactive memberships.
  IF TG_OP = 'INSERT' THEN
    IF NOT EXISTS (
      SELECT 1
      FROM public.departments AS d
      WHERE d.id = NEW.department_id
        AND d.is_active = true
    ) THEN
      RAISE EXCEPTION 'Members can only be assigned to active departments.'
        USING ERRCODE = '23514';
    END IF;
  ELSIF NEW.department_id IS DISTINCT FROM OLD.department_id THEN
    IF NOT EXISTS (
      SELECT 1
      FROM public.departments AS d
      WHERE d.id = NEW.department_id
        AND d.is_active = true
    ) THEN
      RAISE EXCEPTION 'Members can only be moved to active departments.'
        USING ERRCODE = '23514';
    END IF;
  END IF;

  IF auth.uid() IS NOT NULL THEN
    NEW.assigned_by := auth.uid();
  END IF;

  RETURN NEW;
END;
$function$;

DROP TRIGGER IF EXISTS member_departments_guard_changes
ON public.member_departments;

CREATE TRIGGER member_departments_guard_changes
BEFORE INSERT OR UPDATE OR DELETE
ON public.member_departments
FOR EACH ROW
EXECUTE FUNCTION public.guard_member_department_changes();

REVOKE ALL
ON FUNCTION public.guard_member_department_changes()
FROM PUBLIC, anon, authenticated, service_role;

-- ---------------------------------------------------------------------------
-- 5. Department management RPCs
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.create_department(
  p_name text,
  p_slug text,
  p_description text DEFAULT NULL
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $function$
DECLARE
  new_department_id uuid;
BEGIN
  IF auth.uid() IS NULL
     OR NOT public.has_role('ADMIN'::public.app_role) THEN
    RAISE EXCEPTION 'Only authenticated global administrators may create departments.'
      USING ERRCODE = '42501';
  END IF;

  IF p_name IS NULL OR pg_catalog.btrim(p_name) = ''
     OR p_slug IS NULL
     OR p_slug !~ '^[a-z0-9]+(-[a-z0-9]+)*$' THEN
    RAISE EXCEPTION 'A department name and a lowercase hyphenated slug are required.'
      USING ERRCODE = '22023';
  END IF;

  INSERT INTO public.departments (name, slug, description)
  VALUES (
    pg_catalog.btrim(p_name),
    p_slug,
    NULLIF(pg_catalog.btrim(p_description), '')
  )
  RETURNING id INTO new_department_id;

  RETURN new_department_id;
END;
$function$;

CREATE OR REPLACE FUNCTION public.update_department(
  p_department_id uuid,
  p_name text,
  p_slug text,
  p_description text DEFAULT NULL
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $function$
BEGIN
  IF auth.uid() IS NULL
     OR NOT public.has_role('ADMIN'::public.app_role) THEN
    RAISE EXCEPTION 'Only authenticated global administrators may update departments.'
      USING ERRCODE = '42501';
  END IF;

  IF p_department_id IS NULL
     OR p_name IS NULL OR pg_catalog.btrim(p_name) = ''
     OR p_slug IS NULL
     OR p_slug !~ '^[a-z0-9]+(-[a-z0-9]+)*$' THEN
    RAISE EXCEPTION 'A department ID, name, and lowercase hyphenated slug are required.'
      USING ERRCODE = '22023';
  END IF;

  UPDATE public.departments
  SET name = pg_catalog.btrim(p_name),
      slug = p_slug,
      description = NULLIF(pg_catalog.btrim(p_description), '')
  WHERE id = p_department_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The department was not found.'
      USING ERRCODE = 'P0002';
  END IF;

  RETURN p_department_id;
END;
$function$;

CREATE OR REPLACE FUNCTION public.set_department_status(
  p_department_id uuid,
  p_is_active boolean
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $function$
BEGIN
  IF auth.uid() IS NULL
     OR NOT public.has_role('ADMIN'::public.app_role) THEN
    RAISE EXCEPTION 'Only authenticated global administrators may change department status.'
      USING ERRCODE = '42501';
  END IF;

  IF p_department_id IS NULL OR p_is_active IS NULL THEN
    RAISE EXCEPTION 'A department ID and status are required.'
      USING ERRCODE = '22004';
  END IF;

  UPDATE public.departments
  SET is_active = p_is_active
  WHERE id = p_department_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The department was not found.'
      USING ERRCODE = 'P0002';
  END IF;

  RETURN p_department_id;
END;
$function$;

-- ---------------------------------------------------------------------------
-- 6. Department membership RPCs
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.assign_member_department(
  p_member_id uuid,
  p_department_id uuid,
  p_is_primary boolean DEFAULT false
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $function$
DECLARE
  membership_id uuid;
BEGIN
  IF auth.uid() IS NULL
     OR NOT public.has_role('ADMIN'::public.app_role) THEN
    RAISE EXCEPTION 'Only authenticated global administrators may assign department memberships.'
      USING ERRCODE = '42501';
  END IF;

  IF p_member_id IS NULL OR p_department_id IS NULL OR p_is_primary IS NULL THEN
    RAISE EXCEPTION 'A member, department, and primary status are required.'
      USING ERRCODE = '22004';
  END IF;

  PERFORM 1
  FROM public.profiles
  WHERE id = p_member_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The selected member profile does not exist.'
      USING ERRCODE = '23503';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM public.departments
    WHERE id = p_department_id
      AND is_active = true
  ) THEN
    RAISE EXCEPTION 'The selected department does not exist or is inactive.'
      USING ERRCODE = '23514';
  END IF;

  IF p_is_primary THEN
    UPDATE public.member_departments
    SET is_primary = false
    WHERE member_id = p_member_id
      AND is_primary = true
      AND department_id <> p_department_id;
  END IF;

  INSERT INTO public.member_departments AS existing_membership (
    member_id,
    department_id,
    is_primary,
    assigned_by
  )
  VALUES (
    p_member_id,
    p_department_id,
    p_is_primary,
    auth.uid()
  )
  ON CONFLICT (member_id, department_id)
  DO UPDATE SET is_primary =
    existing_membership.is_primary OR EXCLUDED.is_primary
  RETURNING id INTO membership_id;

  RETURN membership_id;
END;
$function$;

CREATE OR REPLACE FUNCTION public.set_primary_department(
  p_member_id uuid,
  p_department_id uuid
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $function$
BEGIN
  IF auth.uid() IS NULL
     OR NOT public.has_role('ADMIN'::public.app_role) THEN
    RAISE EXCEPTION 'Only authenticated global administrators may change a primary department.'
      USING ERRCODE = '42501';
  END IF;

  IF p_member_id IS NULL OR p_department_id IS NULL THEN
    RAISE EXCEPTION 'A member and department are required.'
      USING ERRCODE = '22004';
  END IF;

  PERFORM 1
  FROM public.profiles
  WHERE id = p_member_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The selected member profile does not exist.'
      USING ERRCODE = '23503';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM public.member_departments AS md
    JOIN public.departments AS d
      ON d.id = md.department_id
    WHERE md.member_id = p_member_id
      AND md.department_id = p_department_id
      AND d.is_active = true
  ) THEN
    RAISE EXCEPTION 'The member must already belong to the selected active department.'
      USING ERRCODE = '23514';
  END IF;

  UPDATE public.member_departments
  SET is_primary = false
  WHERE member_id = p_member_id
    AND is_primary = true;

  UPDATE public.member_departments
  SET is_primary = true
  WHERE member_id = p_member_id
    AND department_id = p_department_id;

  RETURN p_department_id;
END;
$function$;

CREATE OR REPLACE FUNCTION public.remove_member_department(
  p_member_id uuid,
  p_department_id uuid
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $function$
DECLARE
  removed_membership_id uuid;
BEGIN
  IF auth.uid() IS NULL
     OR NOT public.has_role('ADMIN'::public.app_role) THEN
    RAISE EXCEPTION 'Only authenticated global administrators may remove department memberships.'
      USING ERRCODE = '42501';
  END IF;

  IF p_member_id IS NULL OR p_department_id IS NULL THEN
    RAISE EXCEPTION 'A member and department are required.'
      USING ERRCODE = '22004';
  END IF;

  PERFORM 1
  FROM public.profiles
  WHERE id = p_member_id
  FOR UPDATE;

  IF EXISTS (
    SELECT 1
    FROM public.role_assignments
    WHERE member_id = p_member_id
      AND department_id = p_department_id
  ) THEN
    RAISE EXCEPTION 'Remove the member''s department roles before removing this membership.'
      USING ERRCODE = '23514';
  END IF;

  DELETE FROM public.member_departments
  WHERE member_id = p_member_id
    AND department_id = p_department_id
  RETURNING id INTO removed_membership_id;

  IF removed_membership_id IS NULL THEN
    RAISE EXCEPTION 'The department membership was not found.'
      USING ERRCODE = 'P0002';
  END IF;

  RETURN removed_membership_id;
END;
$function$;

-- ---------------------------------------------------------------------------
-- 7. Department-scoped role RPCs
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.assign_department_role(
  p_member_id uuid,
  p_department_id uuid,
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
    RAISE EXCEPTION 'Only authenticated global administrators may assign department roles.'
      USING ERRCODE = '42501';
  END IF;

  IF p_member_id IS NULL OR p_department_id IS NULL OR p_role IS NULL THEN
    RAISE EXCEPTION 'A member, department, and role are required.'
      USING ERRCODE = '22004';
  END IF;

  IF p_role NOT IN (
    'TRAINER'::public.app_role,
    'SUPERVISOR'::public.app_role,
    'LEARNER'::public.app_role
  ) THEN
    RAISE EXCEPTION 'Only TRAINER, SUPERVISOR, and LEARNER may be department-scoped.'
      USING ERRCODE = '23514';
  END IF;

  PERFORM 1
  FROM public.profiles
  WHERE id = p_member_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The selected member profile does not exist.'
      USING ERRCODE = '23503';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM public.departments
    WHERE id = p_department_id
      AND is_active = true
  ) THEN
    RAISE EXCEPTION 'The selected department does not exist or is inactive.'
      USING ERRCODE = '23514';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM public.member_departments
    WHERE member_id = p_member_id
      AND department_id = p_department_id
  ) THEN
    RAISE EXCEPTION 'The member must belong to the department before receiving a department role.'
      USING ERRCODE = '23514';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM public.role_assignments
    WHERE member_id = p_member_id
      AND department_id IS NULL
  ) THEN
    RAISE EXCEPTION 'A member must have a global role before receiving a department role.'
      USING ERRCODE = '23514';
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
    p_department_id,
    auth.uid()
  )
  ON CONFLICT (member_id, role, department_id)
    WHERE department_id IS NOT NULL
  DO NOTHING
  RETURNING id INTO new_assignment_id;

  IF new_assignment_id IS NULL THEN
    RAISE EXCEPTION 'This member already has that role in the selected department.'
      USING ERRCODE = '23505';
  END IF;

  RETURN new_assignment_id;
END;
$function$;

CREATE OR REPLACE FUNCTION public.change_department_role(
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
  assignment_department_id uuid;
BEGIN
  IF auth.uid() IS NULL
     OR NOT public.has_role('ADMIN'::public.app_role) THEN
    RAISE EXCEPTION 'Only authenticated global administrators may change department roles.'
      USING ERRCODE = '42501';
  END IF;

  IF p_assignment_id IS NULL OR p_new_role IS NULL THEN
    RAISE EXCEPTION 'An assignment and a new role are required.'
      USING ERRCODE = '22004';
  END IF;

  IF p_new_role NOT IN (
    'TRAINER'::public.app_role,
    'SUPERVISOR'::public.app_role,
    'LEARNER'::public.app_role
  ) THEN
    RAISE EXCEPTION 'Only TRAINER, SUPERVISOR, and LEARNER may be department-scoped.'
      USING ERRCODE = '23514';
  END IF;

  SELECT member_id, department_id
  INTO assignment_member_id, assignment_department_id
  FROM public.role_assignments
  WHERE id = p_assignment_id
    AND department_id IS NOT NULL
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'The department role assignment was not found.'
      USING ERRCODE = 'P0002';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM public.departments
    WHERE id = assignment_department_id
      AND is_active = true
  ) THEN
    RAISE EXCEPTION 'Roles cannot be changed in an inactive department.'
      USING ERRCODE = '23514';
  END IF;

  UPDATE public.role_assignments
  SET role = p_new_role
  WHERE id = p_assignment_id;

  RETURN p_assignment_id;
END;
$function$;

CREATE OR REPLACE FUNCTION public.remove_department_role(
  p_assignment_id uuid
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $function$
DECLARE
  removed_assignment_id uuid;
BEGIN
  IF auth.uid() IS NULL
     OR NOT public.has_role('ADMIN'::public.app_role) THEN
    RAISE EXCEPTION 'Only authenticated global administrators may remove department roles.'
      USING ERRCODE = '42501';
  END IF;

  IF p_assignment_id IS NULL THEN
    RAISE EXCEPTION 'A department role assignment is required.'
      USING ERRCODE = '22004';
  END IF;

  DELETE FROM public.role_assignments
  WHERE id = p_assignment_id
    AND department_id IS NOT NULL
  RETURNING id INTO removed_assignment_id;

  IF removed_assignment_id IS NULL THEN
    RAISE EXCEPTION 'The department role assignment was not found.'
      USING ERRCODE = 'P0002';
  END IF;

  RETURN removed_assignment_id;
END;
$function$;

-- ---------------------------------------------------------------------------
-- 8. Restrict RPC execution
-- ---------------------------------------------------------------------------

REVOKE ALL ON FUNCTION public.create_department(text, text, text)
FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_department(text, text, text)
TO authenticated;

REVOKE ALL ON FUNCTION public.update_department(uuid, text, text, text)
FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.update_department(uuid, text, text, text)
TO authenticated;

REVOKE ALL ON FUNCTION public.set_department_status(uuid, boolean)
FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_department_status(uuid, boolean)
TO authenticated;

REVOKE ALL ON FUNCTION public.assign_member_department(uuid, uuid, boolean)
FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.assign_member_department(uuid, uuid, boolean)
TO authenticated;

REVOKE ALL ON FUNCTION public.set_primary_department(uuid, uuid)
FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_primary_department(uuid, uuid)
TO authenticated;

REVOKE ALL ON FUNCTION public.remove_member_department(uuid, uuid)
FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.remove_member_department(uuid, uuid)
TO authenticated;

REVOKE ALL ON FUNCTION public.assign_department_role(uuid, uuid, public.app_role)
FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.assign_department_role(uuid, uuid, public.app_role)
TO authenticated;

REVOKE ALL ON FUNCTION public.change_department_role(uuid, public.app_role)
FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.change_department_role(uuid, public.app_role)
TO authenticated;

REVOKE ALL ON FUNCTION public.remove_department_role(uuid)
FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.remove_department_role(uuid)
TO authenticated;

COMMENT ON FUNCTION public.can_view_department_membership(uuid, uuid)
IS 'Row-specific visibility: self and global administrators see all memberships; global trainers/supervisors see all departments; department trainers/supervisors see only their own active department.';

COMMENT ON FUNCTION public.guard_role_assignment_changes()
IS 'Protects the final global administrator and requires every member to retain at least one global role; department roles do not satisfy the global-role requirement.';

COMMENT ON FUNCTION public.guard_member_department_changes()
IS 'Restricts department membership mutations to global administrators, preserves audit fields, requires active departments, and prevents removing memberships with assigned department roles.';
