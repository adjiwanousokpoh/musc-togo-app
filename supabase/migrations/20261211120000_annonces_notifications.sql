-- MUSC TOGO — module Annonces complet et notifications de bout en bout (11 déc.).
--
-- 1. Annonces : date de modification (« modifiée »), lien d'événement qui ne
--    bloque plus la suppression d'un événement, photos du bureau.
-- 2. Notifications : préférences par membre, jetons push des téléphones,
--    fonction centrale app.notify (respecte les préférences), déclencheurs
--    (adhésion, rôle, nouvel événement, changement d'heure ou de lieu,
--    cotisation enregistrée), rappels planifiés (pg_cron : match 1 h avant,
--    événement la veille et 1 h avant, anniversaires du jour, échéance de
--    cotisation), envoi push par la fonction Edge send-push (pg_net).

-- ============================================================ 1. annonces

alter table public.annonces add column if not exists edited_at timestamptz;

alter table public.annonces drop constraint if exists annonces_event_id_fkey;
alter table public.annonces
  add constraint annonces_event_id_fkey
  foreign key (event_id) references public.events (id) on delete set null;

-- Photos des annonces : même écriture que pour les événements (sous-requête
-- directe sur profiles, plus fiable dans le contexte Storage).
drop policy if exists "images des annonces : bureau" on storage.objects;
create policy "images des annonces : bureau"
  on storage.objects for all to authenticated
  using (
    bucket_id = 'posts'
    and exists (
      select 1 from public.profiles
      where id = auth.uid()::text and role in ('board', 'president', 'superadmin')
    )
  )
  with check (
    bucket_id = 'posts'
    and exists (
      select 1 from public.profiles
      where id = auth.uid()::text and role in ('board', 'president', 'superadmin')
    )
  );

-- ============================================================ 2. préférences

create table if not exists public.notification_preferences (
  user_id text primary key default app.uid() references public.profiles (id) on delete cascade,
  matches boolean not null default true,
  events boolean not null default true,
  announcements boolean not null default true,
  dues boolean not null default true,
  birthdays boolean not null default false,
  updated_at timestamptz not null default now()
);

alter table public.notification_preferences enable row level security;

drop policy if exists "préférences : soi-même" on public.notification_preferences;
create policy "préférences : soi-même" on public.notification_preferences for all to authenticated
  using (user_id = app.uid())
  with check (user_id = app.uid());

grant select, insert, update on public.notification_preferences to authenticated;

-- ============================================================ 3. jetons push

create table if not exists public.device_tokens (
  token text primary key,
  user_id text not null references public.profiles (id) on delete cascade,
  platform text not null default 'android' check (platform in ('android', 'ios', 'web')),
  updated_at timestamptz not null default now()
);
create index if not exists device_tokens_user_idx on public.device_tokens (user_id);

alter table public.device_tokens enable row level security;
drop policy if exists "jetons : lecture par soi-même" on public.device_tokens;
create policy "jetons : lecture par soi-même" on public.device_tokens for select to authenticated
  using (user_id = app.uid());
revoke insert, update, delete on public.device_tokens from anon, authenticated;

create or replace function public.register_device_token(p_token text, p_platform text default 'android')
returns void
language plpgsql security definer set search_path = ''
as $$
begin
  if app.uid() is null then
    raise exception 'Connecte-toi pour recevoir les notifications.' using errcode = '28000';
  end if;
  if p_token is null or char_length(p_token) < 20 then
    raise exception 'Jeton de notification invalide.' using errcode = '22023';
  end if;
  insert into public.device_tokens (token, user_id, platform, updated_at)
  values (p_token, app.uid(), coalesce(p_platform, 'android'), now())
  on conflict (token) do update
    set user_id = excluded.user_id, platform = excluded.platform, updated_at = now();
end $$;

create or replace function public.unregister_device_token(p_token text)
returns void
language plpgsql security definer set search_path = ''
as $$
begin
  delete from public.device_tokens where token = p_token and user_id = app.uid();
end $$;

revoke execute on function public.register_device_token(text, text), public.unregister_device_token(text) from public, anon;
grant execute on function public.register_device_token(text, text), public.unregister_device_token(text) to authenticated;

-- ============================================================ 4. notifications

alter table public.notifications add column if not exists pushed_at timestamptz;

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'notifications'
  ) then
    alter publication supabase_realtime add table public.notifications;
  end if;
end $$;

-- Rappels déjà envoyés (évite les doublons des tâches planifiées).
create table if not exists app.notification_log (
  key text primary key,
  created_at timestamptz not null default now()
);

-- Fonction centrale : crée la notification si la personne accepte ce type.
create or replace function app.notify(p_user text, p_type text, p_title text, p_body text, p_link text)
returns void
language plpgsql security definer set search_path = ''
as $$
declare
  pref public.notification_preferences;
begin
  if p_user is null then
    return;
  end if;
  select * into pref from public.notification_preferences where user_id = p_user;
  if found then
    if (p_type = 'match' and not pref.matches)
      or (p_type in ('evenement', 'collecte') and not pref.events)
      or (p_type = 'annonce' and not pref.announcements)
      or (p_type in ('cotisation', 'recu') and not pref.dues)
      or (p_type = 'anniversaire' and not pref.birthdays) then
      return;
    end if;
  elsif p_type = 'anniversaire' then
    return; -- désactivé par défaut (maquette ProfilNotifs)
  end if;
  insert into public.notifications (user_id, type, title, body, link)
  values (p_user, p_type::public.notification_type, left(p_title, 200), coalesce(p_body, ''), p_link);
end $$;

-- Annonce publiée avec « Envoyer une notification » : tous les membres sauf l'auteur.
create or replace function public.notify_on_announcement() returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  if new.notifier then
    perform app.notify(p.id, 'annonce', 'Nouvelle annonce : ' || new.title, left(new.body, 180), '/annonces/' || new.id)
    from public.profiles p
    where p.membership_status = 'member' and p.id <> new.author_id;
  end if;
  return new;
end $$;

-- Adhésion, refus, nouvelle demande, changement de rôle.
create or replace function app.notify_on_profile_change() returns trigger
language plpgsql security definer set search_path = ''
as $$
declare
  role_label text;
begin
  if tg_op = 'UPDATE' and new.membership_status is distinct from old.membership_status then
    if new.membership_status = 'member' then
      perform app.notify(new.id, 'compte', 'Bienvenue dans MUSC TOGO !',
        'Ta demande d''adhésion est acceptée' || coalesce(' : numéro ' || new.member_number, '') || '.', '/accueil');
    elsif new.membership_status = 'refused' then
      perform app.notify(new.id, 'compte', 'Demande non acceptée',
        'Ta demande d''adhésion n''a pas été acceptée. Ouvre l''app pour voir le motif.', '/profil');
    end if;
  end if;

  if new.membership_status = 'pending'
     and (tg_op = 'INSERT' or old.membership_status is distinct from 'pending') then
    perform app.notify(b.id, 'compte', 'Nouvelle demande d''adhésion',
      new.first_name || ' ' || new.last_name || ' (' || new.city || ') demande à rejoindre le club.',
      '/communaute?onglet=adhesions')
    from public.profiles b
    where b.role in ('board', 'president', 'superadmin') and b.id <> new.id;
  end if;

  if tg_op = 'UPDATE' and new.role is distinct from old.role and new.membership_status = 'member' then
    role_label := case new.role
      when 'treasurer' then 'trésorier'
      when 'board' then 'membre du bureau'
      when 'president' then 'président'
      when 'superadmin' then 'super administrateur'
      else 'membre' end;
    perform app.notify(new.id, 'compte', 'Ton rôle a changé', 'Tu es maintenant ' || role_label || '.', '/mon-profil');
  end if;
  return new;
end $$;

drop trigger if exists profiles_notify on public.profiles;
create trigger profiles_notify
after insert or update of membership_status, role on public.profiles
for each row execute function app.notify_on_profile_change();

-- Nouvel événement, changement d'heure ou de lieu.
create or replace function app.notify_on_event_change() returns trigger
language plpgsql security definer set search_path = ''
as $$
declare
  quand text;
begin
  quand := to_char(new.starts_at at time zone 'Africa/Lome', 'DD/MM à HH24"h"MI');
  if tg_op = 'INSERT' then
    perform app.notify(p.id, 'evenement', 'Nouvel événement : ' || new.title,
      'Le ' || quand || coalesce(' · ' || nullif(new.location, ''), '') || '.', '/evenements/' || new.id)
    from public.profiles p
    where p.membership_status = 'member' and p.id <> new.created_by;
  elsif new.cancelled_at is null
     and (new.starts_at is distinct from old.starts_at or new.location is distinct from old.location) then
    perform app.notify(a.user_id, 'evenement', 'Changement : ' || new.title,
      'Nouveau rendez-vous : le ' || quand || coalesce(' · ' || nullif(new.location, ''), '') || '.',
      '/evenements/' || new.id)
    from public.event_attendees a
    where a.event_id = new.id and a.status in ('registered', 'waiting', 'present');
  end if;
  return new;
end $$;

drop trigger if exists events_notify on public.events;
create trigger events_notify
after insert or update of starts_at, location on public.events
for each row execute function app.notify_on_event_change();

-- Cotisation enregistrée (reçu).
create or replace function app.notify_on_payment() returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  if new.status = 'succeeded' and (tg_op = 'INSERT' or old.status is distinct from 'succeeded') then
    perform app.notify(new.user_id, 'recu', 'Ta cotisation est enregistrée',
      'Merci ! ' || new.amount_xof || ' FCFA reçus' || coalesce('. Reçu ' || new.receipt_number, '') ||
      coalesce('. Valable jusqu''au ' || to_char(new.covers_until at time zone 'Africa/Lome', 'DD/MM/YYYY'), '') || '.',
      '/carte');
  end if;
  return new;
end $$;

drop trigger if exists payments_notify on public.payments;
create trigger payments_notify
after insert or update of status on public.payments
for each row execute function app.notify_on_payment();

-- ============================================================ 5. rappels planifiés

create or replace function app.run_scheduled_notifications() returns void
language plpgsql security definer set search_path = ''
as $$
declare
  m record;
  e record;
  today date := (now() at time zone 'Africa/Lome')::date;
  names text;
  n int;
begin
  -- Matchs : 1 h avant le coup d'envoi, à tous les membres.
  for m in
    select x.id, x.kickoff_at, j.doc
    from public.matches x
    cross join lateral (select to_jsonb(x) as doc) j
    where x.status = 'scheduled'
      and x.kickoff_at between now() + interval '30 minutes' and now() + interval '70 minutes'
  loop
    insert into app.notification_log (key) values ('match-1h-' || m.id) on conflict do nothing;
    get diagnostics n = row_count;
    if n = 1 then
      perform app.notify(p.id, 'match', 'Le match commence dans 1 h',
        'Man United – ' || coalesce(
          m.doc ->> 'opponent',
          case when (m.doc ->> 'home_team') ilike '%manchester united%' then m.doc ->> 'away_team' else m.doc ->> 'home_team' end,
          'adversaire') ||
        ' à ' || to_char(m.kickoff_at at time zone 'Africa/Lome', 'HH24:MI') ||
        coalesce('. Projection : ' || (
          select ev.location from public.events ev
          where ev.match_id = m.id and ev.cancelled_at is null limit 1), '') || '.',
        '/matchs')
      from public.profiles p where p.membership_status = 'member';
    end if;
  end loop;

  -- Événements : la veille et 1 h avant, aux inscrits.
  for e in
    select ev.id, ev.title, ev.location, ev.starts_at,
           case when ev.starts_at <= now() + interval '70 minutes' then '1h' else '24h' end as kind
    from public.events ev
    where ev.cancelled_at is null
      and (ev.starts_at between now() + interval '30 minutes' and now() + interval '70 minutes'
        or ev.starts_at between now() + interval '23 hours' and now() + interval '25 hours')
  loop
    insert into app.notification_log (key) values ('event-' || e.kind || '-' || e.id) on conflict do nothing;
    get diagnostics n = row_count;
    if n = 1 then
      perform app.notify(a.user_id, 'evenement',
        case when e.kind = '1h' then 'Dans 1 h : ' else 'Demain : ' end || e.title,
        to_char(e.starts_at at time zone 'Africa/Lome', 'HH24"h"MI') || coalesce(' · ' || nullif(e.location, ''), '') || '.',
        '/evenements/' || e.id)
      from public.event_attendees a
      where a.event_id = e.id and a.status in ('registered', 'present');
    end if;
  end loop;

  -- Anniversaires du jour : un message le matin (à partir de 7 h, heure de Lomé).
  if extract(hour from now() at time zone 'Africa/Lome') >= 7 then
    insert into app.notification_log (key) values ('birthday-' || today) on conflict do nothing;
    get diagnostics n = row_count;
    if n = 1 then
      select string_agg(p.first_name, ', ' order by p.first_name) into names
      from public.profiles p
      where p.membership_status = 'member' and p.birth_date_visible and p.birth_date is not null
        and extract(month from p.birth_date) = extract(month from today)
        and extract(day from p.birth_date) = extract(day from today);
      if names is not null then
        perform app.notify(p.id, 'anniversaire', '🎂 Anniversaire du jour',
          names || case when position(',' in names) > 0
                        then ' fêtent leur anniversaire aujourd''hui.'
                        else ' fête son anniversaire aujourd''hui.' end,
          '/anniversaires')
        from public.profiles p where p.membership_status = 'member';
      end if;
    end if;
  end if;

  -- Cotisation : 7 jours avant l'échéance, puis le lendemain de l'échéance.
  if extract(hour from now() at time zone 'Africa/Lome') >= 8 then
    insert into app.notification_log (key) values ('dues-' || today) on conflict do nothing;
    get diagnostics n = row_count;
    if n = 1 then
      perform app.notify(p.id, 'cotisation', 'Cotisation',
        'Ta cotisation arrive à échéance le ' || to_char(p.paid_until at time zone 'Africa/Lome', 'DD/MM') || '.', '/carte')
      from public.profiles p
      where p.membership_status = 'member' and p.paid_until is not null
        and (p.paid_until at time zone 'Africa/Lome')::date = today + 7;
      perform app.notify(p.id, 'cotisation', 'Cotisation en retard',
        'Ta cotisation est en retard depuis le ' || to_char(p.paid_until at time zone 'Africa/Lome', 'DD/MM') ||
        '. Règle-la auprès d''un trésorier.', '/carte')
      from public.profiles p
      where p.membership_status = 'member' and p.paid_until is not null
        and (p.paid_until at time zone 'Africa/Lome')::date = today - 1;
    end if;
  end if;

  delete from app.notification_log where created_at < now() - interval '60 days';
end $$;

create extension if not exists pg_cron with schema pg_catalog;
grant usage on schema cron to postgres;

do $$
begin
  perform cron.unschedule('musc-notifications')
  where exists (select 1 from cron.job where jobname = 'musc-notifications');
  perform cron.schedule('musc-notifications', '*/10 * * * *', 'select app.run_scheduled_notifications()');
end $$;

-- ============================================================ 6. envoi push

-- Chaque nouvelle notification réveille la fonction Edge send-push, qui relit
-- la notification en base (avec la clé serveur) et l'envoie par FCM aux
-- téléphones de la personne. L'appel ne contient que l'identifiant : la
-- fonction n'envoie que des notifications existantes, une seule fois.
create extension if not exists pg_net with schema extensions;

create or replace function app.push_notification() returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  begin
    perform net.http_post(
      url := 'https://pavsxcycqctosbsujxxy.supabase.co/functions/v1/send-push',
      body := jsonb_build_object('id', new.id),
      headers := '{"Content-Type": "application/json"}'::jsonb
    );
  exception when others then
    -- L'envoi push ne doit jamais empêcher la notification dans l'app.
    null;
  end;
  return new;
end $$;

drop trigger if exists notifications_push on public.notifications;
create trigger notifications_push
after insert on public.notifications
for each row execute function app.push_notification();
