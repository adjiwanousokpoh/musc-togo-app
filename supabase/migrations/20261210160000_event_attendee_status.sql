-- Étend les statuts d'inscription aux événements pour supporter la liste
-- d'attente et le pointage de présence (scan QR à l'entrée).
-- Valeurs : registered (inscrit), waiting (liste d'attente), present (présent), absent (absent).
alter table public.event_attendees
  drop constraint event_attendees_status_check;

alter table public.event_attendees
  add constraint event_attendees_status_check
  check (status in ('registered', 'waiting', 'present', 'absent'));

-- Index pour accélérer les requêtes du bureau par statut.
create index event_attendees_event_status_idx on public.event_attendees (event_id, status);
