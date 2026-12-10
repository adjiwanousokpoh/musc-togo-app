-- État de synchronisation interne à l’Edge Function ; aucune clé provider ici.
create table if not exists public.match_sync_state (
  id boolean primary key default true check (id),
  last_attempt_at timestamptz not null default '2000-01-01T00:00:00Z',
  last_synced_at timestamptz
);

insert into public.match_sync_state (id) values (true)
on conflict (id) do nothing;

alter table public.match_sync_state enable row level security;
revoke all on public.match_sync_state from anon, authenticated;
grant all on public.match_sync_state to service_role;
