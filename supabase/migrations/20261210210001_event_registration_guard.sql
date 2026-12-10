-- Enforce event date, free entry and capacity inside PostgreSQL so concurrent
-- registrations cannot exceed the limit. Waiting-list policy remains open.
create or replace function app.guard_event_attendee_insert()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  event_row record;
  attendee_count integer;
begin
  select e.starts_at, e.capacity, e.price_xof
    into event_row
    from public.events e
   where e.id = new.event_id
   for update;

  if not found then
    raise exception 'Cet événement n’existe pas.' using errcode = 'P0002';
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

drop trigger if exists event_attendees_capacity_guard on public.event_attendees;
create trigger event_attendees_capacity_guard
before insert on public.event_attendees
for each row execute function app.guard_event_attendee_insert();

revoke execute on function app.guard_event_attendee_insert from public, anon, authenticated;
