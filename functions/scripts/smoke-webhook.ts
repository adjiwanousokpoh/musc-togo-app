// Essai de bout en bout du webhook de paiement sur les émulateurs (auth,
// firestore, functions démarrés) : crée un paiement en attente, envoie une
// notification signée comme le ferait l'agrégateur, vérifie la cotisation.
//
//   firebase emulators:exec --only auth,firestore,functions --project demo-musctogo "npm --prefix functions run smoke"

import { initializeApp } from 'firebase-admin/app';
import { Timestamp, getFirestore } from 'firebase-admin/firestore';

import { FAKE_SIGNATURE_HEADER, FakePaymentProvider } from '../src/payments/provider.js';

process.env.FIRESTORE_EMULATOR_HOST ??= '127.0.0.1:8080';
initializeApp({ projectId: 'demo-musctogo' });
const db = getFirestore();
const url = 'http://127.0.0.1:5001/demo-musctogo/europe-west1/paymentWebhook';

async function post(body: object, signer: FakePaymentProvider) {
  const raw = Buffer.from(JSON.stringify(body));
  const res = await fetch(url, {
    method: 'POST',
    headers: { 'content-type': 'application/json', [FAKE_SIGNATURE_HEADER]: signer.sign(raw) },
    body: raw,
  });
  return { status: res.status, text: await res.text() };
}

async function main() {
  await db.collection('users').doc('smoke').set({
    firstName: 'Essai', lastName: 'Webhook', phone: '+22890009999', city: 'Lomé',
    membershipStatus: 'member', createdAt: Timestamp.now(),
  });
  const ref = await db.collection('payments').add({
    uid: 'smoke', purpose: 'dues', amountXof: 12000, currency: 'XOF', method: 'tmoney',
    payerPhone: '+22890009999', periodMonths: 12, status: 'pending', provider: 'fake', createdAt: Timestamp.now(),
  });
  const event = { reference: ref.id, providerRef: 'TX-SMOKE', status: 'succeeded', amountXof: 12000 };

  const forged = await post(event, new FakePaymentProvider('mauvais-secret'));
  const first = await post(event, new FakePaymentProvider('secret-de-dev'));
  const second = await post(event, new FakePaymentProvider('secret-de-dev'));
  const paidUntil = (await db.collection('users').doc('smoke').get()).get('paidUntil') as Timestamp | undefined;

  console.log('signature fausse :', forged.status, forged.text);
  console.log('1re notification  :', first.status, first.text);
  console.log('2e notification   :', second.status, second.text);
  console.log('cotisation jusqu’au :', paidUntil?.toDate().toISOString() ?? 'aucune');

  const ok = forged.status === 401 && first.status === 200 && first.text.includes('applied')
    && second.text.includes('already_processed') && paidUntil !== undefined;
  console.log(ok ? 'RÉSULTAT : OK' : 'RÉSULTAT : ÉCHEC');
  process.exit(ok ? 0 : 1);
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
