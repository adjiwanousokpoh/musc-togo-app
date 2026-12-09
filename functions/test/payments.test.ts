import { beforeEach, describe, expect, it } from 'vitest';

import { addMonthsUtc, applyPaymentWebhook, extendPaidUntil, initiateDuesPayment } from '../src/payments/payments.js';
import { FAKE_SIGNATURE_HEADER, FakePaymentProvider, InvalidWebhookSignature } from '../src/payments/provider.js';
import { auditActions, createPerson, db, expectHttpsError, resetEmulators, userDoc } from './helpers.js';

const provider = new FakePaymentProvider('secret-de-test');

beforeEach(async () => {
  await resetEmulators();
  await db.collection('settings').doc('club').set({ dues: { amountXof: 12000, periodMonths: 12 } });
});

describe('calcul des échéances', () => {
  it('ajoute des mois en restant sur un jour valide', () => {
    expect(addMonthsUtc(new Date('2026-01-31T00:00:00Z'), 1).toISOString()).toBe('2026-02-28T00:00:00.000Z');
    expect(addMonthsUtc(new Date('2026-03-15T08:00:00Z'), 12).toISOString()).toBe('2027-03-15T08:00:00.000Z');
  });

  it("prolonge depuis l'échéance si elle n'est pas dépassée, sinon depuis aujourd'hui", () => {
    const now = new Date('2026-12-10T00:00:00Z');
    expect(extendPaidUntil(new Date('2027-01-31T00:00:00Z'), now, 12).toISOString()).toBe('2028-01-31T00:00:00.000Z');
    expect(extendPaidUntil(new Date('2026-01-01T00:00:00Z'), now, 12).toISOString()).toBe('2027-12-10T00:00:00.000Z');
    expect(extendPaidUntil(null, now, 1).toISOString()).toBe('2027-01-10T00:00:00.000Z');
  });
});

describe('lancement du paiement (parcours §4)', () => {
  it('crée un paiement en attente avec le montant fixé par le serveur', async () => {
    const m = await createPerson({ status: 'member' });
    const { paymentId, amountXof } = await initiateDuesPayment(db, provider, m.caller, {
      method: 'tmoney',
      payerPhone: '+22890112233',
    });

    const payment = (await db.collection('payments').doc(paymentId).get()).data()!;
    expect(amountXof).toBe(12000);
    expect(payment).toMatchObject({
      uid: m.uid,
      amountXof: 12000,
      status: 'pending',
      method: 'tmoney',
      providerRef: `FAKE-${paymentId}`,
    });
  });

  it('est réservé aux membres et vérifie le moyen de paiement et le numéro', async () => {
    const inscrit = await createPerson();
    await expectHttpsError(
      initiateDuesPayment(db, provider, inscrit.caller, { method: 'tmoney', payerPhone: '+22890112233' }),
      'permission-denied',
    );
    const m = await createPerson({ status: 'member' });
    await expectHttpsError(
      initiateDuesPayment(db, provider, m.caller, { method: 'visa', payerPhone: '+22890112233' }),
      'invalid-argument',
    );
    await expectHttpsError(
      initiateDuesPayment(db, provider, m.caller, { method: 'moov', payerPhone: '90112233' }),
      'invalid-argument',
    );
  });

  it("refuse tant que le bureau n'a pas fixé la cotisation (T03)", async () => {
    await db.collection('settings').doc('club').set({});
    const m = await createPerson({ status: 'member' });
    await expectHttpsError(
      initiateDuesPayment(db, provider, m.caller, { method: 'moov', payerPhone: '+22899112233' }),
      'failed-precondition',
    );
  });
});

describe('confirmation par webhook', () => {
  async function pendingPayment(paidUntil?: Date) {
    const m = await createPerson({ status: 'member', paidUntil });
    const { paymentId } = await initiateDuesPayment(db, provider, m.caller, {
      method: 'tmoney',
      payerPhone: '+22890112233',
    });
    return { uid: m.uid, paymentId };
  }

  it('confirme le paiement et prolonge la cotisation', async () => {
    const { uid, paymentId } = await pendingPayment();
    const now = new Date('2026-12-10T12:00:00Z');
    const outcome = await applyPaymentWebhook(
      db,
      { reference: paymentId, providerRef: 'TX1', status: 'succeeded', amountXof: 12000 },
      now,
    );

    expect(outcome).toBe('applied');
    expect((await userDoc(uid)).paidUntil?.toDate().toISOString()).toBe('2027-12-10T12:00:00.000Z');
    const payment = (await db.collection('payments').doc(paymentId).get()).data()!;
    expect(payment.status).toBe('succeeded');
    expect(await auditActions()).toEqual(['payment.succeeded']);
  });

  it("ne compte jamais deux fois la même notification", async () => {
    const { uid, paymentId } = await pendingPayment();
    const event = { reference: paymentId, providerRef: 'TX1', status: 'succeeded' as const, amountXof: 12000 };
    const now = new Date('2026-12-10T12:00:00Z');
    await applyPaymentWebhook(db, event, now);
    const second = await applyPaymentWebhook(db, event, now);

    expect(second).toBe('already_processed');
    expect((await userDoc(uid)).paidUntil?.toDate().toISOString()).toBe('2027-12-10T12:00:00.000Z');
  });

  it("refuse un montant différent de celui demandé", async () => {
    const { uid, paymentId } = await pendingPayment();
    const outcome = await applyPaymentWebhook(db, {
      reference: paymentId,
      providerRef: 'TX1',
      status: 'succeeded',
      amountXof: 100,
    });
    expect(outcome).toBe('amount_mismatch');
    expect((await userDoc(uid)).paidUntil ?? null).toBeNull();
  });

  it("enregistre un échec sans toucher à l'échéance", async () => {
    const before = new Date('2027-06-01T00:00:00Z');
    const { uid, paymentId } = await pendingPayment(before);
    await applyPaymentWebhook(db, {
      reference: paymentId,
      providerRef: 'TX1',
      status: 'failed',
      amountXof: 12000,
      failureReason: 'solde_insuffisant',
    });
    const payment = (await db.collection('payments').doc(paymentId).get()).data()!;
    expect(payment.status).toBe('failed');
    expect(payment.failureReason).toBe('solde_insuffisant');
    expect((await userDoc(uid)).paidUntil?.toDate().toISOString()).toBe(before.toISOString());
  });
});

describe('faux agrégateur', () => {
  it('accepte une notification signée et refuse une notification modifiée', () => {
    const body = Buffer.from(JSON.stringify({ reference: 'p1', providerRef: 'TX', status: 'succeeded', amountXof: 12000 }));
    const signature = provider.sign(body);
    expect(provider.parseWebhook(body, { [FAKE_SIGNATURE_HEADER]: signature }).reference).toBe('p1');

    const forged = Buffer.from(body.toString().replace('12000', '1'));
    expect(() => provider.parseWebhook(forged, { [FAKE_SIGNATURE_HEADER]: signature })).toThrow(InvalidWebhookSignature);
    expect(() => provider.parseWebhook(body, {})).toThrow(InvalidWebhookSignature);
  });
});
