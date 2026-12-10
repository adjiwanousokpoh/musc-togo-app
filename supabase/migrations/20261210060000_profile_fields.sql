-- Nouveaux champs du profil membre (bio, profession, WhatsApp)
-- Décision Adjiwanou 10 déc. 2026

alter table public.profiles
  add column if not exists profession text,
  add column if not exists bio text,
  add column if not exists whatsapp_number text,
  add column if not exists profession_visible boolean not null default true,
  add column if not exists whatsapp_visible boolean not null default false;
