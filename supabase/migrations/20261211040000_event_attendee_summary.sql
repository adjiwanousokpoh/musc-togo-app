-- Expose only attendee IDs/status for events visible to members and staff.
-- Profile details are returned separately by the narrowly scoped RPC below.
create policy "inscriptions : lecture des participants aux membres"
  on public.event_attendees for select to authenticated
  using (
    (app.is_member() or app.is_staff())
    and exists (
      select 1 from public.events e
      where e.id = event_id and app.can_read(e.audience)
    )
  );

create or replace function public.event_attendee_summary(p_event_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  result jsonb;
begin
  if not (app.is_member() or app.is_staff()) then
    raise exception 'Accès réservé aux membres.' using errcode = '42501';
  end if;

  if not exists (
    select 1 from public.events e
    where e.id = p_event_id and app.can_read(e.audience)
  ) then
    raise exception 'Événement introuvable.' using errcode = 'P0002';
  end if;

  select jsonb_build_object(
    'count', (
      select count(*)::integer
      from public.event_attendees a
      where a.event_id = p_event_id and a.status in ('registered', 'present')
    ),
    'attendees', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'user_id', preview.user_id,
          'first_name', preview.first_name,
          'last_name', preview.last_name,
          'photo_url', preview.photo_url
        ) order by preview.first_name, preview.last_name
      )
      from (
        select p.id as user_id, p.first_name, p.last_name, p.photo_url
        from public.event_attendees listed
        join public.profiles p on p.id = listed.user_id
        where listed.event_id = p_event_id
          and listed.status in ('registered', 'present')
        order by listed.created_at, p.id
        limit 3
      ) preview
    ), '[]'::jsonb)
  ) into result;

  return result;
end;
$$;

revoke all on function public.event_attendee_summary(uuid) from public, anon;
grant execute on function public.event_attendee_summary(uuid) to authenticated;
