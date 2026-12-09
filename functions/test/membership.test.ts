import { beforeEach, describe, expect, it } from 'vitest';

import {
  formatMemberNumber,
  requestMembership,
  reviewMembership,
  revokeMembership,
  setUserRole,
} from '../src/membership.js';
import { auditActions, auth, claimsOf, createPerson, db, expectHttpsError, resetEmulators, userDoc } from './helpers.js';

const NOW = new Date('2026-12-10T10:00:00Z');

beforeEach(resetEmulators);

describe('numéro de membre', () => {
  it('suit le format PREFIXE-AAAA-NNNN', () => {
    expect(formatMemberNumber('MUSC', 2026, 7)).toBe('MUSC-2026-0007');
  });
});

describe("demande d'adhésion (parcours §2, §2 bis)", () => {
  it('passe un inscrit en « demande en attente »', async () => {
    const { uid, caller } = await createPerson();
    await requestMembership(db, caller, { acceptRules: true, claimsExistingMember: true });

    const user = await userDoc(uid);
    expect(user.membershipStatus).toBe('pending');
    expect(user.membershipRequest?.claimsExistingMember).toBe(true);
    expect(await auditActions()).toEqual(['membership.request']);
  });

  it('exige une connexion, le règlement accepté et un profil', async () => {
    await expectHttpsError(requestMembership(db, undefined, { acceptRules: true }), 'unauthenticated');
    const { caller } = await createPerson();
    await expectHttpsError(requestMembership(db, caller, {}), 'failed-precondition');
    await expectHttpsError(
      requestMembership(db, { uid: 'sans-profil', token: {} }, { acceptRules: true }),
      'failed-precondition',
    );
  });

  it("refuse une deuxième demande tant que la première n'est pas traitée", async () => {
    const { caller } = await createPerson();
    await requestMembership(db, caller, { acceptRules: true });
    await expectHttpsError(requestMembership(db, caller, { acceptRules: true }), 'already-exists');
  });

  it('permet de redemander après un refus', async () => {
    const board = await createPerson({ status: 'member', role: 'board' });
    const { uid, caller } = await createPerson();
    await requestMembership(db, caller, { acceptRules: true });
    await reviewMembership(db, auth, board.caller, { uid, decision: 'refuse', reason: 'Inconnu du bureau' });
    await requestMembership(db, caller, { acceptRules: true });
    expect((await userDoc(uid)).membershipStatus).toBe('pending');
  });
});

describe('validation par le bureau (parcours §3)', () => {
  it('donne un numéro de membre et les droits de membre', async () => {
    const board = await createPerson({ status: 'member', role: 'board' });
    const a = await createPerson();
    const b = await createPerson();
    await requestMembership(db, a.caller, { acceptRules: true });
    await requestMembership(db, b.caller, { acceptRules: true });

    const ra = await reviewMembership(db, auth, board.caller, { uid: a.uid, decision: 'approve' }, NOW);
    const rb = await reviewMembership(db, auth, board.caller, { uid: b.uid, decision: 'approve' }, NOW);

    expect(ra.memberNumber).toBe('MUSC-2026-0001');
    expect(rb.memberNumber).toBe('MUSC-2026-0002');
    expect((await userDoc(a.uid)).membershipStatus).toBe('member');
    expect(await claimsOf(a.uid)).toEqual({ member: true });
  });

  it('utilise le préfixe des paramètres du club', async () => {
    await db.collection('settings').doc('club').set({ memberNumberPrefix: 'MUSCU' });
    const board = await createPerson({ status: 'member', role: 'superadmin' });
    const a = await createPerson();
    await requestMembership(db, a.caller, { acceptRules: true });
    const r = await reviewMembership(db, auth, board.caller, { uid: a.uid, decision: 'approve' }, NOW);
    expect(r.memberNumber).toBe('MUSCU-2026-0001');
  });

  it('exige un motif pour refuser, et enregistre le refus', async () => {
    const board = await createPerson({ status: 'member', role: 'board' });
    const { uid, caller } = await createPerson();
    await requestMembership(db, caller, { acceptRules: true });

    await expectHttpsError(reviewMembership(db, auth, board.caller, { uid, decision: 'refuse' }), 'invalid-argument');
    await reviewMembership(db, auth, board.caller, { uid, decision: 'refuse', reason: 'Doublon' });

    const user = await userDoc(uid);
    expect(user.membershipStatus).toBe('refused');
    expect(user.refusalReason).toBe('Doublon');
    expect(await claimsOf(uid)).toEqual({});
  });

  it('est réservée au bureau et au super administrateur', async () => {
    const treasurer = await createPerson({ status: 'member', role: 'treasurer' });
    const member = await createPerson({ status: 'member' });
    const { uid, caller } = await createPerson();
    await requestMembership(db, caller, { acceptRules: true });

    for (const c of [treasurer.caller, member.caller, caller]) {
      await expectHttpsError(reviewMembership(db, auth, c, { uid, decision: 'approve' }), 'permission-denied');
    }
  });

  it("ne traite pas deux fois la même demande", async () => {
    const board = await createPerson({ status: 'member', role: 'board' });
    const { uid, caller } = await createPerson();
    await requestMembership(db, caller, { acceptRules: true });
    await reviewMembership(db, auth, board.caller, { uid, decision: 'approve' }, NOW);
    await expectHttpsError(
      reviewMembership(db, auth, board.caller, { uid, decision: 'approve' }, NOW),
      'failed-precondition',
    );
  });
});

describe('retrait de la qualité de membre (parcours §3.7)', () => {
  it('rend la personne inscrite, retire droits et rôle, garde le numéro', async () => {
    const board = await createPerson({ status: 'member', role: 'board' });
    const t = await createPerson({ status: 'member', role: 'treasurer', memberNumber: 'MUSC-2026-0042' });

    await revokeMembership(db, auth, board.caller, { uid: t.uid, reason: 'Départ' });

    const user = await userDoc(t.uid);
    expect(user.membershipStatus).toBe('none');
    expect(user.role).toBeNull();
    expect(user.memberNumber).toBe('MUSC-2026-0042');
    expect(await claimsOf(t.uid)).toEqual({});
  });

  it('protège le super administrateur', async () => {
    const board = await createPerson({ status: 'member', role: 'board' });
    const sa = await createPerson({ status: 'member', role: 'superadmin' });
    await expectHttpsError(revokeMembership(db, auth, board.caller, { uid: sa.uid, reason: 'x' }), 'permission-denied');
  });
});

describe('rôles (parcours §11.5)', () => {
  it('seul le super administrateur nomme un trésorier ou un membre du bureau', async () => {
    const sa = await createPerson({ status: 'member', role: 'superadmin' });
    const board = await createPerson({ status: 'member', role: 'board' });
    const m = await createPerson({ status: 'member' });

    await expectHttpsError(setUserRole(db, auth, board.caller, { uid: m.uid, role: 'treasurer' }), 'permission-denied');
    await setUserRole(db, auth, sa.caller, { uid: m.uid, role: 'treasurer' });

    expect((await userDoc(m.uid)).role).toBe('treasurer');
    expect(await claimsOf(m.uid)).toEqual({ member: true, role: 'treasurer' });

    await setUserRole(db, auth, sa.caller, { uid: m.uid, role: null });
    expect(await claimsOf(m.uid)).toEqual({ member: true });
    expect(await auditActions()).toEqual(['role.set', 'role.set']);
  });

  it("ne donne un rôle qu'à un membre, et jamais super administrateur", async () => {
    const sa = await createPerson({ status: 'member', role: 'superadmin' });
    const inscrit = await createPerson();
    await expectHttpsError(setUserRole(db, auth, sa.caller, { uid: inscrit.uid, role: 'board' }), 'failed-precondition');
    const m = await createPerson({ status: 'member' });
    await expectHttpsError(setUserRole(db, auth, sa.caller, { uid: m.uid, role: 'superadmin' }), 'invalid-argument');
  });
});
