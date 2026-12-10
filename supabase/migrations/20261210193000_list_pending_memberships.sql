-- MUSC TOGO — liste des demandes d'adhésion en attente (cahier M2-08, parcours §3).
--
-- Retourne les profils dont l'adhésion est « pending », avec leurs informations
-- pour examen par le bureau, le président ou le super administrateur.
-- Réservé aux rôles board, president, superadmin.

create function public.list_pending_memberships()
returns table (
  id text,
  email text,
  phone text,
  first_name text,
  last_name text,
  city text,
  requested_at timestamptz,
  claims_existing_member boolean,
  refusal_reason text
)
language plpgsql security definer set search_path = ''
as $$
begin
  if not app.has_role('board', 'president', 'superadmin') then
    raise exception 'Réservé au bureau.' using errcode = '42501';
  end if;

  return query
  select p.id, p.email, p.phone, p.first_name, p.last_name, p.city,
         p.requested_at, p.claims_existing_member, p.refusal_reason
  from public.profiles p
  where p.membership_status = 'pending'
  order by p.requested_at asc;
end $$;

revoke execute on function public.list_pending_memberships from public, anon;
grant execute on function public.list_pending_memberships to authenticated;
