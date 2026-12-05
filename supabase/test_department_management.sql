-- Stage 3: Department Management integration tests.
-- LOCAL DATABASE ONLY. All test changes are rolled back.
-- GH remains the permanent global ADMIN. Stacey remains a global LEARNER.

BEGIN;

SET LOCAL ROLE authenticated;

SELECT set_config(
  'request.jwt.claim.sub',
  '5de86bb4-f7dd-49d7-a9d9-87b495c2ec25',
  true
);

DO $test$
DECLARE
  v_admin_id uuid := '5de86bb4-f7dd-49d7-a9d9-87b495c2ec25';
  v_member_id uuid := '20313ef4-0c3e-465e-9767-be26ee45f5df';
  v_other_member_id uuid := '39238727-5ebe-43e1-9d4b-d18de04ef61c';

  v_department_a uuid;
  v_department_b uuid;
  v_department_c uuid;

  v_scoped_role_a uuid;
  v_scoped_role_b uuid;
  v_scoped_role_member_b uuid;
  v_global_role_id uuid;
  v_member_global_role_id uuid;

  v_visible_memberships integer;
  v_primary_count integer;
BEGIN
  -- 1. Confirm the permanent local administrator.
  IF auth.uid() IS DISTINCT FROM v_admin_id
     OR NOT public.has_role('ADMIN'::public.app_role) THEN
    RAISE EXCEPTION 'Test failed: GH global administrator authentication.';
  END IF;

  RAISE NOTICE 'PASS: permanent GH global administrator authentication';

  -- Stacey must remain a global LEARNER throughout this test.
  IF NOT EXISTS (
    SELECT 1
    FROM public.role_assignments
    WHERE member_id = v_member_id
      AND role = 'LEARNER'::public.app_role
      AND department_id IS NULL
  ) THEN
    RAISE EXCEPTION 'Test failed: Stacey does not have the expected global LEARNER role.';
  END IF;

  -- Give the invited test member a global role, if not already present.
  INSERT INTO public.role_assignments (member_id, role, department_id)
  VALUES (v_other_member_id, 'LEARNER'::public.app_role, NULL)
  ON CONFLICT (member_id, role)
    WHERE department_id IS NULL
  DO NOTHING;

  RAISE NOTICE 'PASS: test members have the required global roles';

  -- 2. Department creation and update.
  v_department_a := public.create_department(
    'Stage 3 Test Department A',
    'stage-3-test-a',
    'Temporary test department A'
  );

  v_department_b := public.create_department(
    'Stage 3 Test Department B',
    'stage-3-test-b',
    'Temporary test department B'
  );

  v_department_c := public.create_department(
    'Stage 3 Test Department C',
    'stage-3-test-c',
    NULL
  );

  PERFORM public.update_department(
    v_department_c,
    'Stage 3 Test Department C Updated',
    'stage-3-test-c-updated',
    'Updated description'
  );

  IF NOT EXISTS (
    SELECT 1
    FROM public.departments
    WHERE id = v_department_c
      AND name = 'Stage 3 Test Department C Updated'
      AND slug = 'stage-3-test-c-updated'
  ) THEN
    RAISE EXCEPTION 'Test failed: department update did not persist.';
  END IF;

  RAISE NOTICE 'PASS: department creation and update';

  -- 3. Membership allocation and primary department rules.
  PERFORM public.assign_member_department(v_member_id, v_department_a, true);

  PERFORM public.assign_member_department(v_other_member_id, v_department_a, true);
  PERFORM public.assign_member_department(v_other_member_id, v_department_b, false);

  -- Repeating a non-primary allocation must not demote an existing primary.
  PERFORM public.assign_member_department(v_member_id, v_department_a, false);

  IF NOT EXISTS (
    SELECT 1
    FROM public.member_departments
    WHERE member_id = v_member_id
      AND department_id = v_department_a
      AND is_primary = true
  ) THEN
    RAISE EXCEPTION 'Test failed: duplicate non-primary assignment demoted the primary membership.';
  END IF;

  PERFORM public.set_primary_department(v_other_member_id, v_department_b);

  SELECT count(*)
  INTO v_primary_count
  FROM public.member_departments
  WHERE member_id = v_other_member_id
    AND is_primary = true;

  IF v_primary_count <> 1
     OR NOT EXISTS (
       SELECT 1
       FROM public.member_departments
       WHERE member_id = v_other_member_id
         AND department_id = v_department_b
         AND is_primary = true
     ) THEN
    RAISE EXCEPTION 'Test failed: primary department was not uniquely updated.';
  END IF;

  RAISE NOTICE 'PASS: membership allocation and primary department rules';

  -- 4. Department-scoped ADMIN must be rejected.
  BEGIN
    PERFORM public.assign_department_role(
      v_member_id, v_department_a, 'ADMIN'::public.app_role
    );
    RAISE EXCEPTION 'Test failed: department-scoped ADMIN was allowed.';
  EXCEPTION
    WHEN check_violation THEN
      RAISE NOTICE 'PASS: department-scoped ADMIN rejected';
  END;

  -- 5. A role cannot be assigned without department membership.
  BEGIN
    PERFORM public.assign_department_role(
      v_admin_id, v_department_a, 'TRAINER'::public.app_role
    );
    RAISE EXCEPTION 'Test failed: role without membership was allowed.';
  EXCEPTION
    WHEN check_violation THEN
      RAISE NOTICE 'PASS: department role requires membership';
  END;

  -- 6. Assign department roles.
  v_scoped_role_a := public.assign_department_role(
    v_member_id, v_department_a, 'SUPERVISOR'::public.app_role
  );

  PERFORM public.assign_department_role(
    v_other_member_id, v_department_a, 'LEARNER'::public.app_role
  );

  v_scoped_role_b := public.assign_department_role(
    v_other_member_id, v_department_b, 'LEARNER'::public.app_role
  );

  -- Directly changing a scoped role into ADMIN must fail.
  BEGIN
    UPDATE public.role_assignments
    SET role = 'ADMIN'::public.app_role
    WHERE id = v_scoped_role_a;

    RAISE EXCEPTION 'Test failed: direct update created a department ADMIN.';
  EXCEPTION
    WHEN check_violation THEN
      RAISE NOTICE 'PASS: direct update cannot create department ADMIN';
  END;

  -- 7. A scoped supervisor sees only memberships in their own active department.
  PERFORM set_config('request.jwt.claim.sub', v_member_id::text, true);

  IF NOT public.can_view_member(v_other_member_id) THEN
    RAISE EXCEPTION 'Test failed: scoped supervisor could not view a department member profile.';
  END IF;

  SELECT count(*)
  INTO v_visible_memberships
  FROM public.member_departments
  WHERE member_id = v_other_member_id;

  IF v_visible_memberships <> 1
     OR NOT EXISTS (
       SELECT 1
       FROM public.member_departments
       WHERE member_id = v_other_member_id
         AND department_id = v_department_a
     ) THEN
    RAISE EXCEPTION 'Test failed: scoped supervisor saw memberships outside their department.';
  END IF;

  RAISE NOTICE 'PASS: scoped supervisor visibility is restricted to department A';

  -- 8. A global TRAINER can see memberships across departments.
  PERFORM set_config('request.jwt.claim.sub', v_admin_id::text, true);

  v_global_role_id := public.assign_member_role(
    v_member_id, 'TRAINER'::public.app_role
  );

  PERFORM set_config('request.jwt.claim.sub', v_member_id::text, true);

  SELECT count(*)
  INTO v_visible_memberships
  FROM public.member_departments
  WHERE member_id = v_other_member_id;

  IF v_visible_memberships <> 2 THEN
    RAISE EXCEPTION 'Test failed: global trainer could not view memberships across departments.';
  END IF;

  RAISE NOTICE 'PASS: global trainer can view memberships across departments';

  -- Remove the temporary global TRAINER. Stacey retains global LEARNER.
  PERFORM set_config('request.jwt.claim.sub', v_admin_id::text, true);
  PERFORM public.remove_member_role(v_global_role_id);

  -- 9. A membership cannot be removed while department roles remain.
  BEGIN
    PERFORM public.remove_member_department(v_member_id, v_department_a);
    RAISE EXCEPTION 'Test failed: membership with an assigned department role was removed.';
  EXCEPTION
    WHEN check_violation THEN
      RAISE NOTICE 'PASS: membership removal blocked while department roles remain';
  END;

  -- 10. Department roles do not count as global roles.
  SELECT id
  INTO v_member_global_role_id
  FROM public.role_assignments
  WHERE member_id = v_member_id
    AND role = 'LEARNER'::public.app_role
    AND department_id IS NULL;

  BEGIN
    PERFORM public.remove_member_role(v_member_global_role_id);
    RAISE EXCEPTION 'Test failed: final global role removal was allowed.';
  EXCEPTION
    WHEN check_violation THEN
      RAISE NOTICE 'PASS: department role does not satisfy global-role requirement';
  END;

  -- Give Stacey a supervisor role in B while it is active.
  PERFORM public.assign_member_department(v_member_id, v_department_b, false);

  v_scoped_role_member_b := public.assign_department_role(
    v_member_id, v_department_b, 'SUPERVISOR'::public.app_role
  );

  PERFORM set_config('request.jwt.claim.sub', v_member_id::text, true);

  IF NOT public.can_view_department_membership(
    v_other_member_id, v_department_b
  ) THEN
    RAISE EXCEPTION 'Test failed: supervisor could not view B membership while B was active.';
  END IF;

  RAISE NOTICE 'PASS: scoped supervisor can view membership in active department B';

  PERFORM set_config('request.jwt.claim.sub', v_admin_id::text, true);

  -- 11. Deactivation preserves membership and role history.
  PERFORM public.set_department_status(v_department_b, false);

  IF NOT EXISTS (
    SELECT 1
    FROM public.member_departments
    WHERE member_id = v_other_member_id
      AND department_id = v_department_b
  ) THEN
    RAISE EXCEPTION 'Test failed: deactivation removed historical membership.';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM public.role_assignments
    WHERE id = v_scoped_role_b
  ) THEN
    RAISE EXCEPTION 'Test failed: deactivation removed historical department role.';
  END IF;

  RAISE NOTICE 'PASS: deactivation preserves historical memberships and roles';

  -- New membership allocation in an inactive department must fail.
  BEGIN
    PERFORM public.assign_member_department(
      v_member_id, v_department_b, false
    );
    RAISE EXCEPTION 'Test failed: assignment to inactive department was allowed.';
  EXCEPTION
    WHEN check_violation THEN
      RAISE NOTICE 'PASS: inactive department rejects new memberships';
  END;

  -- New department roles in an inactive department must fail.
  BEGIN
    PERFORM public.assign_department_role(
      v_member_id, v_department_b, 'LEARNER'::public.app_role
    );
    RAISE EXCEPTION 'Test failed: role assignment to inactive department was allowed.';
  EXCEPTION
    WHEN check_violation THEN
      RAISE NOTICE 'PASS: inactive department rejects new department roles';
  END;

  -- 12. A scoped supervisor in A must not see B memberships after B is deactivated.
  PERFORM set_config('request.jwt.claim.sub', v_member_id::text, true);

  IF public.can_view_department_membership(
    v_other_member_id, v_department_b
  ) THEN
    RAISE EXCEPTION 'Test failed: scoped supervisor can view an inactive department membership.';
  END IF;

  RAISE NOTICE 'PASS: scoped supervisory visibility excludes inactive departments';

  -- Remove Stacey's temporary B role and membership after the visibility test.
  PERFORM set_config('request.jwt.claim.sub', v_admin_id::text, true);
  PERFORM public.remove_department_role(v_scoped_role_member_b);
  PERFORM public.remove_member_department(v_member_id, v_department_b);

  -- 13. Changing the primary department must work even when the old primary
  -- membership belongs to an inactive department.
  PERFORM set_config('request.jwt.claim.sub', v_admin_id::text, true);

  PERFORM public.set_primary_department(v_other_member_id, v_department_a);

  IF NOT EXISTS (
    SELECT 1
    FROM public.member_departments
    WHERE member_id = v_other_member_id
      AND department_id = v_department_b
      AND is_primary = false
  ) OR NOT EXISTS (
    SELECT 1
    FROM public.member_departments
    WHERE member_id = v_other_member_id
      AND department_id = v_department_a
      AND is_primary = true
  ) THEN
    RAISE EXCEPTION 'Test failed: primary department change did not preserve inactive membership history.';
  END IF;

  RAISE NOTICE 'PASS: primary department can change despite inactive historical membership';

  -- 14. A non-administrator cannot create a department.
  PERFORM set_config('request.jwt.claim.sub', v_member_id::text, true);

  BEGIN
    PERFORM public.create_department(
      'Unauthorized Department',
      'unauthorized-department',
      NULL
    );
    RAISE EXCEPTION 'Test failed: non-administrator created a department.';
  EXCEPTION
    WHEN insufficient_privilege THEN
      RAISE NOTICE 'PASS: non-administrator department management rejected';
  END;

  -- 15. Administrators may remove a department role from an inactive department.
  PERFORM set_config('request.jwt.claim.sub', v_admin_id::text, true);

  PERFORM public.remove_department_role(v_scoped_role_b);

  IF EXISTS (
    SELECT 1
    FROM public.role_assignments
    WHERE id = v_scoped_role_b
  ) THEN
    RAISE EXCEPTION 'Test failed: department role removal did not take effect.';
  END IF;

  RAISE NOTICE 'PASS: historical department role can be explicitly removed';

  -- Remove Stacey's department role before removing her membership.
  PERFORM public.remove_department_role(v_scoped_role_a);
  PERFORM public.remove_member_department(v_member_id, v_department_a);

  IF EXISTS (
    SELECT 1
    FROM public.member_departments
    WHERE member_id = v_member_id
      AND department_id = v_department_a
  ) THEN
    RAISE EXCEPTION 'Test failed: membership removal after role removal did not take effect.';
  END IF;

  RAISE NOTICE 'PASS: membership removal after department role removal';

  -- 16. Department reactivation.
  PERFORM public.set_department_status(v_department_b, true);

  IF NOT EXISTS (
    SELECT 1
    FROM public.departments
    WHERE id = v_department_b
      AND is_active = true
  ) THEN
    RAISE EXCEPTION 'Test failed: department reactivation did not persist.';
  END IF;

  RAISE NOTICE 'PASS: department reactivation';
  RAISE NOTICE 'ALL STAGE 3 DEPARTMENT MANAGEMENT TESTS PASSED';
END;
$test$;

RESET ROLE;

ROLLBACK;
