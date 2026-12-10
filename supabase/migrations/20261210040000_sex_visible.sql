-- Profil (maquette Inscription 3) : la personne choisit si son sexe est
-- visible sur son profil, comme pour sa date d'anniversaire.
alter table public.profiles add column sex_visible boolean not null default false;
grant insert (sex_visible), update (sex_visible) on public.profiles to authenticated;
