-- Reference: Mita setup SQL already run in the shared project. Do not rerun unnecessarily.
-- Creates app tables + RLS. Does NOT create a password, admin user or storage bucket.
begin;

create table if not exists public.mita_admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);
alter table public.mita_admins enable row level security;
revoke all on public.mita_admins from anon, authenticated, public;
grant select on public.mita_admins to authenticated;
drop policy if exists "mita_admin_own_membership" on public.mita_admins;
create policy "mita_admin_own_membership" on public.mita_admins
  for select to authenticated using ((select auth.uid()) = user_id);

create table if not exists public.mita_rates (
  stay_key text primary key check (stay_key in ('room1','room2','room3','entire')),
  nightly_rate numeric(12,2) check (nightly_rate is null or nightly_rate between 1 and 999999)
);
insert into public.mita_rates (stay_key,nightly_rate)
values ('room1',null),('room2',null),('room3',null),('entire',null)
on conflict (stay_key) do nothing;
alter table public.mita_rates enable row level security;
revoke all on public.mita_rates from anon, authenticated, public;
grant select on public.mita_rates to anon, authenticated;
grant update (nightly_rate) on public.mita_rates to authenticated;
drop policy if exists "mita_rates_public_read" on public.mita_rates;
create policy "mita_rates_public_read" on public.mita_rates for select
  to anon, authenticated using (true);
drop policy if exists "mita_rates_admin_update" on public.mita_rates;
create policy "mita_rates_admin_update" on public.mita_rates for update
  to authenticated
  using (exists (select 1 from public.mita_admins a where a.user_id=(select auth.uid())))
  with check (exists (select 1 from public.mita_admins a where a.user_id=(select auth.uid())));

create table if not exists public.mita_gallery (
  id uuid primary key default gen_random_uuid(),
  object_path text not null unique check (object_path ~ '^gallery/[0-9a-f-]{36}\.(jpg|png|webp)$'),
  title text not null check (char_length(btrim(title)) between 1 and 100),
  caption text not null default '' check (char_length(caption)<=280),
  created_at timestamptz not null default now()
);
alter table public.mita_gallery enable row level security;
revoke all on public.mita_gallery from anon, authenticated, public;
grant select on public.mita_gallery to anon, authenticated;
grant insert (object_path,title,caption), delete on public.mita_gallery to authenticated;
drop policy if exists "mita_gallery_public_read" on public.mita_gallery;
create policy "mita_gallery_public_read" on public.mita_gallery for select
  to anon, authenticated using (true);
drop policy if exists "mita_gallery_admin_insert" on public.mita_gallery;
create policy "mita_gallery_admin_insert" on public.mita_gallery for insert
  to authenticated with check (exists (select 1 from public.mita_admins a where a.user_id=(select auth.uid())));
drop policy if exists "mita_gallery_admin_delete" on public.mita_gallery;
create policy "mita_gallery_admin_delete" on public.mita_gallery for delete
  to authenticated using (exists (select 1 from public.mita_admins a where a.user_id=(select auth.uid())));

-- Create the "mita-gallery" public bucket in Storage using the dashboard
-- with JPG, PNG, WebP allowed and a max file size of 6 MB.
-- Public URL downloads are intentionally public. Listing, uploads and deletion
-- require an authorized admin account. No policies apply to other buckets.
drop policy if exists "mita_storage_admin_insert" on storage.objects;
create policy "mita_storage_admin_insert" on storage.objects for insert to authenticated
 with check (bucket_id='mita-gallery' and name ~ '^gallery/[0-9a-f-]{36}\.(jpg|png|webp)$'
 and exists (select 1 from public.mita_admins a where a.user_id=(select auth.uid())));
drop policy if exists "mita_storage_admin_select" on storage.objects;
create policy "mita_storage_admin_select" on storage.objects for select to authenticated
 using (bucket_id='mita-gallery' and name ~ '^gallery/[0-9a-f-]{36}\.(jpg|png|webp)$'
 and exists (select 1 from public.mita_admins a where a.user_id=(select auth.uid())));
drop policy if exists "mita_storage_admin_delete" on storage.objects;
create policy "mita_storage_admin_delete" on storage.objects for delete to authenticated
 using (bucket_id='mita-gallery' and name ~ '^gallery/[0-9a-f-]{36}\.(jpg|png|webp)$'
 and exists (select 1 from public.mita_admins a where a.user_id=(select auth.uid())));

commit;

-- AFTER creating the administrator in Authentication > Users, run this separately,
-- replacing the placeholder with the user's actual UUID. Do not use their password.
-- insert into public.mita_admins(user_id) values ('PASTE-ADMIN-USER-UUID-HERE') on conflict do nothing;
