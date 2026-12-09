import { Timestamp, type Firestore } from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';

import { writeAudit } from '../audit.js';
import { requireMember } from '../guards.js';
import type { Caller, ClubSettings, PaymentDoc, PaymentMethod, UserDoc } from '../model.js';
import type { PaymentProvider, WebhookEvent } from './provider.js';

/** Ajoute des mois à une date (UTC), en restant au dernier jour du mois si besoin (31 janv. + 1 mois = 28/29 févr.). */
export function addMonthsUtc(date: Date, months: number): Date {
  const result = new Date(date.getTime());
  const day = result.getUTCDate();
  result.setUTCDate(1);
  result.setUTCMonth(result.getUTCMonth() + months);
  const lastDay = new Date(Date.UTC(result.getUTCFullYear(), result.getUTCMonth() + 1, 0)).getUTCDate();
  result.setUTCDate(Math.min(day, lastDay));
  return result;
}

/**
 * Nouvelle échéance après un paiement : on prolonge à partir de l'échéance
 * actuelle si elle n'est pas dépassée, sinon à partir d'aujourd'hui.
 */
export function extendPaidUntil(current: Date | null, now: Date, periodMonths: number): Date {
  const start = current && current.getTime() > now.getTime() ? current : now;
  return addMonthsUtc(start, periodMonths);
}

const PHONE_PATTERN = /^\+[1-9]\d{7,14}$/;

/**
 * Function « initiatePayment » (parcours §4) : crée le paiement « en attente »
 * avec le montant lu côté serveur, puis le demande à l'agrégateur. Le client ne
 * fixe jamais le montant.
 */
export async function initiateDuesPayment(
  db: Firestore,
  provider: PaymentProvider,
  callerArg: Caller | undefined,
  data: { method?: unknown; payerPhone?: unknown },
): Promise<{ paymentId: string; amountXof: number }> {
  const caller = requireMember(callerArg);
  const method = data.method;
  if (method !== 'tmoney' && method !== 'moov') {
    throw new HttpsError('invalid-argument', 'Moyen de paiement attendu : tmoney ou moov.');
  }
  const payerPhone = data.payerPhone;
  if (typeof payerPhone !== 'string' || !PHONE_PATTERN.test(payerPhone)) {
    throw new HttpsError('invalid-argument', 'Numéro de téléphone invalide (format +228XXXXXXXX).');
  }

  const settings = ((await db.collection('settings').doc('club').get()).data() ?? {}) as ClubSettings;
  const dues = settings.dues;
  if (!dues || !(dues.amountXof > 0) || !(dues.periodMonths > 0)) {
    throw new HttpsError('failed-precondition', "Le montant de la cotisation n'est pas encore fixé par le bureau.");
  }

  const ref = db.collection('payments').doc();
  const payment: PaymentDoc = {
    uid: caller.uid,
    purpose: 'dues',
    amountXof: dues.amountXof,
    currency: 'XOF',
    method: method as PaymentMethod,
    payerPhone,
    periodMonths: dues.periodMonths,
    status: 'pending',
    provider: provider.name,
    providerRef: null,
    failureReason: null,
    coversUntil: null,
    createdAt: Timestamp.now(),
    completedAt: null,
  };
  await ref.create(payment);

  try {
    const { providerRef } = await provider.initiate({
      reference: ref.id,
      amountXof: dues.amountXof,
      method: payment.method,
      payerPhone,
    });
    await ref.update({ providerRef });
  } catch {
    await ref.update({ status: 'failed', failureReason: 'initiation_failed', completedAt: Timestamp.now() });
    throw new HttpsError('unavailable', "Le service de paiement ne répond pas. Réessaie dans un instant.");
  }
  return { paymentId: ref.id, amountXof: dues.amountXof };
}

export type WebhookOutcome = 'applied' | 'already_processed' | 'amount_mismatch';

/**
 * Applique une notification de l'agrégateur, déjà vérifiée. Idempotent : une
 * même notification reçue deux fois ne prolonge la cotisation qu'une fois
 * (parcours §4.8 : aucun débit compté deux fois).
 */
export async function applyPaymentWebhook(
  db: Firestore,
  event: WebhookEvent,
  now: Date = new Date(),
): Promise<WebhookOutcome> {
  const paymentRef = db.collection('payments').doc(event.reference);

  return db.runTransaction(async (tx) => {
    const paymentSnap = await tx.get(paymentRef);
    if (!paymentSnap.exists) {
      throw new HttpsError('not-found', `Paiement inconnu : ${event.reference}`);
    }
    const payment = paymentSnap.data() as PaymentDoc;
    const userRef = db.collection('users').doc(payment.uid);
    const userSnap = await tx.get(userRef);

    if (payment.status !== 'pending') return 'already_processed';

    const completedAt = Timestamp.fromDate(now);
    if (event.status === 'succeeded' && event.amountXof !== payment.amountXof) {
      tx.update(paymentRef, {
        status: 'failed',
        failureReason: 'amount_mismatch',
        providerRef: event.providerRef,
        completedAt,
      });
      writeAudit(db, tx, {
        action: 'payment.amount_mismatch',
        actorUid: null,
        targetUid: payment.uid,
        entity: `payments/${paymentRef.id}`,
        before: { status: 'pending', amountXof: payment.amountXof },
        after: { status: 'failed', receivedAmountXof: event.amountXof },
      });
      return 'amount_mismatch';
    }

    if (event.status === 'failed') {
      tx.update(paymentRef, {
        status: 'failed',
        failureReason: event.failureReason ?? 'refused',
        providerRef: event.providerRef,
        completedAt,
      });
      writeAudit(db, tx, {
        action: 'payment.failed',
        actorUid: null,
        targetUid: payment.uid,
        entity: `payments/${paymentRef.id}`,
        before: { status: 'pending' },
        after: { status: 'failed', failureReason: event.failureReason ?? 'refused' },
      });
      return 'applied';
    }

    const user = userSnap.data() as UserDoc | undefined;
    const current = user?.paidUntil ? user.paidUntil.toDate() : null;
    const paidUntil = Timestamp.fromDate(extendPaidUntil(current, now, payment.periodMonths));

    tx.update(paymentRef, {
      status: 'succeeded',
      providerRef: event.providerRef,
      coversUntil: paidUntil,
      completedAt,
    });
    if (userSnap.exists) {
      tx.update(userRef, { paidUntil, updatedAt: completedAt });
    }
    writeAudit(db, tx, {
      action: 'payment.succeeded',
      actorUid: null,
      targetUid: payment.uid,
      entity: `payments/${paymentRef.id}`,
      before: { status: 'pending', paidUntil: current?.toISOString() ?? null },
      after: { status: 'succeeded', amountXof: payment.amountXof, paidUntil: paidUntil.toDate().toISOString() },
    });
    return 'applied';
  });
}
