-- Événements : annulation avec motif, pointage et relance des inscrits.
--
-- Maquettes ActiviteAnnulee, ActiviteGerer, EvenementOptions* (11 déc.).
-- Un événement annulé reste visible (titre barré, motif affiché) ; seuls la
-- présidence et le super administrateur l'annulent. Les membres n'ont ni le
-- droit UPDATE sur event_attendees ni l'écriture des notifications : ces
-- actions passent par des fonctions security definer qui vérifient le rôle.

alter table public.events
  add column if not exists cancelled_at timestamptz,
  add column if not exists cancel_reason text,
  add column if not exists reminded_at timestamptz;

-- ---------------------------------------------------------------- pointage

create or replace function public.set_event_attendance(
  p_event_id uuid,
  p_user_id text,
  p_present boolean
) returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not app.has_role('board', 'president', 'superadmin') then
    raise exception 'Le pointage est réservé au bureau.' using errcode = '42501';
  end if;

  update public.event_attendees
     set status = case when p_present then 'present' else 'registered' end
   where event_id = p_event_id
     and user_id = p_user_id
     and status in ('registered', 'present', 'absent');

  if not found then
    raise exception 'Cette personne n''est pas inscrite à cet événement.' using errcode = 'P0002';
  end if;
end;
$$;

-- ---------------------------------------------------------------- annulation

create or replace function public.cancel_event(p_event_id uuid, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  ev record;
  reason text := btrim(coalesce(p_reason, ''));
begin
  if not app.has_role('president', 'superadmin') then
    raise exception 'Seuls la présidence et le super administrateur peuvent annuler un événement.'
      using errcode = '42501';
  end if;
  if char_length(reason) < 3 then
    raise exception 'Indique le motif de l''annulation.' using errcode = '22023';
  end if;

  select e.id, e.title, e.cancelled_at into ev
    from public.events e
   where e.id = p_event_id
   for update;
  if not found then
    raise exception 'Cet événement n''existe pas.' using errcode = 'P0002';
  end if;
  if ev.cancelled_at is not null then
    raise exception 'Cet événement est déjà annulé.' using errcode = 'P0001';
  end if;

  update public.events
     set cancelled_at = now(), cancel_reason = left(reason, 500)
   where id = p_event_id;

  insert into public.notifications (user_id, type, title, body, link)
  select a.user_id,
         'evenement',
         left('Événement annulé : ' || ev.title, 200),
         'Motif : ' || left(reason, 500),
         '/evenements/' || p_event_id
    from public.event_attendees a
   where a.event_id = p_event_id
     and a.status in ('registered', 'waiting', 'present');
end;
$$;

-- ---------------------------------------------------------------- relance

create or replace function public.remind_event_attendees(p_event_id uuid)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  ev record;
  sent integer;
begin
  if not app.has_role('board', 'president', 'superadmin') then
    raise exception 'La relance est réservée au bureau.' using errcode = '42501';
  end if;

  select e.id, e.title, e.starts_at, e.location, e.cancelled_at, e.reminded_at into ev
    from public.events e
   where e.id = p_event_id
   for update;
  if not found then
    raise exception 'Cet événement n''existe pas.' using errcode = 'P0002';
  end if;
  if ev.cancelled_at is not null then
    raise exception 'Cet événement est annulé.' using errcode = 'P0001';
  end if;
  if ev.starts_at <= now() then
    raise exception 'Cet événement est déjà passé.' using errcode = 'P0001';
  end if;
  if ev.reminded_at is not null and ev.reminded_at > now() - interval '1 hour' then
    raise exception 'Les inscrits ont déjà été relancés il y a moins d''une heure.' using errcode = 'P0001';
  end if;

  insert into public.notifications (user_id, type, title, body, link)
  select a.user_id,
         'evenement',
         left('Rappel : ' || ev.title, 200),
         'Rendez-vous le '
           || to_char(ev.starts_at at time zone 'Africa/Lome', 'DD/MM à HH24:MI')
           || coalesce(' · ' || nullif(ev.location, ''), ''),
         '/evenements/' || p_event_id
    from public.event_attendees a
   where a.event_id = p_event_id
     and a.status = 'registered';
  get diagnostics sent = row_count;

  update public.events set reminded_at = now() where id = p_event_id;
  return sent;
end;
$$;

revoke all on function public.set_event_attendance(uuid, text, boolean) from public, anon;
revoke all on function public.cancel_event(uuid, text) from public, anon;
revoke all on function public.remind_event_attendees(uuid) from public, anon;
grant execute on function public.set_event_attendance(uuid, text, boolean) to authenticated;
grant execute on function public.cancel_event(uuid, text) to authenticated;
grant execute on function public.remind_event_attendees(uuid) to authenticated;

-- ---------------------------------------------------------------- inscriptions

-- Plus d'inscription à un événement annulé.
create or replace function app.guard_event_attendee_insert()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  event_row record;
  attendee_count integer;
begin
  select e.starts_at, e.capacity, e.price_xof, e.cancelled_at
    into event_row
    from public.events e
   where e.id = new.event_id
   for update;

  if not found then
    raise exception 'Cet événement n’existe pas.' using errcode = 'P0002';
  end if;
  if event_row.cancelled_at is not null then
    raise exception 'Cet événement est annulé.' using errcode = 'P0001';
  end if;
  if event_row.starts_at <= now() then
    raise exception 'Les inscriptions sont fermées pour cet événement.' using errcode = 'P0001';
  end if;
  if event_row.price_xof > 0 then
    raise exception 'Cet événement est payant ; contacte le bureau.' using errcode = 'P0001';
  end if;

  if event_row.capacity > 0 then
    select count(*) into attendee_count
      from public.event_attendees a
     where a.event_id = new.event_id
       and a.status in ('registered', 'present');
    if attendee_count >= event_row.capacity then
      raise exception 'Cet événement est complet.' using errcode = 'P0001';
    end if;
  end if;
  return new;
end;
$$;

revoke execute on function app.guard_event_attendee_insert from public, anon, authenticated;
