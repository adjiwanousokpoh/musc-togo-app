-- Tests des règles et fonctions métier. Se lancent dans une transaction
-- annulée (scripts/test-db.sh) : rien ne reste dans la base.
-- Chaque vérification lève une exception si elle échoue.

create function pg_temp.as_user(uid text, email text default null) returns void language sql as $$
  select set_config('role', 'authenticated', true),
         set_config('request.jwt.claims',
           json_build_object('sub', uid, 'role', 'authenticated', 'email', coalesce(email, uid || '@demo.musctogo.tg'))::text, true)
$$;
create function pg_temp.as_admin() returns void language sql as $$
  select set_config('role', 'postgres', true), set_config('request.jwt.claims', '', true)
$$;
create function pg_temp.as_visitor() returns void language sql as $$
  select set_config('role', 'anon', true), set_config('request.jwt.claims', '{"role":"anon"}', true)
$$;
create function pg_temp.check(ok boolean, label text) returns void language plpgsql as $$
begin
  if not coalesce(ok, false) then raise exception 'ÉCHEC : %', label; end if;
  raise notice 'ok : %', label;
end $$;
-- Vérifie qu'une requête est refusée.
create function pg_temp.denied(query text, label text) returns void language plpgsql as $$
begin
  begin
    execute query;
  exception when others then
    raise notice 'ok (refusé) : % — %', label, sqlerrm;
    return;
  end;
  raise exception 'ÉCHEC : % aurait dû être refusé', label;
end $$;

-- ---------------------------------------------------------------- données
select pg_temp.as_admin();
insert into public.profiles (id, email, first_name, last_name, city, membership_status, role, member_number)
values ('t-super', 't-super@demo.musctogo.tg', 'Super', 'Admin', 'Lomé', 'member', 'superadmin', 'MUSC-2026-9001'),
       ('t-pres', 't-pres@demo.musctogo.tg', 'Prés', 'Ident', 'Lomé', 'member', 'president', 'MUSC-2026-9002'),
       ('t-bureau', 't-bureau@demo.musctogo.tg', 'Bu', 'Reau', 'Lomé', 'member', 'board', 'MUSC-2026-9003'),
       ('t-treso', 't-treso@demo.musctogo.tg', 'Tré', 'Sorier', 'Kara', 'member', 'treasurer', 'MUSC-2026-9004'),
       ('t-membre', 't-membre@demo.musctogo.tg', 'Kossi', 'Agbéko', 'Lomé', 'member', null, 'MUSC-2026-9005');
update public.settings set dues_amount_xof = 12000, dues_period_months = 12 where id = 1;
insert into public.annonces (audience, title, author_id) values ('public', 'Annonce publique', 't-bureau'), ('members', 'Réservé aux membres', 't-bureau');

-- ---------------------------------------------------------------- inscription
select pg_temp.as_user('t-nouveau');
insert into public.profiles (id, email, first_name, last_name, city) values ('t-nouveau', 't-nouveau@demo.musctogo.tg', 'Edem', 'K', 'Lomé');
select pg_temp.check((select membership_status = 'none' from public.profiles where id = 't-nouveau'), 'un nouveau profil est « inscrit »');
select pg_temp.denied($$insert into public.profiles (id, email, first_name, last_name, city) values ('t-autre', 't-autre@x.tg', 'A', 'B', 'C')$$, 'créer le profil de quelqu''un d''autre');
select pg_temp.as_user('t-intrus', 't-intrus@demo.musctogo.tg');
select pg_temp.denied($$insert into public.profiles (id, email, first_name, last_name, city) values ('t-intrus', 'vol@x.tg', 'A', 'B', 'C')$$, 'utiliser l''e-mail d''un autre');
select pg_temp.denied($$insert into public.profiles (id, email, first_name, last_name, city, membership_status) values ('t-intrus', 't-intrus@demo.musctogo.tg', 'A', 'B', 'C', 'member')$$, 'se créer membre');

select pg_temp.as_user('t-nouveau');
update public.profiles set city = 'Kara' where id = 't-nouveau';
select pg_temp.check((select city = 'Kara' from public.profiles where id = 't-nouveau'), 'modifier sa ville');
select pg_temp.denied($$update public.profiles set membership_status = 'member' where id = 't-nouveau'$$, 'se déclarer membre');
select pg_temp.denied($$update public.profiles set role = 'superadmin' where id = 't-nouveau'$$, 'se donner un rôle');
select pg_temp.denied($$update public.profiles set paid_until = now() + interval '5 years' where id = 't-nouveau'$$, 'prolonger sa cotisation');
select pg_temp.check((select count(*) = 1 from public.profiles), 'un inscrit ne voit que son profil');
select pg_temp.check((select count(*) = 1 from public.annonces), 'un inscrit ne voit que les actualités publiques');

select pg_temp.as_visitor();
select pg_temp.check((select count(*) = 1 from public.annonces), 'un visiteur voit les actualités publiques');
select pg_temp.denied($$select * from public.profiles$$, 'un visiteur lit les profils');
select pg_temp.denied($$select public.request_membership(false, true)$$, 'un visiteur ne demande pas l''adhésion');

-- ---------------------------------------------------------------- adhésion
select pg_temp.as_user('t-nouveau');
select pg_temp.denied($$select public.request_membership(false, false)$$, 'demande sans accepter le règlement');
select public.request_membership(true, true);
select pg_temp.check((select membership_status = 'pending' and claims_existing_member from public.profiles where id = 't-nouveau'), 'demande envoyée');
select pg_temp.denied($$select public.request_membership(false, true)$$, 'deuxième demande');
select pg_temp.denied($$select public.review_membership('t-nouveau', 'approve')$$, 'valider sa propre demande');

select pg_temp.as_user('t-treso');
select pg_temp.denied($$select public.review_membership('t-nouveau', 'approve')$$, 'le trésorier ne valide pas');

select pg_temp.as_user('t-bureau');
select pg_temp.denied($$select public.review_membership('t-nouveau', 'refuse', '  ')$$, 'refus sans motif');
select pg_temp.check(public.review_membership('t-nouveau', 'approve') = format('MUSC-%s-0001', extract(year from now())::int), 'validation par le bureau : numéro MUSC-AAAA-0001');
select pg_temp.denied($$select public.review_membership('t-nouveau', 'approve')$$, 'valider deux fois');

select pg_temp.as_user('t-nouveau');
select pg_temp.check((select count(*) = 2 from public.annonces), 'un membre voit aussi les actualités réservées');

-- ---------------------------------------------------------------- rôles
select pg_temp.as_user('t-bureau');
select pg_temp.denied($$select public.set_user_role('t-nouveau', 'treasurer')$$, 'le bureau ne donne pas de rôle');
select pg_temp.as_user('t-pres');
select public.set_user_role('t-nouveau', 'board');
select pg_temp.check((select role = 'board' from public.profiles where id = 't-nouveau'), 'le président nomme au bureau');
select pg_temp.denied($$select public.set_user_role('t-membre', 'president')$$, 'le président ne nomme pas de président');
select pg_temp.denied($$select public.set_user_role('t-pres', null)$$, 'changer son propre rôle');
select pg_temp.denied($$select public.set_user_role('t-super', null)$$, 'toucher au super admin');
select pg_temp.as_user('t-super');
select public.set_user_role('t-nouveau', null);
select pg_temp.check((select role is null from public.profiles where id = 't-nouveau'), 'le super admin retire un rôle');

-- ---------------------------------------------------------------- cotisations en espèces
select pg_temp.as_user('t-membre');
select pg_temp.denied($$select public.record_cash_payment('t-membre')$$, 'un membre n''enregistre pas son paiement');
select pg_temp.denied($$insert into public.payments (user_id, amount_xof, method, period_months, status) values ('t-membre', 1, 'cash', 12, 'succeeded')$$, 'écrire un paiement directement');
select pg_temp.as_user('t-treso');
select public.record_cash_payment('t-membre', 1, 'Payé à la réunion');
select pg_temp.check((select paid_until::date = (now() + interval '12 months')::date from public.profiles where id = 't-membre'), 'cotisation prolongée de 12 mois');
select public.record_cash_payment('t-membre', 1);
select pg_temp.check((select paid_until::date = (now() + interval '24 months')::date from public.profiles where id = 't-membre'), 'deuxième paiement : prolongé depuis l''échéance');
select pg_temp.check((select count(*) = 2 and sum(amount_xof) = 24000 from public.payments where user_id = 't-membre'), 'montant lu dans les paramètres');
select pg_temp.as_user('t-membre');
select pg_temp.check((select count(*) = 2 from public.payments), 'le membre voit ses paiements');
select pg_temp.as_user('t-nouveau');
select pg_temp.check((select count(*) = 0 from public.payments), 'les paiements des autres sont invisibles');

-- ---------------------------------------------------------------- retrait
select pg_temp.as_user('t-bureau');
select pg_temp.denied($$select public.revoke_membership('t-pres', 'test')$$, 'retirer le président sans lui retirer son rôle');
select public.revoke_membership('t-nouveau', 'Départ');
select pg_temp.check((select membership_status = 'none' and member_number is not null from public.profiles where id = 't-nouveau'), 'retrait : redevient inscrit, garde son numéro');

-- ---------------------------------------------------------------- anniversaires
select pg_temp.as_admin();
update public.profiles set birth_date = make_date(1990, extract(month from now())::int, 1), birth_date_visible = true where id = 't-membre';
update public.profiles set birth_date = make_date(1991, extract(month from now())::int, 2), birth_date_visible = false where id = 't-treso';
select pg_temp.as_user('t-bureau');
select pg_temp.check((select count(*) = 1 from public.birthdays_of_month()), 'anniversaires : seulement les dates rendues visibles');
select pg_temp.as_user('t-nouveau');
select pg_temp.check((select count(*) = 0 from public.birthdays_of_month()), 'anniversaires : réservés aux membres');

-- ---------------------------------------------------------------- audit
select pg_temp.as_user('t-bureau');
select pg_temp.check((select count(*) = 0 from public.audit_log), 'le journal d''audit est réservé au super admin');
select pg_temp.as_user('t-super');
select pg_temp.check((select count(*) >= 7 from public.audit_log), 'les actions sont journalisées');

select pg_temp.as_admin();
select 'TOUS LES TESTS SONT PASSÉS' as resultat;

-- ---------------------------------------------------------------- alignement app (migration 3)
select pg_temp.as_admin();
insert into public.matches (id, competition, opponent, home, kickoff_at) values ('t-m1', 'Premier League', 'Liverpool', true, now() + interval '3 days');
select pg_temp.as_user('t-bureau');
insert into public.events (title, type, starts_at, match_id, audience) values ('Projection', 'screening', now() + interval '3 days', 't-m1', 'public');
select pg_temp.as_visitor();
select pg_temp.check((select count(*) = 1 from public.matches m join public.events e on e.match_id = m.id), 'projection liée à un match, visible de tous');
select pg_temp.as_admin();
select 'TOUS LES TESTS SONT PASSÉS (avec alignement)' as resultat;

-- ---------------------------------------------------------------- visibilité du sexe (migration 4)
select pg_temp.as_user('t-sexe');
insert into public.profiles (id, email, first_name, last_name, city, sex, sex_visible, birth_date, birth_date_visible)
values ('t-sexe', 't-sexe@demo.musctogo.tg', 'Afi', 'L', 'Lomé', 'female', true, '1995-04-12', true);
update public.profiles set sex_visible = false where id = 't-sexe';
select pg_temp.check((select not sex_visible from public.profiles where id = 't-sexe'), 'choix de visibilité du sexe modifiable');
select pg_temp.as_admin();
select 'TOUS LES TESTS SONT PASSÉS (avec visibilité du sexe)' as resultat;
