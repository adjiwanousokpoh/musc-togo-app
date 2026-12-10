-- MUSC TOGO — table « annonces » (renommage des « actualités / posts »).
-- Décision Adjiwanou 2026-12-10 : deux types de contenu, événements et
-- annonces. Une annonce peut être liée à un événement (event_id facultatif)
-- et peut notifier les membres à sa publication.
--
-- Cette migration renomme la table public.posts en public.annonces et y
-- ajoute les champs spécifiques aux annonces. Les grants et politiques
-- existants sur posts suivent le renommage ; on les recrée explicitement
-- avec le nouveau nom pour clarté.

create type public.announcement_type as enum ('message', 'evenement');

alter table public.posts rename to public.annonces;

alter index public.posts_feed_idx rename to public.annonces_feed_idx;

alter trigger public.posts_touch on public.annonces rename to public.annonces_touch;

drop policy if exists "actualités : lecture selon le public" on public.annonces;
create policy "annonces : lecture selon le public" on public.annonces for select
  using (app.can_read(audience));

drop policy if exists "actualités : création par le bureau" on public.annonces;
create policy "annonces : création par le bureau" on public.annonces for insert to authenticated
  with check (app.has_role('board', 'president', 'superadmin') and author_id = app.uid());

drop policy if exists "actualités : modification par le bureau" on public.annonces;
create policy "annonces : modification par le bureau" on public.annonces for update to authenticated
  using (app.has_role('board', 'president', 'superadmin'))
  with check (app.has_role('board', 'president', 'superadmin'));

drop policy if exists "actualités : suppression par le bureau" on public.annonces;
create policy "annonces : suppression par le bureau" on public.annonces for delete to authenticated
  using (app.has_role('board', 'president', 'superadmin'));

alter table public.annonces
  add column event_id uuid references public.events (id),
  add column type public.announcement_type not null default 'message',
  add column notifier boolean not null default false;

create index annonces_event_idx on public.annonces (event_id);

grant select on public.annonces to anon, authenticated;
grant insert, update, delete on public.annonces to authenticated;

-- Images des annonces : le bureau (bucket 'posts' conservé, noms de
-- politiques mis à jour pour cohérence).
drop policy if exists "images des actualités : bureau" on storage.objects;
create policy "images des annonces : bureau" on storage.objects for all to authenticated
  using (bucket_id = 'posts' and app.has_role('board', 'president', 'superadmin'))
  with check (bucket_id = 'posts' and app.has_role('board', 'president', 'superadmin'));
