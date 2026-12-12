// Envoie une notification MUSC TOGO sur les téléphones de son destinataire
// (Firebase Cloud Messaging, API HTTP v1, offre gratuite).
//
// Appelée par le déclencheur `notifications_push` (pg_net) avec { id } :
// la fonction relit la notification en base avec la clé serveur, ne l'envoie
// qu'une fois (pushed_at) et retire les jetons devenus invalides.
//
// Déploiement : supabase functions deploy send-push --no-verify-jwt
// Secret requis : FIREBASE_SERVICE_ACCOUNT (JSON du compte de service Firebase,
// jamais dans le code). Sans ce secret, la fonction ne fait rien : les
// notifications restent visibles dans l'app.
import { createClient } from 'npm:@supabase/supabase-js@2';

type ServiceAccount = { project_id: string; client_email: string; private_key: string };

// Canaux Android (mêmes identifiants que l'app, PushService) : le membre règle
// chacun dans les réglages du téléphone.
const CHANNEL: Record<string, string> = {
  annonce: 'musc_annonces',
  anniversaire: 'musc_annonces',
  evenement: 'musc_evenements',
  match: 'musc_evenements',
  cotisation: 'musc_cotisations',
  recu: 'musc_cotisations',
  collecte: 'musc_cotisations',
  compte: 'musc_adhesion',
};

const EMOJI: Record<string, string> = {
  annonce: '📣', anniversaire: '🎂', match: '⚽', recu: '✅',
  evenement: '📅', collecte: '💛', cotisation: '💳', compte: '👤',
};

/** Photo de l'annonce ou de l'événement lié, si elle existe. */
// deno-lint-ignore no-explicit-any
async function imageFor(supabase: any, link: string | null): Promise<string | null> {
  const match = link?.match(/^\/(annonces|evenements)\/([0-9a-f-]{36})$/);
  if (!match) return null;
  const table = match[1] === 'annonces' ? 'annonces' : 'events';
  const { data } = await supabase.from(table).select('image_url').eq('id', match[2]).maybeSingle();
  const url = data?.image_url as string | undefined;
  return url && url.startsWith('https://') ? url : null;
}

function reply(status: number, body: unknown): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

function base64url(input: ArrayBuffer | string): string {
  const bytes = typeof input === 'string' ? new TextEncoder().encode(input) : new Uint8Array(input);
  let binary = '';
  for (const b of bytes) binary += String.fromCharCode(b);
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

let cachedToken: { value: string; expiresAt: number } | null = null;

async function googleAccessToken(account: ServiceAccount): Promise<string> {
  if (cachedToken && cachedToken.expiresAt > Date.now() + 60_000) return cachedToken.value;

  const now = Math.floor(Date.now() / 1000);
  const header = base64url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const claims = base64url(JSON.stringify({
    iss: account.client_email,
    scope: 'https://www.googleapis.com/auth/firebase.messaging',
    aud: 'https://oauth2.googleapis.com/token',
    iat: now,
    exp: now + 3600,
  }));
  const pem = account.private_key.replace(/-----[^-]+-----/g, '').replace(/\s+/g, '');
  const der = Uint8Array.from(atob(pem), (c) => c.charCodeAt(0));
  const key = await crypto.subtle.importKey(
    'pkcs8',
    der,
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const signature = await crypto.subtle.sign('RSASSA-PKCS1-v1_5', key, new TextEncoder().encode(`${header}.${claims}`));
  const assertion = `${header}.${claims}.${base64url(signature)}`;

  const response = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion,
    }),
  });
  if (!response.ok) throw new Error(`Jeton Google refusé (${response.status})`);
  const json = await response.json();
  cachedToken = { value: json.access_token, expiresAt: Date.now() + (json.expires_in ?? 3600) * 1000 };
  return cachedToken.value;
}

Deno.serve(async (request) => {
  if (request.method !== 'POST') return reply(405, { error: 'POST attendu' });

  let id: unknown;
  try {
    const payload = await request.json();
    id = payload?.id ?? payload?.record?.id;
  } catch {
    return reply(400, { error: 'Corps JSON attendu' });
  }
  if (typeof id !== 'string' || !/^[0-9a-f-]{36}$/i.test(id)) return reply(400, { error: 'Identifiant invalide' });

  const rawAccount = Deno.env.get('FIREBASE_SERVICE_ACCOUNT');
  if (!rawAccount) return reply(200, { skipped: 'FIREBASE_SERVICE_ACCOUNT absent' });

  const supabase = createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
    { auth: { persistSession: false } },
  );

  // Réserve la notification : une seule exécution l'envoie.
  const { data: claimed, error: claimError } = await supabase
    .from('notifications')
    .update({ pushed_at: new Date().toISOString() })
    .eq('id', id)
    .is('pushed_at', null)
    .select('id, user_id, type, title, body, link')
    .maybeSingle();
  if (claimError) return reply(500, { error: claimError.message });
  if (!claimed) return reply(200, { skipped: 'déjà envoyée ou introuvable' });

  const { data: tokens, error: tokenError } = await supabase
    .from('device_tokens')
    .select('token')
    .eq('user_id', claimed.user_id);
  if (tokenError) return reply(500, { error: tokenError.message });
  if (!tokens?.length) return reply(200, { sent: 0 });

  // Présentation (consignes du 12 déc.) : emoji + titre court, texte ≤ 130
  // caractères, photo pour les annonces et événements, un canal par type.
  const kind = String(claimed.type);
  const title = `${EMOJI[kind] ?? '🔔'} ${claimed.title}`.slice(0, 80);
  const body = claimed.body.length > 130 ? `${claimed.body.slice(0, 129)}…` : claimed.body;
  const image = await imageFor(supabase, claimed.link);

  const account = JSON.parse(rawAccount) as ServiceAccount;
  const accessToken = await googleAccessToken(account);
  const url = `https://fcm.googleapis.com/v1/projects/${account.project_id}/messages:send`;

  let sent = 0;
  const invalid: string[] = [];
  for (const { token } of tokens) {
    const response = await fetch(url, {
      method: 'POST',
      headers: { Authorization: `Bearer ${accessToken}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({
        message: {
          token,
          notification: { title, body, ...(image ? { image } : {}) },
          data: { id: claimed.id, type: kind, link: claimed.link ?? '' },
          android: {
            priority: 'HIGH',
            notification: { channel_id: CHANNEL[kind] ?? 'musc_annonces', color: '#C4161C' },
          },
        },
      }),
    });
    if (response.ok) {
      sent++;
    } else if (response.status === 404 || response.status === 400) {
      const detail = await response.text();
      if (detail.includes('UNREGISTERED') || detail.includes('INVALID_ARGUMENT')) invalid.push(token);
    }
  }
  if (invalid.length) await supabase.from('device_tokens').delete().in('token', invalid);

  return reply(200, { sent, removed: invalid.length });
});
