/**
 * Cloud Functions MUSC TOGO (région europe-west1, 2e génération).
 *
 * Chaque Function est une fine enveloppe autour de la logique métier, écrite
 * dans des modules testables séparément (membership, memberCard, payments).
 */
import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';
import { setGlobalOptions } from 'firebase-functions/v2';
import { onCall, onRequest, type CallableRequest } from 'firebase-functions/v2/https';
import { defineSecret } from 'firebase-functions/params';
import * as logger from 'firebase-functions/logger';

import * as memberCard from './memberCard.js';
import * as membership from './membership.js';
import { REGION, type Caller } from './model.js';
import * as payments from './payments/payments.js';
import { InvalidWebhookSignature, providerFromEnv } from './payments/provider.js';

initializeApp();
setGlobalOptions({ region: REGION, maxInstances: 10 });

const db = getFirestore();
const auth = getAuth();

/** Clé privée Ed25519 (PEM) qui signe les cartes de membre. */
const memberCardPrivateKey = defineSecret('MEMBER_CARD_PRIVATE_KEY');

function callerOf(request: CallableRequest): Caller | undefined {
  return request.auth ? { uid: request.auth.uid, token: request.auth.token } : undefined;
}

// App Check (Play Integrity) sera exigé une fois le projet Firebase créé (T05) :
// ajouter `enforceAppCheck: true` aux options ci-dessous.

export const requestMembership = onCall((req) =>
  membership.requestMembership(db, callerOf(req), req.data ?? {}),
);

export const reviewMembership = onCall((req) =>
  membership.reviewMembership(db, auth, callerOf(req), req.data ?? {}),
);

export const revokeMembership = onCall((req) =>
  membership.revokeMembership(db, auth, callerOf(req), req.data ?? {}),
);

export const setUserRole = onCall((req) => membership.setUserRole(db, auth, callerOf(req), req.data ?? {}));

export const issueMemberCard = onCall({ secrets: [memberCardPrivateKey] }, (req) =>
  memberCard.issueMemberCard(db, callerOf(req), memberCard.loadPrivateKey(memberCardPrivateKey.value())),
);

export const initiatePayment = onCall((req) =>
  payments.initiateDuesPayment(db, providerFromEnv(), callerOf(req), req.data ?? {}),
);

/** Notification serveur de l'agrégateur : seule source qui confirme un paiement. */
export const paymentWebhook = onRequest(async (req, res) => {
  if (req.method !== 'POST') {
    res.status(405).send('Méthode non autorisée');
    return;
  }
  try {
    const event = providerFromEnv().parseWebhook(req.rawBody, req.headers);
    const outcome = await payments.applyPaymentWebhook(db, event);
    logger.info('Webhook de paiement traité', { reference: event.reference, outcome });
    res.status(200).json({ outcome });
  } catch (error) {
    if (error instanceof InvalidWebhookSignature) {
      logger.warn('Webhook de paiement refusé : signature invalide');
      res.status(401).send('Signature invalide');
      return;
    }
    logger.error('Erreur de traitement du webhook de paiement', error);
    res.status(500).send('Erreur');
  }
});
