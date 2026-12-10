-- Ajout du pays au profil (nom complet, par défaut Togo).
alter table public.profiles
  add column country text not null default 'Togo'
  check (char_length(country) between 1 and 100);

-- Autoriser l'écriture du pays à l'inscription et la modification.
grant insert (country) on public.profiles to authenticated;
grant update (country) on public.profiles to authenticated;
