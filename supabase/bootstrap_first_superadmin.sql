-- MUSC TOGO — initialisation unique du premier super administrateur.
--
-- À exécuter manuellement dans le SQL Editor du projet Supabase, par son
-- propriétaire, après que la personne a vérifié son e-mail dans l'app,
-- créé son profil et accepté le règlement. Ce script n'est PAS une migration
-- récurrente et ne doit jamais être exposé par l'API de l'application.
-- Remplacer l'adresse ci-dessous. Le script s'arrête si un superadmin existe
-- déjà ou si le profil n'est pas dans un état attendu.

do $bootstrap_superadmin$
declare
  target_email text := lower('REMPLACER_PAR_EMAIL_VERIFIE');
  person public.profiles%rowtype;
  member_prefix text;
  member_year int := extract(year from now() at time zone 'UTC')::int;
  member_sequence int;
  member_no text;
begin
  if target_email = '' or target_email = 'remplacer_par_email_verifie' then
    raise exception 'Remplace target_email par l''adresse vérifiée avant exécution.';
  end if;

  if exists (select 1 from public.profiles where role = 'superadmin') then
    raise exception 'Un superadmin existe déjà ; ne pas utiliser le bootstrap initial.';
  end if;

  select * into strict person
    from public.profiles
   where lower(email) = target_email
   for update;

  if person.membership_status not in ('pending', 'member') then
    raise exception 'Le profil doit être membre ou avoir une demande en attente.';
  end if;
  if person.membership_status = 'pending' and person.rules_accepted_at is null then
    raise exception 'Le profil en attente doit avoir accepté le règlement.';
  end if;

  member_no := person.member_number;
  if member_no is null then
    select member_number_prefix into member_prefix
      from public.settings where id = 1;
    insert into app.member_counters as c (year, next)
    values (member_year, 2)
    on conflict (year) do update set next = c.next + 1
    returning next - 1 into member_sequence;
    member_no := format('%s-%s-%s', coalesce(member_prefix, 'MUSC'),
                        member_year, lpad(member_sequence::text, 4, '0'));
  end if;

  update public.profiles
     set membership_status = 'member',
         member_number = member_no,
         member_since = coalesce(member_since, now()),
         role = 'superadmin',
         refusal_reason = null
   where id = person.id;

  -- En SQL Editor, actor_id reste NULL : l'action est celle du propriétaire
  -- du projet, pas une session d'utilisateur de l'application.
  perform app.audit(
    'role.bootstrap_superadmin', person.id, 'profiles/' || person.id,
    jsonb_build_object('membership_status', person.membership_status,
                       'role', person.role, 'member_number', person.member_number),
    jsonb_build_object('membership_status', 'member',
                       'role', 'superadmin', 'member_number', member_no));

  raise notice 'Premier superadmin attribué au profil %, numéro %.', person.id, member_no;
exception
  when no_data_found then
    raise exception 'Aucun profil trouvé pour target_email ; crée le profil dans l''app avant le bootstrap.';
  when too_many_rows then
    raise exception 'Plusieurs profils correspondent à target_email ; arrêt sans modification.';
end
$bootstrap_superadmin$;
