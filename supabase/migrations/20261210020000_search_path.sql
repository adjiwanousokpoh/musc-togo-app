-- Sécurité (conseil de l'analyseur Supabase) : chemin de recherche fixe pour
-- les fonctions utilitaires, afin qu'aucun objet homonyme ne puisse s'y glisser.
alter function app.uid() set search_path = '';
alter function app.touch_updated_at() set search_path = '';
alter function app.has_role(public.user_role[]) set search_path = '';
alter function app.is_staff() set search_path = '';
alter function app.can_read(public.audience) set search_path = '';
