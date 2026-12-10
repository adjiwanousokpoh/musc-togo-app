-- Alignement sur les écrans de l'app (T05, branchement).

-- Événements : type (projection, sortie, réunion, AG, convivial) et match
-- lié (projection d'un match).
create type public.event_type as enum ('screening', 'outing', 'meeting', 'general_assembly', 'social');
alter table public.events
  add column type public.event_type not null default 'meeting',
  add column match_id text references public.matches (id) on delete set null;

-- Matchs : vus du côté de Manchester United (adversaire, domicile ou non,
-- buts pour / contre). La table est vide : on la reprend simplement.
alter table public.matches
  drop column home_team,
  drop column away_team,
  drop column home_score,
  drop column away_score,
  add column opponent text not null,
  add column home boolean not null,
  add column goals_for int check (goals_for >= 0),
  add column goals_against int check (goals_against >= 0);

-- Mises à jour en direct dans l'app (Supabase Realtime, filtré par les
-- mêmes règles RLS que les lectures).
alter publication supabase_realtime add table
  public.profiles, public.posts, public.events, public.event_attendees, public.matches, public.payments;
