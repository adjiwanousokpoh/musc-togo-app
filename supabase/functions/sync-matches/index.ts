// Synchronise uniquement les rencontres de Manchester United (football-data.org team id 66).
// Configurer le secret serveur FOOTBALL_DATA_API_TOKEN avant le déploiement.
import { createClient } from 'npm:@supabase/supabase-js@2';

const TEAM_ID = 66;
const COOLDOWN_MS = 10 * 60 * 1000;
const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

function reply(status: number, body: unknown): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, 'Content-Type': 'application/json' },
  });
}

function toRow(match: Record<string, any>): Record<string, unknown> | null {
  const homeTeam = match.homeTeam;
  const awayTeam = match.awayTeam;
  if (homeTeam?.id !== TEAM_ID && awayTeam?.id !== TEAM_ID) return null;

  const status = String(match.status ?? '').toUpperCase();
  const normalizedStatus = status === 'FINISHED'
    ? 'finished'
    : ['IN_PLAY', 'PAUSED', 'LIVE'].includes(status)
      ? 'live'
      : ['POSTPONED', 'SUSPENDED', 'CANCELLED', 'AWARDED'].includes(status)
        ? 'postponed'
        : 'scheduled';

  // Schéma actuel (migration app_alignment) : vu du côté de Manchester United.
  const home = homeTeam?.id === TEAM_ID;
  const opponent = home ? awayTeam : homeTeam;
  const scoreOf = (v: unknown) => (Number.isInteger(v) ? v as number : null);
  const homeScore = scoreOf(match.score?.fullTime?.home);
  const awayScore = scoreOf(match.score?.fullTime?.away);
  return {
    id: String(match.id),
    competition: String(match.competition?.name ?? 'Compétition'),
    opponent: String(opponent?.shortName ?? opponent?.name ?? 'Équipe à confirmer'),
    home,
    opponent_crest: opponent?.crest ?? null,
    kickoff_at: match.utcDate,
    venue: match.venue ?? null,
    status: normalizedStatus,
    goals_for: home ? homeScore : awayScore,
    goals_against: home ? awayScore : homeScore,
    updated_at: new Date().toISOString(),
  };
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return reply(200, {});
  if (req.method !== 'POST') return reply(405, { message: 'Méthode non autorisée.' });

  // Appel planifié par le serveur (pg_cron) : secret partagé, pas de session membre.
  const syncSecret = Deno.env.get('MATCH_SYNC_SECRET');
  const fromCron = !!syncSecret && req.headers.get('x-sync-secret') === syncSecret;
  const authorization = req.headers.get('Authorization') ?? '';
  if (!fromCron && !authorization.startsWith('Bearer ')) return reply(401, { message: 'Connecte-toi pour actualiser les matchs.' });

  const supabaseUrl = Deno.env.get('SUPABASE_URL');
  const anonKey = Deno.env.get('SUPABASE_ANON_KEY') ?? req.headers.get('apikey');
  const serviceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
  const footballToken = Deno.env.get('FOOTBALL_DATA_API_TOKEN');
  if (!supabaseUrl || !anonKey || !serviceKey || !footballToken) {
    return reply(503, { message: 'La synchronisation des matchs n’est pas encore configurée.' });
  }

  const admin = createClient(supabaseUrl, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  if (!fromCron) {
    const caller = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authorization } },
      auth: { persistSession: false, autoRefreshToken: false },
    });
    const { data: auth, error: authError } = await caller.auth.getUser();
    if (authError || !auth.user) return reply(401, { message: 'Session invalide. Reconnecte-toi.' });

    const { data: profile, error: profileError } = await admin
      .from('profiles').select('membership_status').eq('id', auth.user.id).maybeSingle();
    if (profileError) return reply(500, { message: 'Impossible de vérifier ton adhésion.', debug: profileError.message });
    if (profile?.membership_status !== 'member') return reply(403, { message: 'Cette synchronisation est réservée aux membres.' });
  }

  // Mise à jour atomique du verrou : une seule invocation sollicite le fournisseur pendant 10 minutes.
  const now = new Date();
  const eligibleBefore = new Date(now.getTime() - COOLDOWN_MS).toISOString();
  const { data: claimed, error: claimError } = await admin
    .from('match_sync_state')
    .update({ last_attempt_at: now.toISOString() })
    .eq('id', true)
    .lt('last_attempt_at', eligibleBefore)
    .select('id')
    .maybeSingle();
  if (claimError) return reply(500, { message: 'Impossible de préparer la synchronisation.' });
  if (!claimed) return reply(200, { synced: false, reason: 'cooldown' });

  let providerResponse: Response;
  try {
    providerResponse = await fetch(`https://api.football-data.org/v4/teams/${TEAM_ID}/matches?limit=500`, {
      headers: { 'X-Auth-Token': footballToken },
    });
  } catch {
    return reply(502, { message: 'football-data.org est momentanément injoignable.' });
  }
  if (!providerResponse.ok) {
    // Ne renvoie jamais le corps du fournisseur : il peut contenir des détails de quota ou de compte.
    return reply(providerResponse.status === 429 ? 429 : 502, {
      message: providerResponse.status === 403
        ? 'Le jeton football-data.org ne permet pas d’accéder à ces rencontres.'
        : 'football-data.org n’a pas pu fournir les matchs.' ,
    });
  }

  let payload: { matches?: Array<Record<string, any>> };
  try {
    payload = await providerResponse.json();
  } catch {
    return reply(502, { message: 'Réponse invalide de football-data.org.' });
  }
  const rows = (payload.matches ?? []).map(toRow).filter((row): row is Record<string, unknown> => row !== null);
  if (rows.length > 0) {
    const { error: upsertError } = await admin.from('matches').upsert(rows, { onConflict: 'id' });
    if (upsertError) return reply(500, { message: 'Les matchs reçus n’ont pas pu être enregistrés.', ...(fromCron ? { debug: upsertError.message } : {}) });
  }
  await admin.from('match_sync_state').update({ last_synced_at: now.toISOString() }).eq('id', true);
  return reply(200, { synced: true, count: rows.length, lastSyncedAt: now.toISOString() });
});
