// Gère les inscriptions aux événements (cahier M2-08, parcours §8).
// - register : s'inscrire (liste d'attente si complet).
// - unregister : se désinscrire (promotion liste d'attente si applicable).
// - mark_present / mark_absent : pointage présence par le bureau.
// - list : inscriptions d'un événement (bureau seulement).
import { createClient } from 'npm:@supabase/supabase-js@2';

const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

function reply(status: number, body: unknown): Response {
  return new Response(JSON.stringify(body), { status, headers: { ...cors, 'Content-Type': 'application/json' } });
}

function isBoard(role: string | null): boolean {
  return ['board', 'president', 'superadmin'].includes(role ?? '');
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

  let payload: {
    action?: string;
    event_id?: string;
    user_id?: string;
  };
  try {
    payload = await req.json();
  } catch {
    return reply(400, { code: 'invalid-argument', message: 'Corps de la requête invalide.' });
  }

  const action = typeof payload.action === 'string' ? payload.action : '';
  const eventId = typeof payload.event_id === 'string' ? payload.event_id.trim() : '';
  const userId = typeof payload.user_id === 'string' ? payload.user_id.trim() : null;

  if (!eventId) {
    return reply(400, { code: 'invalid-argument', message: 'Identifiant de l’événement manquant.' });
  }

  // ---------- list : inscriptions d'un événement (bureau seulement) ----------
  if (action === 'list') {
    if (!isBoard(me.role)) {
      return reply(403, { code: 'permission-denied', message: 'Cet espace est réservé au bureau.' });
    }
    const { data, error } = await supabase
      .from('event_attendees')
      .select('user_id, status, created_at, profiles(first_name, last_name, member_number)')
      .eq('event_id', eventId)
      .order('status', { ascending: true })
      .order('created_at', { ascending: true });
    if (error) return reply(500, { code: 'internal', message: 'Impossible de charger les inscriptions.' });
    return reply(200, { code: 'ok', attendees: data ?? [] });
  }

  // ---------- register : s'inscrire à un événement ----------
  if (action === 'register') {
    const { data: event, error: eventError } = await supabase
      .from('events')
      .select('id, capacity, price_xof, starts_at, audience')
      .eq('id', eventId)
      .maybeSingle();
    if (eventError || !event) {
      return reply(404, { code: 'not-found', message: 'Cet événement n’existe pas.' });
    }
    if (new Date(event.starts_at as string) <= new Date()) {
      return reply(400, { code: 'failed-precondition', message: 'Cet événement est déjà passé.' });
    }

    const { data: existing } = await supabase
      .from('event_attendees')
      .select('status')
      .eq('event_id', eventId)
      .eq('user_id', me.id)
      .maybeSingle();
    if (existing) {
      return reply(400, { code: 'already-exists', message: 'Tu es déjà inscrit à cet événement.' });
    }

    const { count: registeredCount } = await supabase
      .from('event_attendees')
      .select('*', { head: true, count: 'exact' })
      .eq('event_id', eventId)
      .in('status', ['registered', 'present']);

    const capacity = (event.capacity as number) ?? 0;
    const isFull = capacity > 0 && registeredCount! >= capacity;

    const status = isFull ? 'waiting' : 'registered';
    const { error: insertError } = await supabase
      .from('event_attendees')
      .insert({ event_id: eventId, user_id: me.id, status });
    if (insertError) return reply(500, { code: 'internal', message: 'L’inscription n’a pas pu être enregistrée.' });

    return reply(200, {
      code: status === 'registered' ? 'registered' : 'waiting',
      status,
      message: isFull ? 'Complet : tu es sur la liste d’attente.' : 'Inscription confirmée.',
    });
  }

  // ---------- unregister : se désinscrire ----------
  if (action === 'unregister') {
    const { error } = await supabase
      .from('event_attendees')
      .delete()
      .eq('event_id', eventId)
      .eq('user_id', me.id);
    if (error) return reply(500, { code: 'internal', message: 'La désinscription n’a pas pu être enregistrée.' });

    // Promotion du premier en liste d'attente.
    const { data: waiting } = await supabase
      .from('event_attendees')
      .select('user_id')
      .eq('event_id', eventId)
      .eq('status', 'waiting')
      .order('created_at', { ascending: true })
      .limit(1)
      .maybeSingle();
    if (waiting) {
      await supabase
        .from('event_attendees')
        .update({ status: 'registered' })
        .eq('event_id', eventId)
        .eq('user_id', waiting.user_id);
    }

    return reply(200, { code: 'ok', message: 'Désinscription enregistrée.' });
  }

  // ---------- mark_present / mark_absent : pointage (bureau seulement) ----------
  if (action === 'mark_present' || action === 'mark_absent') {
    if (!isBoard(me.role)) {
      return reply(403, { code: 'permission-denied', message: 'Cet espace est réservé au bureau.' });
    }
    const targetUserId = userId ?? me.id;
    const status = action === 'mark_present' ? 'present' : 'absent';
    const { data: existing } = await supabase
      .from('event_attendees')
      .select('status')
      .eq('event_id', eventId)
      .eq('user_id', targetUserId)
      .maybeSingle();
    if (!existing) {
      return reply(404, { code: 'not-found', message: 'Cette personne n’est pas inscrite à cet événement.' });
    }
    const { error } = await supabase
      .from('event_attendees')
      .update({ status })
      .eq('event_id', eventId)
      .eq('user_id', targetUserId);
    if (error) return reply(500, { code: 'internal', message: 'Le pointage n’a pas pu être enregistré.' });
    return reply(200, { code: 'ok', status, message: status === 'present' ? 'Présent enregistré.' : 'Absent enregistré.' });
  }

  return reply(400, { code: 'invalid-argument', message: 'Action inconnue.' });
});
