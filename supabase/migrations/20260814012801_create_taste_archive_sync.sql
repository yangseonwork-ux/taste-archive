create table public.taste_archives (
  user_id uuid primary key references auth.users (id) on delete cascade,
  payload jsonb not null,
  client_updated_at timestamptz not null,
  updated_at timestamptz not null default now(),
  constraint taste_archives_payload_is_object
    check (jsonb_typeof(payload) = 'object')
);

comment on table public.taste_archives is
  'One local-first Taste Archive document per authenticated user.';

alter table public.taste_archives enable row level security;

revoke all on table public.taste_archives from anon;
grant select, insert, update, delete on table public.taste_archives
  to authenticated;

create policy "taste_archives_select_own"
on public.taste_archives
for select
to authenticated
using ((select auth.uid()) = user_id);

create policy "taste_archives_insert_own"
on public.taste_archives
for insert
to authenticated
with check ((select auth.uid()) = user_id);

create policy "taste_archives_update_own"
on public.taste_archives
for update
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create policy "taste_archives_delete_own"
on public.taste_archives
for delete
to authenticated
using ((select auth.uid()) = user_id);

insert into storage.buckets (
  id,
  name,
  public,
  file_size_limit,
  allowed_mime_types
)
values (
  'taste-images',
  'taste-images',
  false,
  10485760,
  array['image/jpeg', 'image/png', 'image/webp', 'image/heic', 'image/heif']
)
on conflict (id) do update
set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

create policy "taste_images_select_own"
on storage.objects
for select
to authenticated
using (
  bucket_id = 'taste-images'
  and (storage.foldername(name))[1] = (select auth.uid()::text)
);

create policy "taste_images_insert_own"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'taste-images'
  and (storage.foldername(name))[1] = (select auth.uid()::text)
);

create policy "taste_images_update_own"
on storage.objects
for update
to authenticated
using (
  bucket_id = 'taste-images'
  and (storage.foldername(name))[1] = (select auth.uid()::text)
)
with check (
  bucket_id = 'taste-images'
  and (storage.foldername(name))[1] = (select auth.uid()::text)
);

create policy "taste_images_delete_own"
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'taste-images'
  and (storage.foldername(name))[1] = (select auth.uid()::text)
);
