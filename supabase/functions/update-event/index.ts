// Modifie un événement du fan club (cahier M2-08, parcours §11.4).
// Réservé au bureau, président et super administrateur.
import { createClient } from 'npm:@supabase/supabase-js@2';

const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

function reply(status: number, body: unknown): Response {
  return new Response(JSON.stringify(body), { status, headers: { ...cors, 'Content-Type': 'application/json' } });
}

function isFutureDate(value: string | undefined): boolean {
  if (!value) return false;
  const d = new Date(value);
  return !isNaN(d.getTime()) && d.getTime() > Date.now();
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

  let payload: {
    event_id?: string;
    title?: string;
    type?: string;
    audience?: string;
    starts_at?: string;
    ends_at?: string;
    location?: string;
    capacity?: number;
    price_xof?: number;
    description?: string;
  };
  try {
    payload = await req.json();
  } catch {
    return reply(400, { code: 'invalid-argument', message: 'Corps de la requête invalide.' });
  }

  const eventId = typeof payload.event_id === 'string' ? payload.event_id.trim() : '';
  if (!eventId) {
    return reply(400, { code: 'invalid-argument', message: 'Identifiant de l’événement manquant.' });
  }

  const validTypes = ['screening', 'outing', 'meeting', 'general_assembly', 'social'];
  const validAudiences = ['public', 'members'];
  const updates: Record<string, unknown> = {};

  if (payload.title !== undefined) {
    const title = payload.title.trim();
    if (title.length < 1 || title.length > 200) {
      return reply(400, { code: 'invalid-argument', message: 'Le titre est obligatoire (1 à 200 caractères).' });
    }
    updates.title = title;
  }
  if (payload.type !== undefined) {
    const type = payload.type === 'generalAssembly' ? 'general_assembly' : payload.type;
    if (!validTypes.includes(type)) {
      return reply(400, { code: 'invalid-argument', message: 'Type d’événement invalide.' });
    }
    updates.type = type;
  }
  if (payload.audience !== undefined) {
    if (!validAudiences.includes(payload.audience)) {
      return reply(400, { code: 'invalid-argument', message: 'Public invalide.' });
    }
    updates.audience = payload.audience;
  }
  if (payload.starts_at !== undefined) {
    if (!isFutureDate(payload.starts_at)) {
      return reply(400, { code: 'invalid-argument', message: 'La date de début doit être dans le futur.' });
    }
    updates.starts_at = payload.starts_at;
  }
  if (payload.ends_at !== undefined) {
    if (payload.ends_at === null) {
      updates.ends_at = null;
    } else if (!isFutureDate(payload.ends_at)) {
      return reply(400, { code: 'invalid-argument', message: 'La date de fin doit être dans le futur.' });
    } else {
      updates.ends_at = payload.ends_at;
    }
  }
  if (payload.location !== undefined) {
    const location = payload.location.trim();
    if (!location) {
      return reply(400, { code: 'invalid-argument', message: 'Le lieu est obligatoire.' });
    }
    updates.location = location;
  }
  if (payload.capacity !== undefined) {
    if (typeof payload.capacity !== 'number' || payload.capacity < 0) {
      return reply(400, { code: 'invalid-argument', message: 'La capacité doit être positive.' });
    }
    updates.capacity = payload.capacity;
  }
  if (payload.price_xof !== undefined) {
    if (typeof payload.price_xof !== 'number' || payload.price_xof < 0) {
      return reply(400, { code: 'invalid-argument', message: 'Le prix doit être positif.' });
    }
    updates.price_xof = payload.price_xof;
  }
  if (payload.description !== undefined) {
    updates.description = payload.description.trim();
  }

  if (Object.keys(updates).length === 0) {
    return reply(400, { code: 'invalid-argument', message: 'Aucun champ à modifier.' });
  }

  if (updates.starts_at && updates.ends_at && new Date(updates.ends_at as string) <= new Date(updates.starts_at as string)) {
    return reply(400, { code: 'invalid-argument', message: 'La date de fin doit être après la date de début.' });
  }

  const { error } = await supabase.from('events').update(updates).eq('id', eventId);
  if (error) return reply(500, { code: 'internal', message: 'L’événement n’a pas pu être modifié.' });

  return reply(200, { code: 'updated', message: 'Événement modifié.' });
});
