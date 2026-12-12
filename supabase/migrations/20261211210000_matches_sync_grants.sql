-- Matchs : le serveur (service_role) doit pouvoir écrire dans matches pour la
-- synchronisation football-data.org ; synchronisation automatique toutes les 6 h.
grant select, insert, update, delete on public.matches to service_role;
grant select, update on public.match_sync_state to service_role;

-- Le secret partagé est rangé dans Vault (créé hors git, nom 'match_sync_secret').
create or replace function app.sync_matches_now()
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  secret text;
begin
  select decrypted_secret into secret from vault.decrypted_secrets where name = 'match_sync_secret';
  if secret is null then return; end if;
  perform net.http_post(
    url := 'https://pavsxcycqctosbsujxxy.supabase.co/functions/v1/sync-matches',
    body := '{}'::jsonb,
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-sync-secret', secret)
  );
end;
$$;

revoke all on function app.sync_matches_now() from public, anon, authenticated;

select cron.schedule('musc-sync-matches', '7 */6 * * *', 'select app.sync_matches_now()');
