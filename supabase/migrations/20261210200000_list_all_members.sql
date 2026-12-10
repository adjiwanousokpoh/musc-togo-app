-- MUSC TOGO — liste de tous les membres (écran « Ma communauté », organigramme bureau).
--
-- Retourne tous les profils avec leur rôle et leur statut d'adhésion.
-- Réservé au staff (trésorier, bureau, président, super admin).

create function public.list_all_members()
returns table (
  id text,
  email text,
  phone text,
  first_name text,
  last_name text,
  city text,
  photo_url text,
  role public.user_role,
  membership_status public.membership_status,
  member_number text,
  member_since timestamptz,
  paid_until timestamptz,
  created_at timestamptz
)
language plpgsql security definer set search_path = ''
as $$
begin
  if not app.is_staff() then
    raise exception 'Réservé au staff du club.' using errcode = '42501';
  end if;

  return query
  select p.id, p.email, p.phone, p.first_name, p.last_name, p.city, p.photo_url,
         p.role, p.membership_status, p.member_number, p.member_since,
         p.paid_until, p.created_at
  from public.profiles p
  order by p.last_name, p.first_name;
end $$;

revoke execute on function public.list_all_members from public, anon;
grant execute on function public.list_all_members to authenticated;
