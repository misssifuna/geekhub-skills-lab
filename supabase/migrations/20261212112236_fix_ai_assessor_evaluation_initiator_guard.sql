DO $migration$
DECLARE
  v_definition text;
  v_old text := $old$
    IF NEW.initiated_by IS DISTINCT FROM v_actor_id THEN
      RAISE EXCEPTION
        'AI evaluation initiator must match the authorised operation actor';
    END IF;
$old$;
  v_new text := $new$
    IF NEW.initiated_by_ai_assessor_id IS NOT NULL THEN
      IF NEW.initiated_by IS NOT NULL
         OR NEW.initiated_by_ai_assessor_id IS DISTINCT FROM v_actor_id THEN
        RAISE EXCEPTION
          'AI assessor initiator must match the authorised operation actor';
      END IF;
    ELSE
      IF NEW.initiated_by IS DISTINCT FROM v_actor_id THEN
        RAISE EXCEPTION
          'Human initiator must match the authorised operation actor';
      END IF;
    END IF;
$new$;
BEGIN
  SELECT pg_get_functiondef(
    'assessment_private.guard_ai_evaluation_write()'::regprocedure
  ) INTO v_definition;

  IF position(v_old IN v_definition) = 0 THEN
    RAISE EXCEPTION 'Expected AI initiator guard clause was not found; migration aborted';
  END IF;

  v_definition := replace(v_definition, v_old, v_new);
  EXECUTE v_definition;
END
$migration$;
