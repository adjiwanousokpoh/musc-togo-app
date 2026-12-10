-- MUSC TOGO — notifications (cahier M2-08, parcours §11.6).
--
-- Table des notifications push/in-app par utilisateur : annonce, anniversaire,
-- match, reçu de cotisation, événement, collecte. Statut lu pour le centre de
-- notifications et le badge « non lues ».
-- Seul le serveur (service_role) insère ; chaque utilisateur ne lit que ses
-- propres notifications et peut les marquer lues.

create type public.notification_type as enum ('annonce', 'anniversaire', 'match', 'recu', 'evenement', 'collecte');

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id text not null references public.profiles (id),
  type public.notification_type not null,
  title text not null check (char_length(title) between 1 and 200),
  body text not null default '',
  link text,
  read boolean not null default false,
  created_at timestamptz not null default now(),
  read_at timestamptz
);

create index notifications_user_idx on public.notifications (user_id, created_at desc);
create index notifications_unread_idx on public.notifications (user_id, read) where read = false;

alter table public.notifications enable row level security;

create policy "notifications : lecture par soi-même" on public.notifications for select to authenticated
  using (user_id = app.uid());

-- Pas d'insert/update/delete côté app : le serveur gère tout (service_role).
revoke insert, update, delete on public.notifications from anon, authenticated;
grant insert on public.notifications to service_role;
grant update on public.notifications to service_role;

-- ---------------------------------------------------------------- marquer lues

create function public.mark_notification_read(notification_id uuid) returns void
language plpgsql security definer set search_path = ''
as $$
begin
  update public.notifications
  set read = true, read_at = now()
  where id = notification_id and user_id = app.uid();
end $$;

create function public.mark_all_notifications_read() returns void
language plpgsql security definer set search_path = ''
as $$
begin
  update public.notifications
  set read = true, read_at = now()
  where user_id = app.uid() and read = false;
end $$;

revoke execute on function public.mark_notification_read, public.mark_all_notifications_read from public, anon;
grant execute on function public.mark_notification_read, public.mark_all_notifications_read to authenticated;

-- ---------------------------------------------------------------- trigger annonce -> notification

-- Lorsqu'une annonce est publiée avec notifier = true et audience = members,
-- une notification est créée pour chaque membre.
create function public.notify_on_announcement() returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  if new.notifier and new.audience = 'members' then
    insert into public.notifications (user_id, type, title, body, link)
    select p.id, 'annonce', new.title, new.body, '/annonces/' || new.id
    from public.profiles p
    where p.membership_status = 'member';
  end if;
  return new;
end $$;

create trigger announcement_notify_trigger
after insert on public.annonces
for each row
execute function public.notify_on_announcement();

-- Grant lecture du trigger aux rôles concernés (déjà couverts par les grants existants).
