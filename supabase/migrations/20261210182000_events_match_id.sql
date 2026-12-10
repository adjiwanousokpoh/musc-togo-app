-- MUSC TOGO — lien événement ↔ match (cahier M2-08, parcours §11.4).
--
-- Un événement peut être lié à un match de Manchester United (projection par
-- exemple). Le match est synchronisé par l'Edge Function sync-matches
-- (gérée côté app par Claude). match_id référence public.matches (id texte).

alter table public.events
  add column if not exists match_id text references public.matches (id);

create index if not exists events_match_idx on public.events (match_id);

comment on column public.events.match_id is 'Identifiant du match Manchester United lié à cet événement (projection, sortie, etc.).';
