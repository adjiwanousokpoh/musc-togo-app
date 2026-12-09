import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  type RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import { deleteDoc, doc, getDoc, serverTimestamp, setDoc, Timestamp, updateDoc } from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';

let env: RulesTestEnvironment;

beforeAll(async () => {
  const [host, port] = process.env.FIRESTORE_EMULATOR_HOST!.split(':');
  env = await initializeTestEnvironment({
    projectId: 'demo-musctogo-rules',
    firestore: {
      host,
      port: Number(port),
      rules: readFileSync(resolve(__dirname, '../../firestore.rules'), 'utf8'),
    },
  });
});

afterAll(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  // Données de départ, écrites en contournant les règles (comme le serveur).
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'users/alice'), { firstName: 'Alice', lastName: 'A', city: 'Lomé', phone: '+22890000001', membershipStatus: 'none', createdAt: Timestamp.now() });
    await setDoc(doc(db, 'users/bob'), { firstName: 'Bob', lastName: 'B', city: 'Kara', phone: '+22890000002', membershipStatus: 'member', memberNumber: 'MUSC-2026-0001', createdAt: Timestamp.now() });
    await setDoc(doc(db, 'posts/public1'), { title: 'Projection', body: '…', audience: 'public', pinned: false, authorUid: 'board1' });
    await setDoc(doc(db, 'posts/internal1'), { title: 'AG', body: '…', audience: 'members', pinned: true, authorUid: 'board1' });
    await setDoc(doc(db, 'events/free'), { title: 'Projection', audience: 'public', startsAt: Timestamp.now(), capacity: 50, priceXof: 0 });
    await setDoc(doc(db, 'events/paid'), { title: 'Sortie', audience: 'members', startsAt: Timestamp.now(), capacity: 20, priceXof: 2000 });
    await setDoc(doc(db, 'payments/p1'), { uid: 'bob', amountXof: 12000, status: 'succeeded' });
    await setDoc(doc(db, 'settings/club'), { memberNumberPrefix: 'MUSC' });
    await setDoc(doc(db, 'matches/m1'), { opponent: 'Liverpool' });
  });
});

const visitor = () => env.unauthenticatedContext().firestore();
const inscrit = (uid = 'alice') => env.authenticatedContext(uid, { phone_number: '+22890000001' }).firestore();
const member = (uid = 'bob') => env.authenticatedContext(uid, { member: true }).firestore();
const treasurer = () => env.authenticatedContext('tres1', { member: true, role: 'treasurer' }).firestore();
const board = () => env.authenticatedContext('board1', { member: true, role: 'board' }).firestore();
const superadmin = () => env.authenticatedContext('sa1', { member: true, role: 'superadmin' }).firestore();

describe('profils (users)', () => {
  it('chacun lit son profil ; le bureau et le trésorier lisent tous les profils', async () => {
    await assertSucceeds(getDoc(doc(inscrit(), 'users/alice')));
    await assertFails(getDoc(doc(inscrit(), 'users/bob')));
    await assertFails(getDoc(doc(member(), 'users/alice')));
    await assertFails(getDoc(doc(visitor(), 'users/alice')));
    await assertSucceeds(getDoc(doc(treasurer(), 'users/alice')));
    await assertSucceeds(getDoc(doc(board(), 'users/alice')));
  });

  it('crée son profil seulement comme inscrit, avec son propre numéro', async () => {
    const db = env.authenticatedContext('carol', { phone_number: '+22890000003' }).firestore();
    const base = { firstName: 'Carol', lastName: 'C', city: 'Sokodé', phone: '+22890000003', membershipStatus: 'none', createdAt: serverTimestamp() };
    await assertFails(setDoc(doc(db, 'users/carol'), { ...base, membershipStatus: 'member' }));
    await assertFails(setDoc(doc(db, 'users/carol'), { ...base, role: 'board' }));
    await assertFails(setDoc(doc(db, 'users/carol'), { ...base, phone: '+22899999999' }));
    await assertFails(setDoc(doc(db, 'users/carol'), { ...base, firstName: '' }));
    await assertFails(setDoc(doc(db, 'users/dave'), base));
    await assertSucceeds(setDoc(doc(db, 'users/carol'), base));
  });

  it('modifie ses informations personnelles, jamais son statut, son rôle ou sa cotisation', async () => {
    await assertSucceeds(updateDoc(doc(inscrit(), 'users/alice'), { city: 'Kpalimé' }));
    await assertFails(updateDoc(doc(inscrit(), 'users/alice'), { membershipStatus: 'member' }));
    await assertFails(updateDoc(doc(inscrit(), 'users/alice'), { role: 'superadmin' }));
    await assertFails(updateDoc(doc(member(), 'users/bob'), { paidUntil: Timestamp.now() }));
    await assertFails(updateDoc(doc(member(), 'users/bob'), { memberNumber: 'MUSC-2026-9999' }));
    await assertFails(updateDoc(doc(board(), 'users/alice'), { membershipStatus: 'member' }));
    await assertFails(deleteDoc(doc(inscrit(), 'users/alice')));
  });
});

describe('actualités (posts)', () => {
  it('le public voit les annonces publiques, seuls les membres voient les internes', async () => {
    await assertSucceeds(getDoc(doc(visitor(), 'posts/public1')));
    await assertSucceeds(getDoc(doc(inscrit(), 'posts/public1')));
    await assertFails(getDoc(doc(visitor(), 'posts/internal1')));
    await assertFails(getDoc(doc(inscrit(), 'posts/internal1')));
    await assertSucceeds(getDoc(doc(member(), 'posts/internal1')));
    await assertSucceeds(getDoc(doc(treasurer(), 'posts/internal1')));
  });

  it('seul le bureau publie, en son nom', async () => {
    const post = { title: 'Nouveau', body: 'Texte', audience: 'members', pinned: false };
    await assertFails(setDoc(doc(member(), 'posts/n1'), { ...post, authorUid: 'bob' }));
    await assertFails(setDoc(doc(treasurer(), 'posts/n1'), { ...post, authorUid: 'tres1' }));
    await assertFails(setDoc(doc(board(), 'posts/n1'), { ...post, authorUid: 'quelquun' }));
    await assertFails(setDoc(doc(board(), 'posts/n1'), { ...post, audience: 'tous', authorUid: 'board1' }));
    await assertSucceeds(setDoc(doc(board(), 'posts/n1'), { ...post, authorUid: 'board1' }));
    await assertSucceeds(deleteDoc(doc(superadmin(), 'posts/public1')));
  });
});

describe('événements et inscriptions', () => {
  it("s'inscrit soi-même à un événement gratuit visible, jamais à un payant", async () => {
    const attendee = { status: 'registered', createdAt: serverTimestamp() };
    await assertSucceeds(setDoc(doc(inscrit(), 'events/free/attendees/alice'), attendee));
    await assertFails(setDoc(doc(inscrit(), 'events/free/attendees/bob'), attendee));
    await assertFails(setDoc(doc(inscrit(), 'events/paid/attendees/alice'), attendee));
    await assertFails(setDoc(doc(member(), 'events/paid/attendees/bob'), attendee));
    await assertFails(setDoc(doc(member(), 'events/free/attendees/bob'), { status: 'present', createdAt: serverTimestamp() }));
    await assertSucceeds(deleteDoc(doc(inscrit(), 'events/free/attendees/alice')));
  });

  it('seul le bureau crée un événement', async () => {
    const event = { title: 'Projection', audience: 'public', startsAt: Timestamp.now(), capacity: 30, priceXof: 0 };
    await assertFails(setDoc(doc(member(), 'events/e1'), event));
    await assertSucceeds(setDoc(doc(board(), 'events/e1'), event));
    await assertFails(setDoc(doc(board(), 'events/e2'), { ...event, priceXof: -5 }));
  });
});

describe('paiements, paramètres, données du serveur', () => {
  it('un membre lit ses paiements ; personne ne les écrit depuis l’app', async () => {
    await assertSucceeds(getDoc(doc(member(), 'payments/p1')));
    await assertFails(getDoc(doc(member('carl'), 'payments/p1')));
    await assertSucceeds(getDoc(doc(treasurer(), 'payments/p1')));
    await assertFails(setDoc(doc(member(), 'payments/p2'), { uid: 'bob', amountXof: 1, status: 'succeeded' }));
    await assertFails(updateDoc(doc(treasurer(), 'payments/p1'), { status: 'failed' }));
  });

  it('tout le monde lit les paramètres et les matchs ; seul le super admin change les paramètres', async () => {
    await assertSucceeds(getDoc(doc(visitor(), 'settings/club')));
    await assertSucceeds(getDoc(doc(visitor(), 'matches/m1')));
    await assertFails(setDoc(doc(board(), 'settings/club'), { memberNumberPrefix: 'X' }));
    await assertSucceeds(setDoc(doc(superadmin(), 'settings/club'), { memberNumberPrefix: 'MUSC' }));
    await assertFails(setDoc(doc(superadmin(), 'matches/m2'), { opponent: 'Arsenal' }));
  });

  it('compteurs et journal d’audit restent inaccessibles depuis l’app (sauf lecture du journal par le super admin)', async () => {
    await assertFails(getDoc(doc(superadmin(), 'counters/memberNumbers-2026')));
    await assertFails(setDoc(doc(superadmin(), 'auditLog/x'), { action: 'faux' }));
    await assertSucceeds(getDoc(doc(superadmin(), 'auditLog/x')));
    await assertFails(getDoc(doc(board(), 'auditLog/x')));
    await assertFails(getDoc(doc(superadmin(), 'autre/x')));
  });
});
