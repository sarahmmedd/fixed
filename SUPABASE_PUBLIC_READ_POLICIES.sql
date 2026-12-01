-- PickMe public catalogue read access.
-- Run this in Supabase SQL Editor if the app returns an empty image_library
-- even though rows exist in Table Editor. This does NOT grant write access.

alter table public.image_library enable row level security;
alter table public.destinations enable row level security;
alter table public.places enable row level security;
alter table public.categories enable row level security;
alter table public.destination_categories enable row level security;

drop policy if exists "PickMe catalogue read" on public.image_library;
create policy "PickMe catalogue read" on public.image_library
for select to anon, authenticated using (true);

drop policy if exists "PickMe catalogue read" on public.destinations;
create policy "PickMe catalogue read" on public.destinations
for select to anon, authenticated using (true);

drop policy if exists "PickMe catalogue read" on public.places;
create policy "PickMe catalogue read" on public.places
for select to anon, authenticated using (true);

drop policy if exists "PickMe catalogue read" on public.categories;
create policy "PickMe catalogue read" on public.categories
for select to anon, authenticated using (true);

drop policy if exists "PickMe catalogue read" on public.destination_categories;
create policy "PickMe catalogue read" on public.destination_categories
for select to anon, authenticated using (true);

-- Enable Realtime for admin edits to propagate to open client apps.
do $$
begin
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'destinations') then
    alter publication supabase_realtime add table public.destinations;
  end if;
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'places') then
    alter publication supabase_realtime add table public.places;
  end if;
end $$;
