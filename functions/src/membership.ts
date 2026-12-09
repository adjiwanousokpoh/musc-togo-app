import type { Auth } from 'firebase-admin/auth';
import { FieldValue, Timestamp, type Firestore } from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';

import { writeAudit } from './audit.js';
import { requireCaller, requireRole, requireString } from './guards.js';
import type { Caller, ClubSettings, Role, StaffRole, UserDoc } from './model.js';

export const DEFAULT_MEMBER_NUMBER_PREFIX = 'MUSC';

/** Fusionne des droits dans le jeton de la personne (custom claims), sans effacer les autres. */
export async function mergeClaims(
  auth: Auth,
  uid: string,
  changes: { member?: boolean | null; role?: Role | null },
): Promise<void> {
  const current = (await auth.getUser(uid)).customClaims ?? {};
  const next: Record<string, unknown> = { ...current };
  for (const [key, value] of Object.entries(changes)) {
    if (value === null || value === false) delete next[key];
    else if (value !== undefined) next[key] = value;
  }
  await auth.setCustomUserClaims(uid, next);
}

/** Numéro de membre : PREFIXE-AAAA-NNNN, jamais réattribué (cahier M2-03). */
export function formatMemberNumber(prefix: string, year: number, sequence: number): string {
  return `${prefix}-${year}-${String(sequence).padStart(4, '0')}`;
}

/**
 * Parcours §2 et §2 bis : un inscrit demande l'adhésion. Il ne peut pas en
 * envoyer une deuxième tant que la première n'est pas traitée ; après un
 * refus, il peut redemander.
 */
export async function requestMembership(
  db: Firestore,
  callerArg: Caller | undefined,
  data: { claimsExistingMember?: unknown; acceptRules?: unknown },
): Promise<{ status: 'pending' }> {
  const caller = requireCaller(callerArg);
  if (data.acceptRules !== true) {
    throw new HttpsError('failed-precondition', 'Accepte le règlement du fan club pour envoyer ta demande.');
  }
  const ref = db.collection('users').doc(caller.uid);

  await db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists) {
      throw new HttpsError('failed-precondition', 'Complète ton profil avant de demander l’adhésion.');
    }
    const user = snap.data() as UserDoc;
    if (user.membershipStatus === 'pending') {
      throw new HttpsError('already-exists', 'Ta demande est déjà en attente de validation.');
    }
    if (user.membershipStatus === 'member') {
      throw new HttpsError('already-exists', 'Tu es déjà membre.');
    }
    const now = Timestamp.now();
    tx.update(ref, {
      membershipStatus: 'pending',
      membershipRequest: {
        requestedAt: now,
        claimsExistingMember: data.claimsExistingMember === true,
        rulesAcceptedAt: now,
      },
      refusalReason: null,
      updatedAt: now,
    });
    writeAudit(db, tx, {
      action: 'membership.request',
      actorUid: caller.uid,
      targetUid: caller.uid,
      entity: `users/${caller.uid}`,
      before: { membershipStatus: user.membershipStatus },
      after: { membershipStatus: 'pending' },
    });
  });
  return { status: 'pending' };
}

/**
 * Parcours §3 : le bureau ou le super administrateur valide (numéro de membre,
 * accès membre) ou refuse avec un motif.
 */
export async function reviewMembership(
  db: Firestore,
  auth: Auth,
  callerArg: Caller | undefined,
  data: { uid?: unknown; decision?: unknown; reason?: unknown },
  now: Date = new Date(),
): Promise<{ status: 'member' | 'refused'; memberNumber?: string }> {
  const caller = requireRole(callerArg, ['board', 'superadmin']);
  const uid = requireString(data.uid, 'uid', 128);
  const decision = data.decision;
  if (decision !== 'approve' && decision !== 'refuse') {
    throw new HttpsError('invalid-argument', 'Décision attendue : approve ou refuse.');
  }
  const reason = decision === 'refuse' ? requireString(data.reason, 'motif du refus') : null;

  const userRef = db.collection('users').doc(uid);
  const settingsRef = db.collection('settings').doc('club');
  const year = now.getUTCFullYear(); // heure de Lomé = GMT
  const counterRef = db.collection('counters').doc(`memberNumbers-${year}`);

  const result = await db.runTransaction(async (tx) => {
    const [userSnap, settingsSnap, counterSnap] = await Promise.all([
      tx.get(userRef),
      tx.get(settingsRef),
      tx.get(counterRef),
    ]);
    if (!userSnap.exists) throw new HttpsError('not-found', 'Personne introuvable.');
    const user = userSnap.data() as UserDoc;
    if (user.membershipStatus !== 'pending') {
      throw new HttpsError('failed-precondition', 'Cette demande a déjà été traitée.');
    }
    const updatedAt = Timestamp.fromDate(now);

    if (decision === 'refuse') {
      tx.update(userRef, { membershipStatus: 'refused', refusalReason: reason, updatedAt });
      writeAudit(db, tx, {
        action: 'membership.refuse',
        actorUid: caller.uid,
        targetUid: uid,
        entity: `users/${uid}`,
        before: { membershipStatus: 'pending' },
        after: { membershipStatus: 'refused', refusalReason: reason },
      });
      return { status: 'refused' as const };
    }

    // Une personne qui redevient membre garde son ancien numéro (jamais réattribué).
    let memberNumber = user.memberNumber;
    if (!memberNumber) {
      const settings = (settingsSnap.data() ?? {}) as ClubSettings;
      const prefix = settings.memberNumberPrefix ?? DEFAULT_MEMBER_NUMBER_PREFIX;
      const next = ((counterSnap.data()?.next as number | undefined) ?? 1);
      memberNumber = formatMemberNumber(prefix, year, next);
      tx.set(counterRef, { next: next + 1 }, { merge: true });
    }
    tx.update(userRef, {
      membershipStatus: 'member',
      memberNumber,
      memberSince: user.memberSince ?? updatedAt,
      refusalReason: null,
      updatedAt,
    });
    writeAudit(db, tx, {
      action: 'membership.approve',
      actorUid: caller.uid,
      targetUid: uid,
      entity: `users/${uid}`,
      before: { membershipStatus: 'pending' },
      after: { membershipStatus: 'member', memberNumber },
    });
    return { status: 'member' as const, memberNumber };
  });

  if (result.status === 'member') {
    await mergeClaims(auth, uid, { member: true });
  }
  return result;
}

/**
 * Parcours §3.7 : le bureau retire la qualité de membre (départ, exclusion).
 * La personne redevient inscrite ; ses rôles éventuels sont retirés aussi.
 */
export async function revokeMembership(
  db: Firestore,
  auth: Auth,
  callerArg: Caller | undefined,
  data: { uid?: unknown; reason?: unknown },
): Promise<{ status: 'none' }> {
  const caller = requireRole(callerArg, ['board', 'superadmin']);
  const uid = requireString(data.uid, 'uid', 128);
  const reason = requireString(data.reason, 'motif');
  const userRef = db.collection('users').doc(uid);

  await db.runTransaction(async (tx) => {
    const snap = await tx.get(userRef);
    if (!snap.exists) throw new HttpsError('not-found', 'Personne introuvable.');
    const user = snap.data() as UserDoc;
    if (user.membershipStatus !== 'member') {
      throw new HttpsError('failed-precondition', "Cette personne n'est pas membre.");
    }
    if (user.role === 'superadmin') {
      throw new HttpsError('permission-denied', 'Impossible de retirer la qualité de membre du super administrateur.');
    }
    tx.update(userRef, { membershipStatus: 'none', role: null, updatedAt: FieldValue.serverTimestamp() });
    writeAudit(db, tx, {
      action: 'membership.revoke',
      actorUid: caller.uid,
      targetUid: uid,
      entity: `users/${uid}`,
      before: { membershipStatus: 'member', role: user.role ?? null },
      after: { membershipStatus: 'none', role: null, reason },
    });
  });

  await mergeClaims(auth, uid, { member: null, role: null });
  return { status: 'none' };
}

/**
 * Parcours §11.5 : seul le super administrateur nomme ou retire un trésorier
 * ou un membre du bureau, parmi les membres.
 */
export async function setUserRole(
  db: Firestore,
  auth: Auth,
  callerArg: Caller | undefined,
  data: { uid?: unknown; role?: unknown },
): Promise<{ role: StaffRole | null }> {
  const caller = requireRole(callerArg, ['superadmin']);
  const uid = requireString(data.uid, 'uid', 128);
  const role = data.role;
  if (role !== 'treasurer' && role !== 'board' && role !== null) {
    throw new HttpsError('invalid-argument', 'Rôle attendu : treasurer, board ou null.');
  }
  if (uid === caller.uid) {
    throw new HttpsError('failed-precondition', 'Le super administrateur ne change pas son propre rôle.');
  }
  const userRef = db.collection('users').doc(uid);

  await db.runTransaction(async (tx) => {
    const snap = await tx.get(userRef);
    if (!snap.exists) throw new HttpsError('not-found', 'Personne introuvable.');
    const user = snap.data() as UserDoc;
    if (user.membershipStatus !== 'member') {
      throw new HttpsError('failed-precondition', 'Un rôle ne peut être donné qu’à un membre.');
    }
    if (user.role === 'superadmin') {
      throw new HttpsError('permission-denied', 'Le rôle de super administrateur ne se change pas ici.');
    }
    tx.update(userRef, { role, updatedAt: FieldValue.serverTimestamp() });
    writeAudit(db, tx, {
      action: 'role.set',
      actorUid: caller.uid,
      targetUid: uid,
      entity: `users/${uid}`,
      before: { role: user.role ?? null },
      after: { role },
    });
  });

  await mergeClaims(auth, uid, { role });
  return { role };
}
