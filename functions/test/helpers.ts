// Outils communs aux tests. Ils tournent contre les émulateurs Firebase lancés
// par `npm test` (firebase emulators:exec), avec le projet de démonstration
// `demo-musctogo` : aucune donnée réelle, aucun accès à internet.

import { getApps, initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { Timestamp, getFirestore } from 'firebase-admin/firestore';

import type { Caller, Role, UserDoc } from '../src/model.js';

export const PROJECT_ID = 'demo-musctogo';

if (!process.env.FIRESTORE_EMULATOR_HOST) {
  throw new Error('Lancer les tests avec `npm test` (émulateurs Firebase requis).');
}

if (getApps().length === 0) initializeApp({ projectId: PROJECT_ID });
export const db = getFirestore();
export const auth = getAuth();

export async function resetEmulators(): Promise<void> {
  const firestoreHost = process.env.FIRESTORE_EMULATOR_HOST;
  const authHost = process.env.FIREBASE_AUTH_EMULATOR_HOST;
  await fetch(`http://${firestoreHost}/emulator/v1/projects/${PROJECT_ID}/databases/(default)/documents`, {
    method: 'DELETE',
  });
  if (authHost) {
    await fetch(`http://${authHost}/emulator/v1/projects/${PROJECT_ID}/accounts`, { method: 'DELETE' });
  }
}

let phoneCounter = 90000000;

/** Crée un compte (Auth) et son profil Firestore, avec le statut et le rôle voulus. */
export async function createPerson(options: {
  firstName?: string;
  status?: UserDoc['membershipStatus'];
  role?: Role;
  memberNumber?: string;
  paidUntil?: Date;
} = {}): Promise<{ uid: string; caller: Caller }> {
  const phone = `+228${phoneCounter++}`;
  const user = await auth.createUser({ phoneNumber: phone });
  const status = options.status ?? 'none';
  const claims: Record<string, unknown> = {};
  if (status === 'member') claims.member = true;
  if (options.role) claims.role = options.role;
  await auth.setCustomUserClaims(user.uid, claims);

  const doc: Record<string, unknown> = {
    firstName: options.firstName ?? 'Kossi',
    lastName: 'Agbeko',
    phone,
    city: 'Lomé',
    membershipStatus: status,
    role: options.role ?? null,
    createdAt: Timestamp.now(),
  };
  if (options.memberNumber) doc.memberNumber = options.memberNumber;
  if (options.paidUntil) doc.paidUntil = Timestamp.fromDate(options.paidUntil);
  await db.collection('users').doc(user.uid).set(doc);
  return { uid: user.uid, caller: { uid: user.uid, token: claims } };
}

export async function userDoc(uid: string): Promise<UserDoc> {
  return (await db.collection('users').doc(uid).get()).data() as UserDoc;
}

export async function claimsOf(uid: string): Promise<Record<string, unknown>> {
  return (await auth.getUser(uid)).customClaims ?? {};
}

export async function auditActions(): Promise<string[]> {
  const snap = await db.collection('auditLog').get();
  return snap.docs.map((d) => d.get('action') as string).sort();
}

/** Attend une erreur HttpsError avec le code donné. */
export async function expectHttpsError(promise: Promise<unknown>, code: string): Promise<void> {
  try {
    await promise;
  } catch (error) {
    const actual = (error as { code?: string }).code;
    if (actual !== code) throw new Error(`Code attendu « ${code} », reçu « ${actual} » : ${String(error)}`);
    return;
  }
  throw new Error(`Une erreur « ${code} » était attendue, mais l'appel a réussi.`);
}
