-- MUSC TOGO — numéro de reçu sur les paiements (cahier M2-08, parcours §11.5).
--
-- Le trésorier édite un reçu (n° de reçu) pour chaque cotisation enregistrée
-- en espèces. Le n° de reçu est affiché sur le reçu envoyé au membre.

alter table public.payments add column receipt_number text;

create unique index payments_receipt_number_key on public.payments (receipt_number) where receipt_number is not null;

-- Commentaire pour la documentation interne.
comment on column public.payments.receipt_number is 'Numéro de reçu édité par le trésorier, unique quand présent.';
