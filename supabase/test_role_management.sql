BEGIN;

-- Temporary administrator setup.
-- This runs as the local database owner before switching to authenticated.
INSERT INTO public.role_assignments (member_id, role, department_id)
VALUES (
  '20313ef4-0c3e-465e-9767-be26ee45f5df',
  'ADMIN',
  NULL
);

-- Simulate Stacey's authenticated session.
SET LOCAL ROLE authenticated;

SELECT set_config(
  'request.jwt.claim.sub',
  '20313ef4-0c3e-465e-9767-be26ee45f5df',
  true
);

DO $test$
DECLARE
  v_stacey_id uuid := '20313ef4-0c3e-465e-9767-be26ee45f5df';
  v_gh_id uuid := '5de86bb4-f7dd-49d7-a9d9-87b495c2ec25';
  v_blank_id uuid := '39238727-5ebe-43e1-9d4b-d18de04ef61c';
  v_admin_assignment_id uuid;
  v_trainer_assignment_id uuid;
  v_learner_assignment_id uuid;
  v_assigned_by uuid;
BEGIN
  -- Confirm the simulated administrator identity.
  IF auth.uid() IS DISTINCT FROM v_stacey_id THEN
    RAISE EXCEPTION 'Test failed: authenticated identity is incorrect.';
  END IF;

  IF NOT public.has_role('ADMIN'::public.app_role) THEN
    RAISE EXCEPTION 'Test failed: temporary administrator is not recognized.';
  END IF;

  RAISE NOTICE 'PASS: temporary administrator authentication';

  -- 1. Assign TRAINER to GH.
  v_trainer_assignment_id :=
    public.assign_member_role(v_gh_id, 'TRAINER'::public.app_role);

  SELECT assigned_by
  INTO v_assigned_by
  FROM public.role_assignments
  WHERE id = v_trainer_assignment_id;

  IF v_assigned_by IS DISTINCT FROM v_stacey_id THEN
    RAISE EXCEPTION 'Test failed: assigned_by was not recorded correctly.';
  END IF;

  RAISE NOTICE 'PASS: role assignment and audit attribution';

  -- 2. Change TRAINER to SUPERVISOR.
  PERFORM public.change_member_role(
    v_trainer_assignment_id,
    'SUPERVISOR'::public.app_role
  );

  IF NOT EXISTS (
    SELECT 1 FROM public.role_assignments
    WHERE id = v_trainer_assignment_id
      AND role = 'SUPERVISOR'::public.app_role
  ) THEN
    RAISE EXCEPTION 'Test failed: role change did not take effect.';
  END IF;

  RAISE NOTICE 'PASS: role change';

  -- 3. Give GH another role, then remove SUPERVISOR.
  v_learner_assignment_id :=
    public.assign_member_role(v_gh_id, 'LEARNER'::public.app_role);

  PERFORM public.remove_member_role(v_trainer_assignment_id);

  IF EXISTS (
    SELECT 1 FROM public.role_assignments
    WHERE id = v_trainer_assignment_id
  ) THEN
    RAISE EXCEPTION 'Test failed: role removal did not take effect.';
  END IF;

  RAISE NOTICE 'PASS: role removal when another role remains';

  -- 4. Attempt to remove GH's final remaining role.
  BEGIN
    PERFORM public.remove_member_role(v_learner_assignment_id);
    RAISE EXCEPTION 'Test failed: removal of the last role was allowed.';
  EXCEPTION
    WHEN check_violation THEN
      RAISE NOTICE 'PASS: final member role removal rejected';
  END;

  -- 5. Give GH ADMIN, creating a second global administrator.
  v_admin_assignment_id :=
    public.assign_member_role(v_gh_id, 'ADMIN'::public.app_role);

  RAISE NOTICE 'PASS: second global administrator assignment';

  -- 6. Removing GH's ADMIN is allowed because Stacey remains ADMIN.
  PERFORM public.remove_member_role(v_admin_assignment_id);

  RAISE NOTICE 'PASS: non-final administrator removal';

  -- 7. Attempt to demote Stacey, who is now the only global ADMIN.
  SELECT id
  INTO v_admin_assignment_id
  FROM public.role_assignments
  WHERE member_id = v_stacey_id
    AND role = 'ADMIN'::public.app_role
    AND department_id IS NULL;

  BEGIN
    PERFORM public.change_member_role(
      v_admin_assignment_id,
      'TRAINER'::public.app_role
    );
    RAISE EXCEPTION 'Test failed: final administrator demotion was allowed.';
  EXCEPTION
    WHEN check_violation THEN
      RAISE NOTICE 'PASS: final administrator demotion rejected';
  END;

  -- 8. Attempt to remove Stacey's final ADMIN assignment.
  BEGIN
    PERFORM public.remove_member_role(v_admin_assignment_id);
    RAISE EXCEPTION 'Test failed: final administrator removal was allowed.';
  EXCEPTION
    WHEN check_violation THEN
      RAISE NOTICE 'PASS: final administrator removal rejected';
  END;

  -- 9. Simulate a non-administrator attempting to assign a role.
  PERFORM set_config('request.jwt.claim.sub', v_gh_id::text, true);

  BEGIN
    PERFORM public.assign_member_role(
      v_blank_id,
      'LEARNER'::public.app_role
    );
    RAISE EXCEPTION 'Test failed: non-administrator role assignment was allowed.';
  EXCEPTION
    WHEN insufficient_privilege THEN
      RAISE NOTICE 'PASS: non-administrator role assignment rejected';
  END;

  RAISE NOTICE 'ALL ROLE MANAGEMENT TESTS PASSED';
END;
$test$;

RESET ROLE;

-- Discard every temporary test change.
ROLLBACK;
