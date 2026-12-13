SET local check_function_bodies = off;

CREATE TABLE "public"."onboarding_progress" (
  "user_id"                      uuid                     NOT NULL,
  "handbook_read"                boolean                  NOT NULL DEFAULT false,
  "code_of_conduct_acknowledged" boolean                  NOT NULL DEFAULT false,
  "orientation_completed"        boolean                  NOT NULL DEFAULT false,
  "created_at"                   timestamp with time zone NOT NULL DEFAULT now(),
  "updated_at"                   timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "onboarding_progress_pkey" PRIMARY KEY (user_id)
);

ALTER TABLE "public"."onboarding_progress"
  ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE "public"."onboarding_progress" FROM "anon";

CREATE OR REPLACE FUNCTION public.activate_member (
  target_member_id uuid
)
  RETURNS void
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path TO ''
  AS $function$
BEGIN
  IF (SELECT auth.uid()) IS NULL
     OR NOT public.has_role('ADMIN') THEN
    RAISE EXCEPTION 'Administrator permission required';
  END IF;

  UPDATE public.profiles
  SET status = 'ACTIVE'
  WHERE id = target_member_id
    AND status = 'INVITED';

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Member not found or is not invited';
  END IF;
END;
$function$;

REVOKE ALL ON FUNCTION "public"."activate_member"(uuid) FROM PUBLIC, "anon";

ALTER TABLE "public"."onboarding_progress"
  ADD CONSTRAINT "onboarding_progress_user_id_fkey" FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

CREATE TRIGGER onboarding_progress_set_updated_at
  BEFORE UPDATE ON public.onboarding_progress
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();

CREATE POLICY "members can create own onboarding progress" ON "public"."onboarding_progress"
  FOR INSERT
  TO "authenticated"
  WITH CHECK ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY "members can update own onboarding progress" ON "public"."onboarding_progress"
  FOR UPDATE
  TO "authenticated"
  USING ((user_id = ( SELECT auth.uid() AS uid)))
  WITH CHECK ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY "members can view own onboarding progress" ON "public"."onboarding_progress"
  FOR SELECT
  TO "authenticated"
  USING (((user_id = ( SELECT auth.uid() AS uid)) OR ( SELECT public.has_role('ADMIN'::public.app_role) AS has_role)));

CREATE POLICY "members can update own editable profile" ON "public"."profiles"
  FOR UPDATE
  TO "authenticated"
  USING ((id = ( SELECT auth.uid() AS uid)))
  WITH CHECK ((id = ( SELECT auth.uid() AS uid)));

CREATE POLICY "members can delete own avatars" ON "storage"."objects"
  FOR DELETE
  TO "authenticated"
  USING (((bucket_id = 'member-avatars'::text) AND ((storage.foldername(name))[1] = (( SELECT auth.uid() AS uid))::text)));

CREATE POLICY "members can update own avatars" ON "storage"."objects"
  FOR UPDATE
  TO "authenticated"
  USING (((bucket_id = 'member-avatars'::text) AND ((storage.foldername(name))[1] = (( SELECT auth.uid() AS uid))::text)))
  WITH CHECK (((bucket_id = 'member-avatars'::text) AND ((storage.foldername(name))[1] = (( SELECT auth.uid() AS uid))::text)));

CREATE POLICY "members can upload own avatars" ON "storage"."objects"
  FOR INSERT
  TO "authenticated"
  WITH CHECK (((bucket_id = 'member-avatars'::text) AND ((storage.foldername(name))[1] = (( SELECT auth.uid() AS uid))::text)));

CREATE POLICY "members can view permitted avatars" ON "storage"."objects"
  FOR SELECT
  TO "authenticated"
  USING (((bucket_id = 'member-avatars'::text) AND
CASE
    WHEN ((storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'::text) THEN
      public.can_view_member(((storage.foldername(name))[1])::uuid)
    ELSE false
END));

GRANT EXECUTE ON FUNCTION "public"."activate_member"(uuid) TO "authenticated";

REVOKE ALL ON FUNCTION "public"."activate_member"(uuid) FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."activate_member"(uuid) TO "postgres";

GRANT EXECUTE ON FUNCTION "public"."activate_member"(uuid) TO "service_role";

REVOKE ALL ON TABLE "public"."onboarding_progress" FROM "authenticated";

REVOKE ALL ("code_of_conduct_acknowledged") ON TABLE "public"."onboarding_progress" FROM "authenticated";

GRANT INSERT ("code_of_conduct_acknowledged"), UPDATE ("code_of_conduct_acknowledged") ON TABLE "public"."onboarding_progress" TO "authenticated";

REVOKE ALL ("handbook_read") ON TABLE "public"."onboarding_progress" FROM "authenticated";

GRANT INSERT ("handbook_read"), UPDATE ("handbook_read") ON TABLE "public"."onboarding_progress" TO "authenticated";

REVOKE ALL ("orientation_completed") ON TABLE "public"."onboarding_progress" FROM "authenticated";

GRANT INSERT ("orientation_completed"), UPDATE ("orientation_completed") ON TABLE "public"."onboarding_progress" TO "authenticated";

REVOKE ALL ("user_id") ON TABLE "public"."onboarding_progress" FROM "authenticated";

GRANT INSERT ("user_id") ON TABLE "public"."onboarding_progress" TO "authenticated";

GRANT SELECT ON TABLE "public"."onboarding_progress" TO "authenticated";

REVOKE ALL ON TABLE "public"."onboarding_progress" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."onboarding_progress" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."onboarding_progress" TO "service_role";

REVOKE ALL ON TABLE "public"."profiles" FROM "authenticated";

REVOKE ALL ("avatar_url") ON TABLE "public"."profiles" FROM "authenticated";

GRANT UPDATE ("avatar_url") ON TABLE "public"."profiles" TO "authenticated";

REVOKE ALL ("display_name") ON TABLE "public"."profiles" FROM "authenticated";

GRANT UPDATE ("display_name") ON TABLE "public"."profiles" TO "authenticated";

GRANT DELETE, INSERT, SELECT ON TABLE "public"."profiles" TO "authenticated";
