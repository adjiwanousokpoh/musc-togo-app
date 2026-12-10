// Annule/supprime un événement du fan club (cahier M2-08, parcours §11.4).
// Réservé au bureau, président et super administrateur.
// Supprime l'événement et ses inscriptions (cascade).
import { createClient } from 'npm:@supabase/supabase-js@2';

const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

function reply(status: number, body: unknown): Response {
  return new Response(JSON.stringify(body), { status, headers: { ...cors, 'Content-Type': 'application/json' } });
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return reply(200, {});
  if (req.method !== 'POST') return reply(405, { code: 'invalid-argument', message: 'Méthode non autorisée.' });

  const apiKey = Deno.env.get('SUPABASE_ANON_KEY') ?? req.headers.get('apikey') ?? '';
  const supabase = createClient(Deno.env.get('SUPABASE_URL')!, apiKey, {
    global: { headers: { Authorization: req.headers.get('Authorization') ?? '' } },
  });
  const { data: auth } = await supabase.auth.getUser();
  if (!auth.user) return reply(401, { code: 'unauthenticated', message: 'Connecte-toi d’abord.' });

  const { data: me, error: meError } = await supabase
    .from('profiles')
    .select('id, role, membership_status')
    .eq('id', auth.user.id)
    .maybeSingle();
  if (meError) return reply(500, { code: 'internal', message: 'Erreur du serveur, réessaie plus tard.' });
  if (!me || me.membership_status !== 'member') {
    return reply(403, { code: 'permission-denied', message: 'Réservé aux membres du club.' });
  }
  if (!['board', 'president', 'superadmin'].includes(me.role ?? '')) {
    return reply(403, { code: 'permission-denied', message: 'Cet espace est réservé au bureau.' });
  }

  let payload: { event_id?: string };
  try {
    payload = await req.json();
  } catch {
    return reply(400, { code: 'invalid-argument', message: 'Corps de la requête invalide.' });
  }

  const eventId = typeof payload.event_id === 'string' ? payload.event_id.trim() : '';
  if (!eventId) {
    return reply(400, { code: 'invalid-argument', message: 'Identifiant de l’événement manquant.' });
  }

  const { data: existing } = await supabase.from('events').select('id, title').eq('id', eventId).maybeSingle();
  if (!existing) {
    return reply(404, { code: 'not-found', message: 'Cet événement n’existe pas.' });
  }

  const { error } = await supabase.from('events').delete().eq('id', eventId);
  if (error) return reply(500, { code: 'internal', message: 'L’événement n’a pas pu être annulé.' });

  return reply(200, { code: 'deleted', id: eventId, title: existing.title, message: 'Événement annulé.' });
});
