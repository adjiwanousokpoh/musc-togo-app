import { createPrivateKey, createPublicKey, sign, verify, type KeyObject } from 'node:crypto';

import type { Firestore } from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';

import { requireMember } from './guards.js';
import type { Caller, UserDoc } from './model.js';

/**
 * Carte de membre numérique (cahier M2-04, parcours §5) : un jeton signé par
 * le serveur avec une clé Ed25519. L'app le garde pour l'afficher hors
 * connexion (QR code) ; le scanner du bureau le vérifie hors connexion avec la
 * clé publique, embarquée dans l'app. Personne ne peut fabriquer une carte
 * sans la clé privée, qui reste dans les secrets des Functions.
 *
 * Format : base64url(JSON du contenu) + "." + base64url(signature du premier morceau).
 * Le statut « À jour / En retard » est recalculé au moment du scan à partir de
 * `pu` (date de fin de cotisation), pour rester juste même si la carte a été
 * téléchargée il y a longtemps.
 */
export interface MemberCardPayload {
  v: 1;
  uid: string;
  /** Numéro de membre. */
  n: string;
  fn: string;
  ln: string;
  /** Cotisation payée jusqu'au (millisecondes depuis 1970), ou null. */
  pu: number | null;
  /** Date d'émission. */
  iat: number;
  /** Date d'expiration : l'app redemande une carte avant. */
  exp: number;
}

export const CARD_VALIDITY_MS = 400 * 24 * 60 * 60 * 1000;

function b64url(data: Buffer): string {
  return data.toString('base64url');
}

export function signMemberCard(payload: MemberCardPayload, privateKey: KeyObject): string {
  const body = b64url(Buffer.from(JSON.stringify(payload), 'utf8'));
  const signature = sign(null, Buffer.from(body, 'ascii'), privateKey);
  return `${body}.${b64url(signature)}`;
}

/** Vérification (côté serveur, pour les tests ; l'app fait la même chose en Dart). */
export function verifyMemberCard(token: string, publicKey: KeyObject, now = Date.now()): MemberCardPayload | null {
  const [body, sig, extra] = token.split('.');
  if (!body || !sig || extra !== undefined) return null;
  const ok = verify(null, Buffer.from(body, 'ascii'), publicKey, Buffer.from(sig, 'base64url'));
  if (!ok) return null;
  const payload = JSON.parse(Buffer.from(body, 'base64url').toString('utf8')) as MemberCardPayload;
  if (payload.v !== 1 || payload.exp < now) return null;
  return payload;
}

export function loadPrivateKey(pem: string): KeyObject {
  return createPrivateKey(pem);
}

/** Clé publique brute (32 octets, base64), à copier dans la configuration de l'app. */
export function rawPublicKeyBase64(privateKey: KeyObject): string {
  const jwk = createPublicKey(privateKey).export({ format: 'jwk' });
  return Buffer.from(jwk.x as string, 'base64url').toString('base64');
}

/** Function « issueMemberCard » : délivre la carte du membre connecté. */
export async function issueMemberCard(
  db: Firestore,
  callerArg: Caller | undefined,
  privateKey: KeyObject,
  now = Date.now(),
): Promise<{ token: string; payload: MemberCardPayload }> {
  const caller = requireMember(callerArg);
  const snap = await db.collection('users').doc(caller.uid).get();
  const user = snap.data() as UserDoc | undefined;
  if (!user || user.membershipStatus !== 'member' || !user.memberNumber) {
    throw new HttpsError('failed-precondition', 'Ta carte sera disponible une fois ton adhésion validée.');
  }
  const payload: MemberCardPayload = {
    v: 1,
    uid: caller.uid,
    n: user.memberNumber,
    fn: user.firstName,
    ln: user.lastName,
    pu: user.paidUntil ? user.paidUntil.toMillis() : null,
    iat: now,
    exp: now + CARD_VALIDITY_MS,
  };
  return { token: signMemberCard(payload, privateKey), payload };
}
