# PickMe Supabase + UI update notes

## What changed

- The client Home destination cards now load every destination row from `public.destinations`; names, descriptions, IDs, and images come from Supabase. Destination images no longer come from local assets.
- Admin destination management loads the database destinations and writes add/edit/delete operations to Supabase using the real UUIDs.
- Destination and Place image pickers both query `public.image_library` (`id`, `image_name`, `image_url`) and preview remote URLs. No destination/place picker uses local image assets.
- Destination categories are loaded from `public.categories`; destination-category links are added to `public.destination_categories` when saving.
- `PlacesCubit` loads all records from `public.places`, using the real `destination_id` and `category_id` relationships. Add/edit/delete operations now write to Supabase rather than changing only local Cubit state.
- Place form categories are loaded from `destination_categories` for the selected destination. New places save the selected `destination_categories.id` as `places.category_id`.
- Place details and destination details show only fields available in the supplied schema (name, description, image URL, category, estimated cost). Fake ratings, hours, and budget tiers were removed from those detail displays.
- Destination and place Cubits subscribe to Supabase Realtime changes so open app sessions can refresh when rows are edited. Run the SQL below to enable catalogue reads and Realtime publication.
- The Home and Admin Dashboard destination imagery now uses Supabase image URLs. Brand/logo assets remain local.
- The existing screen layout and warm cream/yellow/brown visual direction were retained; no separate Theme or Design System file was introduced.

## Required Supabase SQL

Run `SUPABASE_PUBLIC_READ_POLICIES.sql` in the Supabase SQL Editor. It enables public read access for the app's public catalogue tables and adds `destinations` and `places` to `supabase_realtime` if they are not already included.

The SQL grants SELECT only. Keep the existing authenticated/admin write policies for INSERT, UPDATE, and DELETE. If admin saves fail with an RLS error, adjust the write policies for the admin role rather than making the tables publicly writable.

## Validation note

The editing environment did not have Flutter/Dart CLI installed, so `flutter analyze`, a device build, and live Supabase tests could not be run here. After applying the SQL, run `flutter pub get`, `flutter analyze`, and test admin add/edit/delete plus the client Home and trip-planning flow on a device.
