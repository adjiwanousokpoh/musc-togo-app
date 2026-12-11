-- Recréer la policy Storage events avec sous-requête directe sur profiles
-- (app.has_role sans security definer peut être instable en contexte Storage).
drop policy if exists "images des evenements : bureau" on storage.objects;

create policy "images des evenements : bureau"
  on storage.objects for all to authenticated
  using (
    bucket_id = 'events'
    and exists (
      select 1 from public.profiles
      where id = auth.uid()::text
        and role in ('board', 'president', 'superadmin')
    )
  )
  with check (
    bucket_id = 'events'
    and exists (
      select 1 from public.profiles
      where id = auth.uid()::text
        and role in ('board', 'president', 'superadmin')
    )
  );
