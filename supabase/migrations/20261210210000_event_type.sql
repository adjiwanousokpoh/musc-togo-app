-- Type d'événement utilisé par les écrans et les Edge Functions.
-- Les lignes existantes reçoivent le type par défaut "meeting".
alter table public.events
  add column if not exists type text not null default 'meeting'
  check (type in ('screening', 'outing', 'meeting', 'generalAssembly', 'social'));

comment on column public.events.type is 'Catégorie de l’événement du club.';
