-- Autoriser chaque membre à modifier les champs ajoutés au profil.
-- La politique RLS « profil : modification par soi-même » limite toujours
-- ces écritures au profil de la personne connectée.
grant update (profession, bio, whatsapp_number, profession_visible, whatsapp_visible)
  on public.profiles to authenticated;
