-- Synthetic local-development seed instructions. Do not run against production.
-- Create synthetic auth users through Supabase Auth Admin API first, then set their UUIDs below.
-- The package includes fixtures/projects.json with deterministic example project data.
-- Avoid inserting into auth.users directly; use the Auth API so identities and password records stay valid.

-- Replace the UUID placeholders using IDs returned by local Auth Admin createUser calls.
-- INSERT INTO public.user_profiles (id,email,display_name,status) VALUES
-- ('11111111-1111-4111-8111-111111111111','admin@example.test','Ochre Demo Admin','active'),
-- ('22222222-2222-4222-8222-222222222222','pm@example.test','Ochre Demo PM','active');
-- Then insert practices, memberships, projects, project_memberships and project data per fixtures.

-- This seed file deliberately avoids a fabricated auth.users row. The seed script / user must create local Auth users first.
