import { createPrivateKey, generateKeyPairSync } from 'node:crypto';

import { beforeEach, describe, expect, it } from 'vitest';

import {
  CARD_VALIDITY_MS,
  issueMemberCard,
  rawPublicKeyBase64,
  signMemberCard,
  verifyMemberCard,
  type MemberCardPayload,
} from '../src/memberCard.js';
import { createPerson, db, expectHttpsError, resetEmulators } from './helpers.js';

/**
 * Vecteur de test partagé avec l'app (test/members/member_card_token_test.dart) :
 * clé de test fixe (graine 0, 1, 2… 31), JAMAIS utilisée en vrai. La signature
 * Ed25519 étant déterministe, le jeton attendu est toujours le même.
 */
export const TEST_VECTOR = {
  privateKey: createPrivateKey({
    key: Buffer.concat([
      Buffer.from('302e020100300506032b657004220420', 'hex'),
      Buffer.from(Array.from({ length: 32 }, (_, i) => i)),
    ]),
    format: 'der',
    type: 'pkcs8',
  }),
  publicKeyBase64: 'A6EHv/POEL4dcN0Y50vAmWfk1jCbpQ1fHdyGZBJVMbg=',
  payload: {
    v: 1,
    uid: 'uid-test',
    n: 'MUSC-2026-0001',
    fn: 'Kossi',
    ln: 'Agbéko',
    pu: 1796083200000,
    iat: 1765324800000,
    exp: 1799884800000,
  } satisfies MemberCardPayload,
  token:
    'eyJ2IjoxLCJ1aWQiOiJ1aWQtdGVzdCIsIm4iOiJNVVNDLTIwMjYtMDAwMSIsImZuIjoiS29zc2kiLCJsbiI6IkFnYsOpa28iLCJwdSI6MTc5NjA4MzIwMDAwMCwiaWF0IjoxNzY1MzI0ODAwMDAwLCJleHAiOjE3OTk4ODQ4MDAwMDB9.x-AldGvEztFlyNcUW9htqamZ9yEEXqjw4elOB0kSG2EImh90mDX57-34IXDqI5dAFV-GJ032NooKyyyaC-4qAw',
};

describe('jeton de carte de membre', () => {
  it('produit exactement le vecteur de test partagé avec l’app', () => {
    expect(rawPublicKeyBase64(TEST_VECTOR.privateKey)).toBe(TEST_VECTOR.publicKeyBase64);
    expect(signMemberCard(TEST_VECTOR.payload, TEST_VECTOR.privateKey)).toBe(TEST_VECTOR.token);
  });

  it('se vérifie avec la clé publique, et refuse une carte modifiée ou expirée', () => {
    const { privateKey, publicKey } = generateKeyPairSync('ed25519');
    const now = Date.now();
    const payload: MemberCardPayload = { ...TEST_VECTOR.payload, iat: now, exp: now + 1000 };
    const token = signMemberCard(payload, privateKey);

    expect(verifyMemberCard(token, publicKey, now)).toEqual(payload);

    const [body, sig] = token.split('.');
    const forgedBody = Buffer.from(
      Buffer.from(body!, 'base64url').toString('utf8').replace('MUSC-2026-0001', 'MUSC-2026-0099'),
    ).toString('base64url');
    expect(verifyMemberCard(`${forgedBody}.${sig}`, publicKey, now)).toBeNull();
    expect(verifyMemberCard(token, publicKey, now + 2000)).toBeNull();

    const other = generateKeyPairSync('ed25519');
    expect(verifyMemberCard(token, other.publicKey, now)).toBeNull();
  });
});

describe('délivrance de la carte (Function issueMemberCard)', () => {
  beforeEach(resetEmulators);

  it('délivre une carte signée à un membre, avec son échéance de cotisation', async () => {
    const paidUntil = new Date('2027-12-10T00:00:00Z');
    const m = await createPerson({ status: 'member', memberNumber: 'MUSC-2026-0003', paidUntil });
    const now = Date.parse('2026-12-10T00:00:00Z');

    const { token, payload } = await issueMemberCard(db, m.caller, TEST_VECTOR.privateKey, now);

    expect(payload).toMatchObject({ uid: m.uid, n: 'MUSC-2026-0003', pu: paidUntil.getTime(), exp: now + CARD_VALIDITY_MS });
    const publicKey = createPrivateKey(TEST_VECTOR.privateKey.export({ format: 'pem', type: 'pkcs8' }));
    expect(verifyMemberCard(token, publicKey, now)).toEqual(payload);
  });

  it("refuse un inscrit qui n'est pas membre", async () => {
    const inscrit = await createPerson();
    await expectHttpsError(issueMemberCard(db, inscrit.caller, TEST_VECTOR.privateKey), 'permission-denied');
  });
});
