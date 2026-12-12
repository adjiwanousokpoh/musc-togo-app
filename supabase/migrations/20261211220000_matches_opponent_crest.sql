-- Écusson de l'adversaire (URL fournie par football-data.org).
alter table public.matches add column if not exists opponent_crest text;
