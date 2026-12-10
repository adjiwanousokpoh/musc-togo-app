-- MUSC TOGO — schéma initial (T05, portage depuis Firebase, décision du 10 déc.).
--
-- Principe du guide technique : le serveur décide. Une personne crée son
-- profil et modifie ses informations personnelles ; tout ce qui donne des
-- droits (statut d'adhésion, rôle, numéro de membre, paiements, échéance de
-- cotisation) ne change qu'à travers les fonctions « security definer » plus
-- bas, qui vérifient qui appelle.
--
-- Identifiant d'une personne : le « sub » de son jeton de connexion, en texte.
-- Ainsi un compte Supabase (e-mail) et un compte Firebase (SMS, « third-party
-- auth ») se traitent de la même façon.
--
-- Rôles (un seul par personne, décision du 10 déc.) :
--   treasurer : cotisations et paiements ;
--   board     : bureau, publications, événements, adhésions ;
--   president : comme le bureau, et attribue les rôles ;
--   superadmin: tout.

-- ============================================================ schéma interne

create schema if not exists app;
grant usage on schema app to anon, authenticated;

create type public.membership_status as enum ('none', 'pending', 'member', 'refused');
create type public.user_role as enum ('treasurer', 'board', 'president', 'superadmin');
create type public.audience as enum ('public', 'members');
create type public.sex as enum ('male', 'female');

-- Identifiant de la personne connectée (null pour un visiteur).
create function app.uid() returns text
language sql stable
as $$ select nullif(current_setting('request.jwt.claims', true)::jsonb ->> 'sub', '') $$;

-- ============================================================ profils

create table public.profiles (
  id text primary key default app.uid(),
  email text,
  phone text,
  first_name text not null check (char_length(first_name) between 1 and 60),
  last_name text not null check (char_length(last_name) between 1 and 60),
  city text not null check (char_length(city) between 1 and 60),
  photo_url text,
  sex public.sex,
  birth_date date,
  -- Choix de la personne : sa date d'anniversaire est-elle visible des membres ?
  birth_date_visible boolean not null default false,
  fcm_tokens text[] not null default '{}' check (cardinality(fcm_tokens) <= 10),

  membership_status public.membership_status not null default 'none',
  requested_at timestamptz,
  claims_existing_member boolean,
  rules_accepted_at timestamptz,
  refusal_reason text,
  member_number text unique,
  member_since timestamptz,
  role public.user_role,
  paid_until timestamptz,

  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  constraint profiles_contact check (email is not null or phone is not null),
  constraint profiles_email_format check (email is null or email ~ '^[^\s@]+@[^\s@]+\.[^\s@]{2,}$'),
  constraint profiles_phone_format check (phone is null or phone ~ '^\+[1-9][0-9]{7,14}$')
);
create unique index profiles_email_key on public.profiles (lower(email)) where email is not null;
create unique index profiles_phone_key on public.profiles (phone) where phone is not null;
create index profiles_pending_idx on public.profiles (requested_at) where membership_status = 'pending';

-- Rôle et qualité de membre de la personne connectée. « security definer » :
-- lit profiles sans repasser par ses règles (sinon les règles s'appellent
-- elles-mêmes).
create function app.my_role() returns public.user_role
language sql stable security definer set search_path = ''
as $$ select role from public.profiles where id = app.uid() $$;

create function app.is_member() returns boolean
language sql stable security definer set search_path = ''
as $$ select coalesce((select membership_status = 'member' from public.profiles where id = app.uid()), false) $$;

create function app.has_role(variadic roles public.user_role[]) returns boolean
language sql stable
as $$ select coalesce(app.my_role() = any (roles), false) $$;

-- Toute personne qui a un rôle (trésorier, bureau, président, super admin).
create function app.is_staff() returns boolean
language sql stable
as $$ select app.my_role() is not null $$;

-- Contenu public : visible sans compte. Contenu « members » : membres et rôles.
create function app.can_read(aud public.audience) returns boolean
language sql stable
as $$ select aud = 'public' or app.is_member() or app.is_staff() $$;

create function app.touch_updated_at() returns trigger
language plpgsql
as $$ begin new.updated_at := now(); return new; end $$;

create trigger profiles_touch before update on public.profiles
for each row execute function app.touch_updated_at();

alter table public.profiles enable row level security;

create policy "profil : lecture par soi-même et les rôles" on public.profiles
  for select to authenticated using (id = app.uid() or app.is_staff());

-- Création à l'inscription : toujours « inscrit », avec l'e-mail ou le
-- téléphone du compte de connexion (pas celui de quelqu'un d'autre).
create policy "profil : création par soi-même" on public.profiles
  for insert to authenticated with check (
    id = app.uid()
    and (email is null or lower(email) = lower(auth.jwt() ->> 'email'))
    and (phone is null or phone = coalesce(auth.jwt() ->> 'phone_number', '+' || (auth.jwt() ->> 'phone')))
  );

create policy "profil : modification par soi-même" on public.profiles
  for update to authenticated using (id = app.uid()) with check (id = app.uid());

-- Colonnes que la personne peut écrire elle-même ; le reste passe par les
-- fonctions plus bas. Pas de suppression directe (anonymisation par le
-- serveur, l'historique financier est conservé).
revoke insert, update, delete on public.profiles from anon, authenticated;
grant insert (id, email, phone, first_name, last_name, city, photo_url, sex, birth_date, birth_date_visible, fcm_tokens)
  on public.profiles to authenticated;
grant update (first_name, last_name, city, photo_url, sex, birth_date, birth_date_visible, fcm_tokens)
  on public.profiles to authenticated;

-- Anniversaires du mois (décision du 10 déc.) : prénom, nom et jour, pour les
-- membres qui ont choisi de rendre leur date visible. Jamais l'année.
create function public.birthdays_of_month(month int default extract(month from now())::int)
returns table (id text, first_name text, last_name text, photo_url text, day int)
language sql stable security definer set search_path = ''
as $$
  select p.id, p.first_name, p.last_name, p.photo_url, extract(day from p.birth_date)::int
  from public.profiles p
  where (app.is_member() or app.is_staff())
    and p.membership_status = 'member'
    and p.birth_date_visible
    and extract(month from p.birth_date) = month
  order by 5, 3, 2
$$;

-- ============================================================ paramètres

create table public.settings (
  id int primary key default 1 check (id = 1),
  -- Préfixe des numéros de membre PREFIXE-AAAA-NNNN (point ouvert : MUSC ou MUSCU).
  member_number_prefix text not null default 'MUSC',
  -- Cotisation (T03 : pas encore fixée par le bureau).
  dues_amount_xof int check (dues_amount_xof > 0),
  dues_period_months int check (dues_period_months > 0),
  updated_at timestamptz not null default now()
);
insert into public.settings (id) values (1);

alter table public.settings enable row level security;
create policy "paramètres : lecture par tous" on public.settings for select using (true);
create policy "paramètres : super admin" on public.settings
  for update to authenticated using (app.has_role('superadmin')) with check (app.has_role('superadmin'));
revoke insert, delete on public.settings from anon, authenticated;

create table app.member_counters (
  year int primary key,
  next int not null default 1
);

-- ============================================================ journal d'audit

create table public.audit_log (
  id bigint generated always as identity primary key,
  at timestamptz not null default now(),
  action text not null,
  actor_id text,
  target_id text,
  entity text,
  before jsonb,
  after jsonb
);
alter table public.audit_log enable row level security;
create policy "audit : super admin" on public.audit_log
  for select to authenticated using (app.has_role('superadmin'));
revoke insert, update, delete on public.audit_log from anon, authenticated;

create function app.audit(action text, target text, entity text, before jsonb, after jsonb) returns void
language sql security definer set search_path = ''
as $$ insert into public.audit_log (action, actor_id, target_id, entity, before, after)
      values (action, app.uid(), target, entity, before, after) $$;

-- ============================================================ actualités

create table public.posts (
  id uuid primary key default gen_random_uuid(),
  audience public.audience not null default 'public',
  title text not null check (char_length(title) between 1 and 200),
  body text not null default '',
  image_url text,
  pinned boolean not null default false,
  author_id text not null default app.uid() references public.profiles (id),
  published_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index posts_feed_idx on public.posts (pinned desc, published_at desc);
create trigger posts_touch before update on public.posts for each row execute function app.touch_updated_at();

alter table public.posts enable row level security;
create policy "actualités : lecture selon le public" on public.posts for select using (app.can_read(audience));
create policy "actualités : création par le bureau" on public.posts for insert to authenticated
  with check (app.has_role('board', 'president', 'superadmin') and author_id = app.uid());
create policy "actualités : modification par le bureau" on public.posts for update to authenticated
  using (app.has_role('board', 'president', 'superadmin')) with check (app.has_role('board', 'president', 'superadmin'));
create policy "actualités : suppression par le bureau" on public.posts for delete to authenticated
  using (app.has_role('board', 'president', 'superadmin'));

-- ============================================================ matchs

-- Alimentés par le serveur (API de données sportives) ; lecture pour tous.
create table public.matches (
  id text primary key,
  competition text not null,
  home_team text not null,
  away_team text not null,
  kickoff_at timestamptz not null,
  venue text,
  status text not null default 'scheduled' check (status in ('scheduled', 'live', 'finished', 'postponed')),
  home_score int,
  away_score int,
  updated_at timestamptz not null default now()
);
create index matches_kickoff_idx on public.matches (kickoff_at);
alter table public.matches enable row level security;
create policy "matchs : lecture par tous" on public.matches for select using (true);
revoke insert, update, delete on public.matches from anon, authenticated;

-- ============================================================ événements

create table public.events (
  id uuid primary key default gen_random_uuid(),
  audience public.audience not null default 'members',
  title text not null check (char_length(title) between 1 and 200),
  description text not null default '',
  location text,
  starts_at timestamptz not null,
  ends_at timestamptz,
  capacity int not null default 0 check (capacity >= 0), -- 0 = sans limite
  price_xof int not null default 0 check (price_xof >= 0),
  created_by text not null default app.uid() references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index events_starts_idx on public.events (starts_at);
create trigger events_touch before update on public.events for each row execute function app.touch_updated_at();

alter table public.events enable row level security;
create policy "événements : lecture selon le public" on public.events for select using (app.can_read(audience));
create policy "événements : création par le bureau" on public.events for insert to authenticated
  with check (app.has_role('board', 'president', 'superadmin'));
create policy "événements : modification par le bureau" on public.events for update to authenticated
  using (app.has_role('board', 'president', 'superadmin')) with check (app.has_role('board', 'president', 'superadmin'));
create policy "événements : suppression par le bureau" on public.events for delete to authenticated
  using (app.has_role('board', 'president', 'superadmin'));

create table public.event_attendees (
  event_id uuid not null references public.events (id) on delete cascade,
  user_id text not null default app.uid() references public.profiles (id),
  status text not null default 'registered' check (status = 'registered'),
  created_at timestamptz not null default now(),
  primary key (event_id, user_id)
);
alter table public.event_attendees enable row level security;
create policy "inscriptions : lecture par soi-même et le bureau" on public.event_attendees for select to authenticated
  using (user_id = app.uid() or app.has_role('board', 'president', 'superadmin'));
-- Chacun s'inscrit à un événement gratuit qu'il peut voir ; les événements
-- payants passeront par le paiement (serveur).
create policy "inscriptions : soi-même, événement gratuit" on public.event_attendees for insert to authenticated
  with check (
    user_id = app.uid()
    and exists (select 1 from public.events e where e.id = event_id and e.price_xof = 0 and app.can_read(e.audience))
  );
create policy "inscriptions : désinscription" on public.event_attendees for delete to authenticated
  using (user_id = app.uid() or app.has_role('board', 'president', 'superadmin'));
revoke update on public.event_attendees from anon, authenticated;

-- ============================================================ paiements

create table public.payments (
  id uuid primary key default gen_random_uuid(),
  user_id text not null references public.profiles (id),
  purpose text not null default 'dues' check (purpose = 'dues'),
  amount_xof int not null check (amount_xof > 0),
  -- V1 : espèces enregistrées par le trésorier. V2 : Mobile Money (webhook).
  method text not null check (method in ('cash', 'tmoney', 'moov')),
  payer_phone text,
  period_months int not null check (period_months > 0),
  status text not null check (status in ('pending', 'succeeded', 'failed')),
  provider text not null default 'cash',
  provider_ref text,
  failure_reason text,
  covers_until timestamptz,
  recorded_by text references public.profiles (id),
  note text,
  created_at timestamptz not null default now(),
  completed_at timestamptz
);
create index payments_user_idx on public.payments (user_id, created_at desc);
create unique index payments_provider_ref_key on public.payments (provider, provider_ref) where provider_ref is not null;

alter table public.payments enable row level security;
create policy "paiements : lecture par soi-même, trésorerie et bureau" on public.payments for select to authenticated
  using (user_id = app.uid() or app.is_staff());
revoke insert, update, delete on public.payments from anon, authenticated;

-- ============================================================ fonctions métier

-- Parcours §2 et §2 bis : un inscrit demande l'adhésion (une seule demande en
-- attente à la fois ; après un refus, il peut redemander).
create function public.request_membership(claims_existing_member boolean default false, accept_rules boolean default false)
returns public.membership_status
language plpgsql security definer set search_path = ''
as $$
declare
  me public.profiles;
begin
  if app.uid() is null then raise exception 'Connecte-toi d''abord.' using errcode = '28000'; end if;
  if not accept_rules then
    raise exception 'Accepte le règlement du fan club pour envoyer ta demande.' using errcode = 'P0001', hint = 'failed-precondition';
  end if;
  select * into me from public.profiles where id = app.uid() for update;
  if not found then
    raise exception 'Complète ton profil avant de demander l''adhésion.' using errcode = 'P0001', hint = 'failed-precondition';
  end if;
  if me.membership_status = 'pending' then
    raise exception 'Ta demande est déjà en attente de validation.' using errcode = 'P0001', hint = 'already-exists';
  end if;
  if me.membership_status = 'member' then
    raise exception 'Tu es déjà membre.' using errcode = 'P0001', hint = 'already-exists';
  end if;
  update public.profiles
     set membership_status = 'pending', requested_at = now(), rules_accepted_at = now(),
         claims_existing_member = coalesce(request_membership.claims_existing_member, false), refusal_reason = null
   where id = me.id;
  perform app.audit('membership.request', me.id, 'profiles/' || me.id,
    jsonb_build_object('membership_status', me.membership_status), jsonb_build_object('membership_status', 'pending'));
  return 'pending';
end $$;

-- Parcours §3 : bureau, président ou super admin valide (numéro de membre)
-- ou refuse avec un motif obligatoire. Renvoie le numéro de membre ou null.
create function public.review_membership(target text, decision text, reason text default null)
returns text
language plpgsql security definer set search_path = ''
as $$
declare
  person public.profiles;
  prefix text;
  yr int := extract(year from now() at time zone 'UTC')::int; -- heure de Lomé = GMT
  seq int;
  member_no text;
begin
  if not app.has_role('board', 'president', 'superadmin') then
    raise exception 'Réservé au bureau.' using errcode = '42501';
  end if;
  if decision not in ('approve', 'refuse') then
    raise exception 'Décision attendue : approve ou refuse.' using errcode = '22023';
  end if;
  if decision = 'refuse' and coalesce(btrim(reason), '') = '' then
    raise exception 'Le motif du refus est obligatoire.' using errcode = '22023';
  end if;
  select * into person from public.profiles where id = target for update;
  if not found then raise exception 'Personne introuvable.' using errcode = 'P0002'; end if;
  if person.membership_status <> 'pending' then
    raise exception 'Cette demande a déjà été traitée.' using errcode = 'P0001', hint = 'failed-precondition';
  end if;

  if decision = 'refuse' then
    update public.profiles set membership_status = 'refused', refusal_reason = btrim(reason) where id = person.id;
    perform app.audit('membership.refuse', person.id, 'profiles/' || person.id,
      jsonb_build_object('membership_status', 'pending'),
      jsonb_build_object('membership_status', 'refused', 'refusal_reason', btrim(reason)));
    return null;
  end if;

  -- Une personne qui redevient membre garde son ancien numéro (jamais réattribué).
  member_no := person.member_number;
  if member_no is null then
    select member_number_prefix into prefix from public.settings where id = 1;
    insert into app.member_counters as c (year, next) values (yr, 2)
      on conflict (year) do update set next = c.next + 1
      returning next - 1 into seq;
    member_no := format('%s-%s-%s', coalesce(prefix, 'MUSC'), yr, lpad(seq::text, 4, '0'));
  end if;
  update public.profiles
     set membership_status = 'member', member_number = member_no,
         member_since = coalesce(member_since, now()), refusal_reason = null
   where id = person.id;
  perform app.audit('membership.approve', person.id, 'profiles/' || person.id,
    jsonb_build_object('membership_status', 'pending'),
    jsonb_build_object('membership_status', 'member', 'member_number', member_no));
  return member_no;
end $$;

-- Parcours §3.7 : retrait de la qualité de membre (départ, exclusion). La
-- personne redevient inscrite et perd son rôle.
create function public.revoke_membership(target text, reason text)
returns void
language plpgsql security definer set search_path = ''
as $$
declare
  person public.profiles;
begin
  if not app.has_role('board', 'president', 'superadmin') then
    raise exception 'Réservé au bureau.' using errcode = '42501';
  end if;
  if coalesce(btrim(reason), '') = '' then raise exception 'Le motif est obligatoire.' using errcode = '22023'; end if;
  select * into person from public.profiles where id = target for update;
  if not found then raise exception 'Personne introuvable.' using errcode = 'P0002'; end if;
  if person.membership_status <> 'member' then
    raise exception 'Cette personne n''est pas membre.' using errcode = 'P0001', hint = 'failed-precondition';
  end if;
  if person.role in ('superadmin', 'president') then
    raise exception 'Retire d''abord le rôle de cette personne.' using errcode = '42501';
  end if;
  update public.profiles set membership_status = 'none', role = null where id = person.id;
  perform app.audit('membership.revoke', person.id, 'profiles/' || person.id,
    jsonb_build_object('membership_status', 'member', 'role', person.role),
    jsonb_build_object('membership_status', 'none', 'role', null, 'reason', btrim(reason)));
end $$;

-- Rôles (décision du 10 déc.) : le président et le super admin donnent ou
-- retirent les rôles, à des membres seulement. Seul le super admin nomme un
-- président ; personne ne change son propre rôle ni celui d'un super admin
-- (celui-ci se pose à la main dans la base).
create function public.set_user_role(target text, new_role public.user_role)
returns void
language plpgsql security definer set search_path = ''
as $$
declare
  person public.profiles;
begin
  if not app.has_role('president', 'superadmin') then
    raise exception 'Réservé au président et au super administrateur.' using errcode = '42501';
  end if;
  if target = app.uid() then
    raise exception 'Tu ne peux pas changer ton propre rôle.' using errcode = 'P0001', hint = 'failed-precondition';
  end if;
  if new_role = 'superadmin' then
    raise exception 'Le rôle de super administrateur ne se donne pas ici.' using errcode = '42501';
  end if;
  if new_role = 'president' and not app.has_role('superadmin') then
    raise exception 'Seul le super administrateur nomme le président.' using errcode = '42501';
  end if;
  select * into person from public.profiles where id = target for update;
  if not found then raise exception 'Personne introuvable.' using errcode = 'P0002'; end if;
  if person.membership_status <> 'member' then
    raise exception 'Un rôle ne peut être donné qu''à un membre.' using errcode = 'P0001', hint = 'failed-precondition';
  end if;
  if person.role = 'superadmin' or (person.role = 'president' and not app.has_role('superadmin')) then
    raise exception 'Tu ne peux pas changer le rôle de cette personne.' using errcode = '42501';
  end if;
  update public.profiles set role = new_role where id = person.id;
  perform app.audit('role.set', person.id, 'profiles/' || person.id,
    jsonb_build_object('role', person.role), jsonb_build_object('role', new_role));
end $$;

-- V1 (décision du 9 déc.) : le trésorier enregistre une cotisation payée en
-- espèces. Montant lu dans les paramètres (jamais fixé par l'app) ; l'échéance
-- est prolongée à partir de l'échéance actuelle si elle court encore, sinon
-- à partir d'aujourd'hui. Renvoie la nouvelle échéance.
create function public.record_cash_payment(target text, periods int default 1, note text default null)
returns timestamptz
language plpgsql security definer set search_path = ''
as $$
declare
  person public.profiles;
  s public.settings;
  months int;
  new_until timestamptz;
begin
  if not app.has_role('treasurer', 'superadmin') then
    raise exception 'Réservé au trésorier.' using errcode = '42501';
  end if;
  if periods is null or periods < 1 or periods > 24 then
    raise exception 'Nombre de périodes invalide (1 à 24).' using errcode = '22023';
  end if;
  select * into s from public.settings where id = 1;
  if s.dues_amount_xof is null or s.dues_period_months is null then
    raise exception 'Le montant de la cotisation n''est pas encore fixé par le bureau.' using errcode = 'P0001', hint = 'failed-precondition';
  end if;
  select * into person from public.profiles where id = target for update;
  if not found then raise exception 'Personne introuvable.' using errcode = 'P0002'; end if;
  if person.membership_status <> 'member' then
    raise exception 'Cette personne n''est pas membre.' using errcode = 'P0001', hint = 'failed-precondition';
  end if;

  months := s.dues_period_months * periods;
  -- « + interval » reste au dernier jour du mois (31 janv. + 1 mois = 28/29 févr.).
  new_until := greatest(coalesce(person.paid_until, now()), now()) + make_interval(months => months);

  insert into public.payments (user_id, amount_xof, method, period_months, status, provider,
                               covers_until, recorded_by, note, completed_at)
  values (person.id, s.dues_amount_xof * periods, 'cash', months, 'succeeded', 'cash',
          new_until, app.uid(), nullif(btrim(note), ''), now());
  update public.profiles set paid_until = new_until where id = person.id;
  perform app.audit('payment.cash', person.id, 'profiles/' || person.id,
    jsonb_build_object('paid_until', person.paid_until),
    jsonb_build_object('paid_until', new_until, 'amount_xof', s.dues_amount_xof * periods));
  return new_until;
end $$;

-- Les fonctions métier ne sont appelables que par une personne connectée.
revoke execute on function public.request_membership, public.review_membership, public.revoke_membership,
  public.set_user_role, public.record_cash_payment, public.birthdays_of_month from public, anon;
grant execute on function public.request_membership, public.review_membership, public.revoke_membership,
  public.set_user_role, public.record_cash_payment, public.birthdays_of_month to authenticated;
revoke execute on function app.audit from public, anon, authenticated;

-- ============================================================ accès aux tables

-- Les projets Supabase récents ne donnent aucun accès par défaut : on liste
-- ici ce que chaque type de connexion peut tenter ; les règles (RLS) plus
-- haut filtrent ensuite ligne par ligne.
grant select on public.profiles, public.payments, public.audit_log to authenticated;
grant select on public.settings, public.posts, public.matches, public.events to anon, authenticated;
grant update on public.settings to authenticated;
grant insert, update, delete on public.posts, public.events to authenticated;
grant select, insert, delete on public.event_attendees to authenticated;
grant execute on function app.uid, app.my_role, app.is_member, app.has_role, app.is_staff, app.can_read
  to anon, authenticated;

-- ============================================================ photos

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('avatars', 'avatars', true, 2 * 1024 * 1024, array['image/jpeg', 'image/png', 'image/webp']),
       ('posts', 'posts', true, 5 * 1024 * 1024, array['image/jpeg', 'image/png', 'image/webp']);

-- Photo de profil : chacun dépose dans son dossier « avatars/<id>/… ».
create policy "photos de profil : soi-même" on storage.objects for all to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = app.uid())
  with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = app.uid());
-- Images des actualités : le bureau.
create policy "images des actualités : bureau" on storage.objects for all to authenticated
  using (bucket_id = 'posts' and app.has_role('board', 'president', 'superadmin'))
  with check (bucket_id = 'posts' and app.has_role('board', 'president', 'superadmin'));
