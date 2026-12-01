# Supabase Project Bootstrap

## Important
Create a dedicated Supabase project for GeekHub Skills Lab. Do not reuse the Library Management System project or any production database used by another application.

The migration in `supabase/migrations/20261110000100_identity_and_organisation.sql` is a reviewed starting point, not yet applied to a live project.

## Before applying migrations
1. Create the dedicated Supabase project.
2. Confirm the project is intended for Skills Lab only.
3. Keep the project URL and publishable/anon key in local environment configuration.
4. Keep the service-role key exclusively in trusted server-side secret storage.
5. Review the migration and RLS policies.
6. Apply migrations to a development project first.

## First administrator
The first administrator cannot grant themselves the ADMIN role through the normal client API. This is intentional.

After the first administrator's account has been created through the trusted Supabase dashboard/invitation flow and the auth user has a corresponding profile, an authorised operator must grant the initial role through the Supabase SQL editor.

Example, replacing the UUID with the verified Auth user ID:

```sql
insert into public.role_assignments (member_id, role)
values ('00000000-0000-0000-0000-000000000000', 'ADMIN');
```

Do not use the placeholder UUID. Verify the target account identity before executing this statement. Do not share service-role credentials.

## Private access settings
- Disable public sign-up.
- Provision users through an administrator-controlled invitation process.
- Configure allowed redirect URLs for local, preview, and production environments.
- Enable appropriate email confirmation and recovery settings.
- Review rate limits and authentication policies before launch.

## Environment variables
The frontend may use only:
- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_ANON_KEY`

Never prefix a secret or service-role key with `VITE_`; Vite embeds such values in browser assets.

## Do not connect operational integrations yet
Trello, HubSpot, and Notion connections are deferred until member mapping, scopes, and privacy controls are approved.
