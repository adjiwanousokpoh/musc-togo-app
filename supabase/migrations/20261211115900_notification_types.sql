-- MUSC TOGO — nouveaux types de notification (11 déc.).
-- À part : une valeur d'enum ajoutée ne peut pas servir dans la même transaction.
--   cotisation : échéance proche ou dépassée (parcours §9.1) ;
--   compte     : adhésion acceptée / refusée, changement de rôle, nouvelle demande.

alter type public.notification_type add value if not exists 'cotisation';
alter type public.notification_type add value if not exists 'compte';
