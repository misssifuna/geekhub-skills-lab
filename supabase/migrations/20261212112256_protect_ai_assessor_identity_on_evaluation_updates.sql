DO $migration$
DECLARE
  v_definition text;
  v_old text := $old$
       OR NEW.initiated_by IS DISTINCT FROM OLD.initiated_by
       OR NEW.metadata IS DISTINCT FROM OLD.metadata
$old$;
  v_new text := $new$
       OR NEW.initiated_by IS DISTINCT FROM OLD.initiated_by
       OR NEW.initiated_by_ai_assessor_id IS DISTINCT FROM OLD.initiated_by_ai_assessor_id
       OR NEW.metadata IS DISTINCT FROM OLD.metadata
$new$;
BEGIN
  SELECT pg_get_functiondef(
    'assessment_private.guard_ai_evaluation_write()'::regprocedure
  ) INTO v_definition;

  IF position(v_old IN v_definition) = 0 THEN
    RAISE EXCEPTION 'Expected immutable-identity clause was not found; migration aborted';
  END IF;

  v_definition := replace(v_definition, v_old, v_new);
  EXECUTE v_definition;
END
$migration$;
