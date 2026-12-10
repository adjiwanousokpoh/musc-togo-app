// Fonction serveur « issue-member-card » (Supabase Edge Function, Deno).
//
// Carte de membre numérique (cahier M2-04, parcours §5) : un jeton signé avec
// une clé Ed25519. L'app le garde pour l'afficher hors connexion (QR code) ;
// le scanner du bureau le vérifie hors connexion avec la clé publique,
// embarquée dans l'app (lib/app/config.dart). La clé privée reste dans les
// secrets Supabase (MEMBER_CARD_PRIVATE_KEY, PEM PKCS#8).
//
// Format (identique à l'ancienne version Firebase, lu par MemberCardVerifier) :
//   base64url(JSON du contenu) + "." + base64url(signature du premier morceau)
// Contenu : { v: 1, uid, n, fn, ln, pu, iat, exp } (dates en millisecondes).

import { createClient } from 'npm:@supabase/supabase-js@2';

const CARD_VALIDITY_MS = 400 * 24 * 60 * 60 * 1000;

const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

function reply(status: number, body: unknown): Response {
  return new Response(JSON.stringify(body), { status, headers: { ...cors, 'Content-Type': 'application/json' } });
}

function b64url(bytes: Uint8Array): string {
  let s = '';
  for (const b of bytes) s += String.fromCharCode(b);
  return btoa(s).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

let keyPromise: Promise<CryptoKey> | null = null;
function privateKey(): Promise<CryptoKey> {
  keyPromise ??= (async () => {
    const pem = (Deno.env.get('MEMBER_CARD_PRIVATE_KEY') ?? '').replace(/\\n/g, '\n');
    const der = Uint8Array.from(
      atob(pem.replace(/-----[A-Z ]+-----/g, '').replace(/\s+/g, '')),
      (c) => c.charCodeAt(0),
    );
    return await crypto.subtle.importKey('pkcs8', der, { name: 'Ed25519' }, false, ['sign']);
  })();
  return keyPromise;
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return reply(200, {});
  if (req.method !== 'POST') return reply(405, { code: 'invalid-argument', message: 'Méthode non autorisée.' });

  // Client « au nom de » la personne qui appelle : la base applique ses règles.
  // Clé publique : celle de l'environnement, sinon celle envoyée par l'app.
  const apiKey = Deno.env.get('SUPABASE_ANON_KEY') ?? req.headers.get('apikey') ?? '';
  const supabase = createClient(Deno.env.get('SUPABASE_URL')!, apiKey, {
    global: { headers: { Authorization: req.headers.get('Authorization') ?? '' } },
  });
  const { data: auth } = await supabase.auth.getUser();
  if (!auth.user) return reply(401, { code: 'unauthenticated', message: 'Connecte-toi d’abord.' });

  const { data: me, error } = await supabase
    .from('profiles')
    .select('id, first_name, last_name, membership_status, member_number, paid_until')
    .eq('id', auth.user.id)
    .maybeSingle();
  if (error) return reply(500, { code: 'internal', message: 'Erreur du serveur, réessaie plus tard.' });
  if (!me || me.membership_status !== 'member' || !me.member_number) {
    return reply(412, {
      code: 'failed-precondition',
      message: 'Ta carte sera disponible une fois ton adhésion validée.',
    });
  }

  const now = Date.now();
  const payload = {
    v: 1,
    uid: me.id,
    n: me.member_number,
    fn: me.first_name,
    ln: me.last_name,
    pu: me.paid_until ? Date.parse(me.paid_until) : null,
    iat: now,
    exp: now + CARD_VALIDITY_MS,
  };
  const body = b64url(new TextEncoder().encode(JSON.stringify(payload)));
  const signature = new Uint8Array(
    await crypto.subtle.sign('Ed25519', await privateKey(), new TextEncoder().encode(body)),
  );
  return reply(200, { token: `${body}.${b64url(signature)}` });
});
