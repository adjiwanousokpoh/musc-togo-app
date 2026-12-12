-- Fausses annonces de démonstration (11 déc.). Aucune notification envoyée (notifier = false).
-- Pour les retirer : delete from public.annonces where body like '%[démo]%';
do $$
declare
  auteur text;
  ev1 uuid; ev2 uuid; ev3 uuid;
begin
  select id into auteur from public.profiles
  where role in ('superadmin', 'president', 'board') order by role desc limit 1;
  if auteur is null then raise exception 'Aucun membre du bureau pour signer les annonces'; end if;

  select id into ev1 from public.events where starts_at > now() and cancelled_at is null order by starts_at limit 1;
  select id into ev2 from public.events where starts_at > now() and cancelled_at is null order by starts_at offset 1 limit 1;
  select id into ev3 from public.events where starts_at > now() and cancelled_at is null order by starts_at offset 2 limit 1;

  insert into public.annonces (title, body, image_url, pinned, author_id, published_at, audience, type, event_id, notifier, edited_at) values
  ('Bienvenue sur l''application MUSC TOGO !',
   'Chers membres, voici enfin notre application. Vous y retrouverez les annonces du bureau, les matchs, les événements du club et votre carte de membre. Partagez vos remarques au bureau pour nous aider à l''améliorer. [démo]',
   'https://picsum.photos/seed/musc-bienvenue/1200/700', true, auteur, now() - interval '6 days', 'members', 'message', null, false, null),
  ('Cotisation de décembre : dernier rappel',
   'La cotisation de décembre est à régler avant le 20. Vous pouvez la remettre en espèces au trésorier lors des projections ou de la réunion mensuelle. Un reçu vous est remis à chaque paiement. [démo]',
   null, true, auteur, now() - interval '2 days', 'members', 'message', null, false, null),
  ('Projection du prochain match au siège',
   'Le bureau organise la projection du prochain match de United sur grand écran. Venez avec votre maillot ! Boissons sur place. Dites-nous si vous venez avec le bouton « Je viens ». [démo]',
   'https://picsum.photos/seed/musc-projection/1200/700', false, auteur, now() - interval '5 hours', 'members',
   case when ev1 is null then 'message' else 'evenement' end::public.announcement_type, ev1, false, null),
  ('Réunion mensuelle : ordre du jour',
   'Au programme : bilan des activités du mois, préparation de la sortie de fin d''année, point sur les cotisations et questions diverses. Votre présence compte ! [démo]',
   null, false, auteur, now() - interval '1 day', 'members',
   case when ev2 is null then 'message' else 'evenement' end::public.announcement_type, ev2, false, now() - interval '20 hours'),
  ('Action sociale : appel aux volontaires',
   'Nous préparons une action sociale dans un orphelinat de Lomé. Nous cherchons des volontaires pour l''organisation et la distribution des dons. Inscrivez-vous sur l''événement. [démo]',
   'https://picsum.photos/seed/musc-social/1200/700', false, auteur, now() - interval '3 days', 'members',
   case when ev3 is null then 'message' else 'evenement' end::public.announcement_type, ev3, false, null),
  ('Nouveaux maillots du club disponibles',
   'Les maillots MUSC TOGO de la saison sont arrivés ! Tailles S à XXL. Réservez le vôtre auprès du bureau avant la fin du mois. [démo]',
   'https://picsum.photos/seed/musc-maillots/1200/700', false, auteur, now() - interval '9 days', 'members', 'message', null, false, null),
  ('Résultat : belle victoire et belle ambiance',
   'Merci à tous ceux qui étaient présents pour la projection de samedi. Plus de 40 membres réunis, une ambiance incroyable et une victoire au bout ! Rendez-vous au prochain match. [démo]',
   'https://picsum.photos/seed/musc-victoire/1200/700', false, auteur, now() - interval '12 days', 'members', 'message', null, false, null),
  ('Changement de lieu pour la réunion',
   'Attention : la prochaine réunion se tiendra exceptionnellement à la salle polyvalente, et non au siège habituel. L''heure ne change pas. [démo]',
   null, false, auteur, now() - interval '30 minutes', 'members', 'message', null, false, null),
  ('Mettez à jour votre profil',
   'Pensez à ajouter votre photo, votre ville et votre date d''anniversaire dans votre profil. Cela nous aide à mieux nous connaître et à fêter vos anniversaires ! [démo]',
   null, false, auteur, now() - interval '20 days', 'members', 'message', null, false, null),
  ('Le club recrute : rejoignez les supporters',
   'Vous connaissez un fan de Manchester United au Togo ? Invitez-le à télécharger l''application et à faire sa demande d''adhésion. Le bureau la validera rapidement. [démo]',
   'https://picsum.photos/seed/musc-recrute/1200/700', false, auteur, now() - interval '15 days', 'public', 'message', null, false, null);
end $$;

select type, count(*) as nombre, count(event_id) as liees, count(*) filter (where pinned) as epinglees
from public.annonces where body like '%[démo]%' group by type;
