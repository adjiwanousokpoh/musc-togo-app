// Données de démonstration pour les émulateurs Firebase (jamais pour la production).
//
// Utilisation, émulateurs démarrés (npm run serve) :
//   npm --prefix functions run seed
//
// Crée un compte par profil du parcours utilisateur. Connexion dans l'app (ou
// l'interface des émulateurs, http://localhost:4000) avec le numéro indiqué ;
// le code SMS s'affiche dans la console des émulateurs.

import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { Timestamp, getFirestore } from 'firebase-admin/firestore';

process.env.FIRESTORE_EMULATOR_HOST ??= '127.0.0.1:8080';
process.env.FIREBASE_AUTH_EMULATOR_HOST ??= '127.0.0.1:9099';

initializeApp({ projectId: 'demo-musctogo' });
const db = getFirestore();
const auth = getAuth();

const day = 24 * 60 * 60 * 1000;
const now = Date.now();
const ts = (ms: number) => Timestamp.fromMillis(ms);

interface Person {
  uid: string;
  phone: string;
  firstName: string;
  lastName: string;
  city: string;
  status: 'none' | 'pending' | 'member' | 'refused';
  role?: 'treasurer' | 'board' | 'superadmin';
  memberNumber?: string;
  paidUntil?: number;
  claimsExistingMember?: boolean;
}

const people: Person[] = [
  { uid: 'superadmin', phone: '+22890000001', firstName: 'Président', lastName: 'Démo', city: 'Lomé', status: 'member', role: 'superadmin', memberNumber: 'MUSC-2026-0001', paidUntil: now + 200 * day },
  { uid: 'bureau', phone: '+22890000002', firstName: 'Secrétaire', lastName: 'Démo', city: 'Lomé', status: 'member', role: 'board', memberNumber: 'MUSC-2026-0002', paidUntil: now + 120 * day },
  { uid: 'tresorier', phone: '+22890000003', firstName: 'Trésorier', lastName: 'Démo', city: 'Kara', status: 'member', role: 'treasurer', memberNumber: 'MUSC-2026-0003', paidUntil: now + 30 * day },
  { uid: 'membre-a-jour', phone: '+22890000004', firstName: 'Kossi', lastName: 'Agbéko', city: 'Lomé', status: 'member', memberNumber: 'MUSC-2026-0004', paidUntil: now + 90 * day },
  { uid: 'membre-en-retard', phone: '+22890000005', firstName: 'Ama', lastName: 'Mensah', city: 'Sokodé', status: 'member', memberNumber: 'MUSC-2026-0005', paidUntil: now - 20 * day },
  { uid: 'membre-a-regler', phone: '+22890000006', firstName: 'Yao', lastName: 'Kpodar', city: 'Kpalimé', status: 'member', memberNumber: 'MUSC-2026-0006' },
  { uid: 'demande-1', phone: '+22890000007', firstName: 'Afi', lastName: 'Lawson', city: 'Lomé', status: 'pending', claimsExistingMember: true },
  { uid: 'demande-2', phone: '+22890000008', firstName: 'Komla', lastName: 'Adjo', city: 'Atakpamé', status: 'pending' },
  { uid: 'inscrit', phone: '+22890000009', firstName: 'Supporter', lastName: 'Démo', city: 'Lomé', status: 'none' },
  { uid: 'refuse', phone: '+22890000010', firstName: 'Refusé', lastName: 'Démo', city: 'Lomé', status: 'refused' },
];

async function main() {
  for (const p of people) {
    await auth.deleteUser(p.uid).catch(() => undefined);
    await auth.createUser({ uid: p.uid, phoneNumber: p.phone, displayName: `${p.firstName} ${p.lastName}` });
    const claims: Record<string, unknown> = {};
    if (p.status === 'member') claims.member = true;
    if (p.role) claims.role = p.role;
    await auth.setCustomUserClaims(p.uid, claims);

    await db.collection('users').doc(p.uid).set({
      firstName: p.firstName,
      lastName: p.lastName,
      phone: p.phone,
      city: p.city,
      photoUrl: null,
      membershipStatus: p.status,
      role: p.role ?? null,
      ...(p.memberNumber ? { memberNumber: p.memberNumber, memberSince: ts(now - 300 * day) } : {}),
      ...(p.paidUntil ? { paidUntil: ts(p.paidUntil) } : {}),
      ...(p.status === 'pending'
        ? {
            membershipRequest: {
              requestedAt: ts(now - 2 * day),
              claimsExistingMember: p.claimsExistingMember ?? false,
              rulesAcceptedAt: ts(now - 2 * day),
            },
          }
        : {}),
      ...(p.status === 'refused' ? { refusalReason: 'Inconnu du bureau (démo)' } : {}),
      createdAt: ts(now - 10 * day),
    });
  }

  await db.collection('counters').doc(`memberNumbers-${new Date().getUTCFullYear()}`).set({ next: 7 });
  await db.collection('settings').doc('club').set({
    memberNumberPrefix: 'MUSC',
    // Montant FICTIF pour les essais : la cotisation réelle n'est pas encore fixée (T03).
    dues: { amountXof: 12000, periodMonths: 12 },
  });

  const posts = [
    { id: 'bienvenue', title: 'Bienvenue sur l’app MUSC TOGO', body: 'Annonce de démonstration, visible par tous.', audience: 'public', pinned: true },
    { id: 'ag', title: 'Assemblée générale', body: 'Annonce interne de démonstration, réservée aux membres.', audience: 'members', pinned: true },
    { id: 'projection', title: 'Projection du prochain match', body: 'Rendez-vous au bar partenaire (démo).', audience: 'public', pinned: false },
  ];
  for (const [i, p] of posts.entries()) {
    const { id, ...data } = p;
    await db.collection('posts').doc(id).set({ ...data, authorUid: 'bureau', publishedAt: ts(now - i * day) });
  }

  const matches = [
    { id: 'm1', competition: 'Premier League', opponent: 'Adversaire A (démo)', home: true, kickoffAt: ts(now + 3 * day), status: 'scheduled' },
    { id: 'm2', competition: 'Coupe (démo)', opponent: 'Adversaire B (démo)', home: false, kickoffAt: ts(now - 4 * day), status: 'finished', score: { us: 2, them: 1 } },
  ];
  for (const m of matches) {
    const { id, ...data } = m;
    await db.collection('matches').doc(id).set(data);
  }

  await db.collection('events').doc('projection-m1').set({
    title: 'Projection : match du week-end (démo)', type: 'screening', audience: 'public',
    startsAt: ts(now + 3 * day), location: 'Bar partenaire, Lomé', capacity: 60, priceXof: 0, matchId: 'm1',
  });
  await db.collection('events').doc('sortie').set({
    title: 'Sortie des membres (démo)', type: 'outing', audience: 'members',
    startsAt: ts(now + 20 * day), location: 'Kpalimé', capacity: 25, priceXof: 5000,
  });

  console.log(`Données de démonstration créées : ${people.length} comptes, ${posts.length} annonces, ${matches.length} matchs, 2 événements.`);
  for (const p of people) console.log(`  ${p.phone}  ${p.uid}`);
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
