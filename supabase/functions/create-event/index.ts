// Crée un événement du fan club (cahier M2-08, parcours §11.4).
// Réservé au bureau, président et super administrateur.
// Valide les champs, insère dans public.events et retourne l'id créé.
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

  const validTypes = ['screening', 'outing', 'meeting', 'general_assembly', 'social'];
  const validAudiences = ['public', 'members'];
  const title = typeof payload.title === 'string' ? payload.title.trim() : '';
  const requestedType = payload.type ?? 'general_assembly';
  const type = requestedType === 'generalAssembly' ? 'general_assembly' : requestedType;
  const audience = payload.audience ?? 'members';
  const startsAt = payload.starts_at;
  const endsAt = payload.ends_at;
  const location = typeof payload.location === 'string' ? payload.location.trim() : '';
  const capacity = typeof payload.capacity === 'number' ? payload.capacity : 0;
  const priceXof = typeof payload.price_xof === 'number' ? payload.price_xof : 0;
  const description = typeof payload.description === 'string' ? payload.description.trim() : '';

  if (title.length < 1 || title.length > 200) {
    return reply(400, { code: 'invalid-argument', message: 'Le titre est obligatoire (1 à 200 caractères).' });
  }
  if (!validTypes.includes(type)) {
    return reply(400, { code: 'invalid-argument', message: 'Type d’événement invalide.' });
  }
  if (!validAudiences.includes(audience)) {
    return reply(400, { code: 'invalid-argument', message: 'Public invalide.' });
  }
  if (!isFutureDate(startsAt)) {
    return reply(400, { code: 'invalid-argument', message: 'La date de début doit être dans le futur.' });
  }
  if (endsAt && !isFutureDate(endsAt)) {
    return reply(400, { code: 'invalid-argument', message: 'La date de fin doit être dans le futur.' });
  }
  if (endsAt && new Date(endsAt) <= new Date(startsAt!)) {
    return reply(400, { code: 'invalid-argument', message: 'La date de fin doit être après la date de début.' });
  }
  if (!location) {
    return reply(400, { code: 'invalid-argument', message: 'Le lieu est obligatoire.' });
  }
  if (capacity < 0 || priceXof < 0) {
    return reply(400, { code: 'invalid-argument', message: 'Capacité et prix doivent être positifs.' });
  }

  const { data, error } = await supabase
    .from('events')
    .insert({
      title,
      type,
      audience,
      starts_at: startsAt,
      ends_at: endsAt ?? null,
      location,
      capacity,
      price_xof: priceXof,
      description,
    })
    .select('id')
    .maybeSingle();

  if (error) return reply(500, { code: 'internal', message: 'L’événement n’a pas pu être créé.' });
  return reply(200, { code: 'created', id: data!.id, message: 'Événement créé.' });
});
