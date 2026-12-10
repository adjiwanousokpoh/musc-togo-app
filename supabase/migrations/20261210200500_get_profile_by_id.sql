-- MUSC TOGO — détail d'un profil individuel (fiche membre plein écran).
--
-- Retourne les informations publiques d'un profil par son id.
-- Réservé au staff (trésorier, bureau, président, super admin).

create function public.get_profile_by_id(target text)
returns table (
  id text,
  email text,
  phone text,
  first_name text,
  last_name text,
  city text,
  photo_url text,
  sex public.sex,
  birth_date date,
  birth_date_visible boolean,
  role public.user_role,
  membership_status public.membership_status,
  member_number text,
  member_since timestamptz,
  paid_until timestamptz,
  requested_at timestamptz,
  rules_accepted_at timestamptz,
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
         p.sex, p.birth_date, p.birth_date_visible, p.role, p.membership_status,
         p.member_number, p.member_since, p.paid_until, p.requested_at,
         p.rules_accepted_at, p.created_at
  from public.profiles p
  where p.id = target;
end $$;

revoke execute on function public.get_profile_by_id from public, anon;
grant execute on function public.get_profile_by_id to authenticated;
