-- Colonne image_url sur la table events.
alter table public.events add column if not exists image_url text;

-- Bucket events : images de couverture des événements.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('events', 'events', true, 5 * 1024 * 1024, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;

-- Le bureau peut uploader/supprimer les images des événements.
create policy "images des evenements : bureau"
  on storage.objects for all to authenticated
  using  (bucket_id = 'events' and app.has_role('board', 'president', 'superadmin'))
  with check (bucket_id = 'events' and app.has_role('board', 'president', 'superadmin'));
